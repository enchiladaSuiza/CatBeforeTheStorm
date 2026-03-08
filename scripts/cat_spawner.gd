extends Node2D

class_name CatSpawner

@export var player: Player
@export var min_spawn_radius: int = 500
@export var max_spawn_radius: int = 750
@export var afk_radius_penalty: int = 100
@export var lower_radius_cap: int = 100
@export var full_spawn_radius: int = 100
@export var max_cats: int = 400
@export var spawn_rate = { #Catmeter milestione: time unit between cats
	0: 100,
	10: 80,
	30: 50,
	50: 30,
	75: 20,
	90: 10,
	100: 1,
}
var current_spawn_rate = spawn_rate[0]
var catmeter: int = 0 # Local, set by player
var time_elapsed: int = 0 # Time units elapsed (timer wait time)
var player_center: Marker2D
var current_cats: int = 0
var cat_variation: int = 3
var cat_scene := preload("res://scenes/cat.tscn")

func _ready():
	if FileAccess.file_exists("user://savegame.save"):
		var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
		var json = JSON.new()
		var error = json.parse(save_file.get_as_text())
		if !error: 
			var data = json.data
			cat_variation = 4 if data['secret'] else 3
	
	$Timer.start()
	player_center = player.get_center()
	player.catmeter_changed.connect(catmeter_update)

func catmeter_update(value):
	catmeter = value
	
func spawn_cat():
	var spawn_radius: int
	if catmeter >= 100:
		spawn_radius = full_spawn_radius
	spawn_radius = randi_range(min_spawn_radius, max_spawn_radius)
	var spawn_distance := Vector2(0, -spawn_radius)
	spawn_distance = spawn_distance.rotated(deg_to_rad(randi_range(0, 360)))
	
	var cat = cat_scene.instantiate()
	cat.set_variation(cat_variation)
	cat.position = player_center.global_position + spawn_distance
	cat.unspawned.connect(cat_unspawned)
	current_cats += 1
	get_parent().add_child(cat)
	
func _on_timer_timeout():
	time_elapsed += 1
	#print("Time elapsed: " + str(time_elapsed))
	# Catmeter logic would happen here
	var rate = spawn_rate.get(catmeter, null)
	if rate:
		current_spawn_rate = rate
		#print("Current spawn rate: " + str(current_spawn_rate))
	
	if time_elapsed % current_spawn_rate == 0 and current_cats <= max_cats:
		spawn_cat()
		#print("Cat spawned!")
	
func cat_unspawned():
	current_cats -= 1
	#print("Cats: " + str(current_cats))
	
func on_player_afk():
	if min_spawn_radius > lower_radius_cap:
		min_spawn_radius -= afk_radius_penalty
		max_spawn_radius -= afk_radius_penalty
