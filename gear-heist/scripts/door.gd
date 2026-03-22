extends StaticBody2D

@onready var anim = $AnimatedSprite2D
@onready var collider = $StaticBody2D/CollisionShape2D
@onready var area = $Area2D/CollisionShape2D
@export var world: Node2D
@export var world_front: Node2D
@export var target_room : Node2D
@export var target_room_front : Node2D
@export var is_open : bool
@export var locked : bool

var triggered = false


func open():
	anim.play("open")
	await anim.animation_finished
	collider.disabled = true
	is_open = true

func close():
	anim.play("close")
	collider.disabled = false
	is_open = false
	
func toggle():
	if is_open:
		close()
	else:
		open()
	return is_open


func _on_area_2d_body_entered(body: Node2D) -> void:
	print("detected", triggered)
	if body.is_in_group("player") and !locked:
		triggered = true
		change_room()
		
func change_room():
	for room in world.get_children():
		room.visible = false
	for room in world_front.get_children():
		room.visible = false
		#room.get_node("Ground").set_layer_enabled(0, false)

	target_room.visible = true
	target_room_front.visible = true
	
	#target_room.get_node("Ground").set_layer_enabled(0, true)
		
