extends Area2D

# As a member of the "Dectection" group, has to define this function
# Wish I knew how to make interfaces
func get_follow_point() -> Marker2D:
	return (get_parent() as Player).get_center()
