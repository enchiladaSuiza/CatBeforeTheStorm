extends CharacterBody2D

class_name Player

signal moved
signal catmeter_changed(value)
signal coin_collected(value)
signal catmeter_full
signal yarn_ball_reloaded
signal yarn_ball_reload_progress(value)
signal cat_food_reloaded
signal cat_food_reload_progress(value)
signal is_afk

@export var speed: float = 15000.0
@export var radius_growth_rate: float = 1.05
@export var radius_cap: float = 900
@export var catmeter_cap: int = 100
@export var catmeter_growth: int = 1
@export var catmeter_penalty: float = 0.8
@export var speed_penalty: float = 0.9

@onready var detection_radius := $DetectionArea/DetectionRadius.shape as CircleShape2D
var direction: Vector2
var collected: int = 0
var idle_animation: String = "idle"
var catmeter: int = 0
var current_speed: float = speed
var yarn_ball_usable: bool = true
var cat_food_usable: bool = true
var afk: bool = true
var yarn_ball_scene := preload("res://scenes/yarn_ball.tscn")
var cat_food_scene := preload("res://scenes/cat_food.tscn")

enum Orientation { North, East, South, West }
var current_orientation = Orientation.South

func _ready():
	#$CatmeterTimer.wait_time = catmeter_wait_time
	$RadiusTimer.start()
	$CatmeterTimer.start()
	$AFKTimer.start()
	$AudioListener2D.make_current()

func _physics_process(delta):
	direction = Input.get_vector(
		"move_left", "move_right", "move_up", "move_down").normalized()
	velocity = direction * current_speed * delta
	
	var animation = idle_animation
	if direction:
		afk = false
		if direction.x != 0:
			$AnimatedSprite2D.flip_h = direction.x < 0
		if direction.x < 0:
			current_orientation = Orientation.West
		if direction.x > 0:
			current_orientation = Orientation.East
		if direction.y < 0:
			animation = "running_up"
			idle_animation = "idle_up"
			current_orientation = Orientation.North
		else:
			if direction.y > 0:
				current_orientation = Orientation.South
			animation = "running"
			idle_animation = "idle"
	else:
		afk = true
	
	if velocity:
		moved.emit()
		
	if !$YarnBallCooldown.is_stopped():
		yarn_ball_reload_progress.emit(1 - $YarnBallCooldown.time_left / $YarnBallCooldown.wait_time)
		
	if !$CatFoodCooldown.is_stopped():
		cat_food_reload_progress.emit(1 - $CatFoodCooldown.time_left / $CatFoodCooldown.wait_time)
		
	$AnimatedSprite2D.play(animation)
	move_and_slide()

func _input(event):
	if event.is_action_pressed("throw_yarn_ball") and yarn_ball_usable:
		throw_yarn_ball()
		$YarnBallCooldown.start()
		yarn_ball_usable = false
	if event.is_action_pressed("place_cat_food") and cat_food_usable:
		place_cat_food()
		$CatFoodCooldown.start()
		cat_food_usable = false
		
func place_cat_food():
	var cat_food = cat_food_scene.instantiate()
	cat_food.position = $Marker2D.global_position
	get_parent().add_child(cat_food)
	#add_child(cat_food)

func throw_yarn_ball():
	var yarn_ball = yarn_ball_scene.instantiate()
	if direction:
		yarn_ball.direction = direction
	else:
		match current_orientation:
			Orientation.North:
				yarn_ball.direction = Vector2.UP
			Orientation.East:
				yarn_ball.direction = Vector2.RIGHT
			Orientation.South:
				yarn_ball.direction = Vector2.DOWN
			Orientation.West:
				yarn_ball.direction = Vector2.LEFT
	yarn_ball.position = $Marker2D.global_position
	get_parent().add_child(yarn_ball)
	#add_child(yarn_ball)

func collect():
	$CoinCollectPlayer.play()
	collected += 1
	coin_collected.emit(collected)
	#print("Collected: " + str(collected))
	
func get_center():
	return $Marker2D
	
func get_catmeter_cap():
	return catmeter_cap

func _on_radius_timer_timeout():
	if detection_radius.radius <= radius_cap:
		detection_radius.radius *= radius_growth_rate
	#print("Detection radius: " + str(detection_radius.radius))

func _on_catmeter_timer_timeout():
	catmeter += catmeter_growth
	catmeter_changed.emit(catmeter)
	if catmeter == catmeter_cap:
		#print("Game Over")
		$GameOverPlayer.play()
		$AFKTimer.stop()
		catmeter_full.emit()
		$AnimatedSprite2D.stop()
		set_physics_process(false)
		set_process_input(false)
	#print("Catmeter: " + str(catmeter))

func _on_touching_area_area_entered(area):
	current_speed *= speed_penalty
	$CatmeterTimer.wait_time *= catmeter_penalty

func _on_touching_area_area_exited(area):
	current_speed /= speed_penalty
	$CatmeterTimer.wait_time /= catmeter_penalty

func _on_yarn_ball_cooldown_timeout():
	yarn_ball_usable = true
	yarn_ball_reloaded.emit()
	
func _on_cat_food_cooldown_timeout():
	cat_food_usable = true
	cat_food_reloaded.emit()

func _on_afk_timer_timeout():
	if afk:
		is_afk.emit()
