extends Area2D

class_name YarnBall

@export var speed: float = 350
var direction: Vector2 # Set by Player

func _ready():
	$AudioStreamPlayer.play()
	$Timer.start()

# Virtual function implementation for being in "Detection" group
func get_follow_point() -> Marker2D:
	return $Marker2D

func _process(delta):
	$AnimatedSprite2D.rotate(0.5)
	position += direction * speed * delta

func _on_timer_timeout():
	queue_free()
