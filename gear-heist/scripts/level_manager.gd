extends Node

@onready var world_back = $"../GrasslandsTemple/World_back"
@onready var world_front = $"../GrasslandsTemple/World_front"
@onready var player = get_tree().get_nodes_in_group("player")[0]

var rotating := false
var rotation_angle := 0.0  # tweened delta for this rotation
var pivot := Vector2.ZERO
var duration := 0.5

# Store starting positions relative to the pivot for this rotation
var start_back_pos := Vector2.ZERO
var start_front_pos := Vector2.ZERO
var start_back_rot := 0.0
var start_front_rot := 0.0

signal rotation_complete

func rotate_temple(clockwise: bool = false, rotate_duration: float = 0.5):
	if rotating:
		return
	
	rotating = true
	player.stop()
	set_physics_process(false)
	duration = rotate_duration
	pivot = player.global_position

	# rotation delta for this rotation
	var rotation_delta = PI/2 if clockwise else -PI/2
	
	# Store **current positions and rotations** of the worlds
	start_back_pos = world_back.global_position
	start_front_pos = world_front.global_position
	start_back_rot = world_back.rotation
	start_front_rot = world_front.rotation
	
	# Reset tween angle delta
	rotation_angle = 0.0
	
	# Tween from 0 → rotation_delta
	var tween = create_tween()
	tween.tween_property(self, "rotation_angle", rotation_delta, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.finished.connect(func():
		_on_rotation_finished(rotation_delta)
		rotation_complete.emit()  # 🔥 THIS is critical
	)
	await get_tree().create_timer(1).timeout

	return rotation_complete

func _process(delta):
	if rotating:
		# Rotate world containers **relative to their start position and rotation**
		world_back.global_position = pivot + (start_back_pos - pivot).rotated(rotation_angle)
		world_front.global_position = pivot + (start_front_pos - pivot).rotated(rotation_angle)
		
		world_back.rotation = start_back_rot + rotation_angle
		world_front.rotation = start_front_rot + rotation_angle

func _on_rotation_finished(rotation_delta):
	# Snap final positions and rotations relative to start
	world_back.global_position = pivot + (start_back_pos - pivot).rotated(rotation_delta)
	world_front.global_position = pivot + (start_front_pos - pivot).rotated(rotation_delta)
	world_back.rotation = start_back_rot + rotation_delta
	world_front.rotation = start_front_rot + rotation_delta
	
	set_physics_process(true)
	player.resume()
	rotating = false
	
func toggle_doors(doors: Array[Node2D]): 
	for door in doors: 
		door.toggle()
