extends ParallaxLayer

@export var wind_speed = 5

func _process(delta):
	motion_offset.x += wind_speed * delta
