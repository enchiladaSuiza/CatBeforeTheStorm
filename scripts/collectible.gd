extends Area2D

class_name Collectible

var blinking: bool = false

func _ready():
	$AnimatedSprite2D.play("default")

func _process(delta):
	if blinking:
		$AnimatedSprite2D.visible = !$AnimatedSprite2D.visible

func _on_body_entered(body):
	if body is Player:
		body.collect()
		queue_free()

func _on_life_timer_timeout():
	$BlinkTimer.start()
	blinking = true

func _on_blink_timer_timeout():
	queue_free()
