extends Area2D

func get_follow_point() -> Marker2D:
	return (get_parent() as CatFood).get_follow_point()
