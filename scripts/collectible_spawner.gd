extends Node2D

class_name CollectibleSpawner

@export var player: Player
@export var min_spawn_radius: int = 800
@export var max_spawn_radius: int = 1000
@export var spawn_chance: float = 0.5
var player_center: Marker2D
var collectible_scene := preload("res://scenes/collectible.tscn")

func _ready():
	player_center = player.get_center()
	player.moved.connect(_on_player_moved)

func _process(delta):
	pass

func _on_player_moved():
	if (randf_range(0, 100) <= spawn_chance):
		spawn_collectible()
		#print("Collectible spawned!")

func spawn_collectible():
	var spawn_radius = randi_range(min_spawn_radius, max_spawn_radius)
	var spawn_distance := Vector2(0, -spawn_radius)
	spawn_distance = spawn_distance.rotated(deg_to_rad(randi_range(0, 360)))
	
	var collectible = collectible_scene.instantiate()
	collectible.position = player_center.global_position + spawn_distance
	get_parent().add_child(collectible)
