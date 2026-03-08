extends Node2D

class_name Map

signal time_survived_changed(value)

var moisture = FastNoiseLite.new()
var temperature = FastNoiseLite.new()
var width: int = 56
var height: int = 32
var margin: int = 2
var time_survived: int = 0

func _ready():
	moisture.seed = randi()
	temperature.seed = randi()
	$Player.catmeter_changed.connect($UI.meter_updated)
	$Player.coin_collected.connect($UI.coins_updated)
	$Player.catmeter_full.connect($UI.show_game_over)
	$Player.catmeter_full.connect(save)
	$Player.yarn_ball_reload_progress.connect($UI.on_yarn_ball_progress)
	$Player.yarn_ball_reloaded.connect($UI.on_yarn_ball_reloaded)
	$Player.cat_food_reload_progress.connect($UI.on_cat_food_progress)
	$Player.cat_food_reloaded.connect($UI.on_cat_food_reloaded)
	$Player.is_afk.connect($CatSpawner.on_player_afk)
	$Player.catmeter_full.connect(stop_survival_timer)
	$UI.set_bar_max($Player.get_catmeter_cap())
	time_survived_changed.connect($UI.on_time_survived_changed)
	$SurvivalTimer.start()

func _process(delta):
	generate_chunk()
	
func generate_chunk():
	var current_position = $Player.get_center().global_position
	var tile_pos = $Layer0.local_to_map(current_position)
	for x in range(width):
		for y in range(height):
			var true_x = tile_pos.x + x - width / 2
			var true_y = tile_pos.y + y - height / 2
			
			if x < margin or x > width - margin or y < margin or y > height - margin:
				$Layer0.erase_cell(Vector2i(true_x, true_y))
				continue
			
			var moist = moisture.get_noise_2d(true_x, true_y) * 10
			var temp = temperature.get_noise_2d(true_x, true_y) * 10
			$Layer0.set_cell(Vector2i(true_x, true_y), 0,
				Vector2i(roundi(moist + 10) % 5, roundi(temp + 10) % 5))

func _on_survival_timer_timeout():
	time_survived += 1
	time_survived_changed.emit(time_survived)
	#print("Tiempo: " + str(time_survived))
	
func stop_survival_timer():
	$SurvivalTimer.stop()
	
func save():
	var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
	var json = JSON.new()
	var error = json.parse(save_file.get_as_text())
	var data = json.data
	
	var best_time = time_survived
	if data.has('time') and time_survived < data['time']:
		best_time = data['time']
	var catcoins = $Player.collected
	if data.has('coins'):
		catcoins += data['coins']
	var secret = false
	if data.has('secret'):
		secret = data['secret']
	
	# Save then
	var save_dict = {
		"time" : best_time,
		"coins" : catcoins,
		"secret" : secret
	}
	save_file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	var json_string = JSON.stringify(save_dict)
	save_file.store_string(json_string)
	#print("Saved?")
