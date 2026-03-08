extends CanvasLayer

class_name UI

var appear_speed: float = 1.5
var action: Callable = func(delta):
	pass
@onready var coin_sprite_path = $PathCoinSprite/PathFollowCoinSprite
@onready var coin_label_path = $PathCoinLabel/PathFollowCoinLabel
@onready var coin_sprite = $PathCoinSprite/PathFollowCoinSprite/AnimatedSprite2D
@onready var coin_label = $PathCoinLabel/PathFollowCoinLabel/Catcoins
var is_game_over: bool = false
var time_survived: int = 0

func _ready():
	coin_sprite.play("default")

func _process(delta):
	action.call(delta)
	#$AppearTimer.start()

# Should this really be here?
func _input(event):
	if event.is_action_pressed("pause"):
		if is_game_over:
			get_tree().reload_current_scene()
		else:
			get_tree().paused = !get_tree().paused
			$PauseLabel.visible = !$PauseLabel.visible
	if event.is_action_pressed("toggle_fullscreen"):
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

# Asegurarse de que sea igual a catmeter_cap en Player
func set_bar_max(value):
	$ProgressBar.max_value = value

func meter_updated(value):
	$ProgressBar.value = value
	
func coins_updated(value):
	action = show_coins
	coin_label.text = str(value)

func _on_appear_timer_timeout():
	action = hide_coins

func show_coins(delta):
	if coin_sprite_path.progress_ratio < 0.9:
		coin_sprite_path.progress_ratio += appear_speed * delta
		coin_label_path.progress_ratio += appear_speed * delta
	else:
		action = func(delta):
			pass
		$AppearTimer.start()
		
func hide_coins(delta):
	if coin_sprite_path.progress_ratio > 0.1:
		coin_sprite_path.progress_ratio += -appear_speed * delta
		coin_label_path.progress_ratio += -appear_speed * delta
	else: 
		action = func(delta):
			pass
			
func show_game_over():
	$GameOverLabel.visible = true
	$RetryButton.visible = true
	$TitleScreenButton.visible = true
	$RetryButton.grab_focus()
	is_game_over = true

func on_time_survived_changed(value):
	var minutes: int = value / 60
	var time_string := str(minutes) + ":"
	var seconds: int = value % 60
	if seconds >= 0 and seconds <= 9:
		time_string += str("0")
	time_string += str(seconds)
	$TimerLabel.text = time_string

func on_yarn_ball_progress(progress):
	$YarnBallReload.value = progress
	
func on_yarn_ball_reloaded():
	$YarnBallReload.value = 1
	
func on_cat_food_progress(progress):
	$CatFoodReload.value = progress
	
func on_cat_food_reloaded():
	$CatFoodReload.value = 1

func _on_retry_button_pressed():
	$AudioStreamPlayer.play()
	get_tree().reload_current_scene()

func _on_title_screen_button_pressed():
	$AudioStreamPlayer.play()
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	#get_tree().call_deferred("change_scene_to_file", "res://scenes/title_screen.tscn")
