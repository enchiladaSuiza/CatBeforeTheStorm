extends StaticBody2D

class_name CatFood

@export var lifespan: int = 100
@export var consume_rate: int = 1 # Per time unit (timer wait time)
var consumers: int = 0
var last_lifespan: int = lifespan

func _ready():
	$AudioStreamPlayer.play()
	$Timer.start()

func get_follow_point() -> Marker2D:
	return $Marker2D

func _on_eat_range_body_entered(body):
	#print("Body entered!")
	if body is Cat:
		consumers += 1

func _on_eat_range_body_exited(body):
	#print("Body exited!")
	if body is Cat:
		consumers -= 1

func _on_timer_timeout():
	lifespan -= consumers * consume_rate
	if last_lifespan != lifespan:
		last_lifespan = lifespan
		#print("Food lifespan: " + str(lifespan))
	if lifespan <= 0:
		queue_free()
