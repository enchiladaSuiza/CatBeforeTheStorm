extends CharacterBody2D

class_name Cat

signal unspawned

@export var speed: float = 15000.0
@export var min_meow_wait: int = 3 # Seconds
@export var max_meow_wait: int = 15
var cat_variation: int = 1 # 1 = Orange, 2 = Gray, 3 = Brown
var follow_points: Array[Area2D]
var idle_animation: String = "idle_1"
var blinking: bool = false

func _ready():
	var meow_wait = randi_range(min_meow_wait, max_meow_wait)
	$MeowTimer.wait_time = meow_wait
	$MeowTimer.start()
	$CloudSprite.play("default")
	
func set_variation(max_range = 3):
	cat_variation = randi_range(1, max_range)
	idle_animation = "idle_" + str(cat_variation)

func _physics_process(delta):
	if blinking:
		$AnimatedSprite2D.visible = !$AnimatedSprite2D.visible
	
	var direction: Vector2
	if !follow_points.is_empty():
		var target = follow_points[-1].get_follow_point().global_position
		direction = position.direction_to(target)
		velocity = direction * speed * delta
	else:
		velocity = Vector2.ZERO
	
	var animation = idle_animation
	if direction:
		if direction.x != 0:
			$AnimatedSprite2D.flip_h = direction.x < 0
		if direction.y < 0:
			animation = "running_up_" + str(cat_variation)
			idle_animation = "idle_up_" + str(cat_variation)
		else:
			animation = "running_" + str(cat_variation)
			idle_animation = "idle_" + str(cat_variation)
	
	$AnimatedSprite2D.play(animation)
	move_and_slide()

func _on_area_2d_area_entered(area):
	if area.is_in_group("PlayerDetection"):
		#print("Area entered! (Cat)")
		follow_points.push_front(area)
		blinking = false
		$BlinkingTimer.stop()
		$LifeTimer.stop()
	if area.is_in_group("Detection"):
		#print("Area entered! (Cat)")
		follow_points.push_back(area)
		blinking = false
		$BlinkingTimer.stop()
		$LifeTimer.stop()
	
func _on_area_2d_area_exited(area):
	#print("Area exited! (Cat)")
	if area.is_in_group("Detection") or area.is_in_group("PlayerDetection"):
		follow_points.erase(area)
		# Thanks Godot
		if follow_points.is_empty() and $LifeTimer.is_inside_tree():
			$LifeTimer.start()

func _on_life_timer_timeout():
	blinking = true
	$BlinkingTimer.start()

func _on_blinking_timer_timeout():
	unspawned.emit()
	queue_free()

func _on_cloud_sprite_animation_finished():
	$CloudSprite.visible = false

func _on_meow_timer_timeout():
	$AudioStreamPlayer2D.play()
	var meow_wait = randi_range(min_meow_wait, max_meow_wait)
	$MeowTimer.wait_time = meow_wait
	$MeowTimer.start()
