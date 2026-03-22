extends Node2D

@export var player: Node2D
@export var smooth_speed: float = 5.0
@export var followEnabled: bool = true
var follower: Node2D
 

func _process(delta):
	if not follower:
		follower = player
	if followEnabled and follower:
		global_position = global_position.lerp(follower.global_position, smooth_speed * delta)

func changeFollow(newTarget: Node2D):
	follower = newTarget
	
func resetFollow():
	follower = player
