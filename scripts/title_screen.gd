extends CanvasLayer

class_name TitleScreen

@export var purchase_cost: int = 30
var appear_speed: float = 1.5
var action: Callable = func(delta):
	pass
var catcoins: int = 0
var time: int
var secret: bool
@onready var path = $Path2D/PathFollow2D

func _ready():
	$NewGameButton.grab_focus()
	load_game()

func _process(delta):
	action.call(delta)

func load_game():
	if not FileAccess.file_exists("user://savegame.save"): # First time playing
		#print("Save file doesn't exist")
		return
	var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
	var json = JSON.new()
	var error = json.parse(save_file.get_as_text())
	if error: 
		#print("Error parsing")
		return
	var data = json.data
	time = data['time']
	var best_time = get_formatted_time(data['time'])
	$HighscoreLabel.text = "Best Time: " + str(best_time)
	catcoins = data['coins']
	$CatcoinsButton/CatcoinsLabel.text = "Catcoins       : " + str(catcoins)
	secret = false if !data.has('secret') else data['secret']

func _input(event):
	if event.is_action_pressed("toggle_fullscreen"):
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _on_new_game_button_pressed():
	#print("Hello World!")
	$AudioStreamPlayer.play()
	get_tree().change_scene_to_file("res://scenes/map.tscn")

func get_formatted_time(value: int) -> String:
	var minutes: int = value / 60
	var time_string := str(minutes) + ":"
	var seconds: int = value % 60
	if seconds >= 0 and seconds <= 9:
		time_string += str("0")
	time_string += str(seconds)
	return time_string

func _on_how_to_play_button_pressed():
	$AudioStreamPlayer.play()
	$HowToPlayCanvas.visible = true
	$HowToPlayCanvas/GotItButton.grab_focus()
	
func _on_got_it_button_pressed():
	$AudioStreamPlayer.play()
	$HowToPlayCanvas.visible = false
	$HowToPlayButton.grab_focus()

func _on_catcoins_button_pressed():
	var difference = catcoins - purchase_cost
	if difference < 0 and !secret:
		$Path2D/PathFollow2D/PurchaseLabel.text = str(-difference) + " more Catcoins..."
	else:
		if secret: # Already unlocked
			$Path2D/PathFollow2D/PurchaseLabel.text = "These are useless now."
		else:
			var save_dict = {
				"time" : time,
				"coins" : difference,
				"secret" : true
			}
			var save_file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
			var json_string = JSON.stringify(save_dict)
			save_file.store_string(json_string)
			catcoins = difference
			secret = true
			$CatcoinsButton/CatcoinsLabel.text = "Catcoins       : " + str(catcoins)
			$Path2D/PathFollow2D/PurchaseLabel.text = "You've unlocked a new cat variation!"
	action = show_message
	$AudioStreamPlayer.play()

func _on_credits_button_pressed():
	$CreditsPanel.visible = true
	$CreditsPanel/GotItButton2.grab_focus()
	$AudioStreamPlayer.play()

func _on_got_it_button_2_pressed():
	$CreditsPanel.visible = false
	$CreditsButton.grab_focus()
	$AudioStreamPlayer.play()
	
func show_message(delta):
	if path.progress_ratio < 0.9:
		path.progress_ratio += appear_speed * delta
	else:
		action = func(delta):
			pass
		$Timer.start()
		
func hide_message(delta):
	if path.progress_ratio > 0.1:
		path.progress_ratio += -appear_speed * delta
	else: 
		action = func(delta):
			pass

func _on_timer_timeout():
	action = hide_message
