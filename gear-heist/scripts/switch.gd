extends Area2D

enum SWITCH_TYPES {
	CUTSCENE,   # 0
	COUNTER_CLOCKWISE, # 1
	CLOCKWISE  # 2
}
@onready var sprite = $AnimatedSprite2D
@export var type: SWITCH_TYPES
@export var door_toggles: Array[Node2D] = []
@export var cutscene_name: String

signal activated(isOn, param)

var isOn = false
var isRotating = false
var player_inside = false

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_inside = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_inside = false

func _process(_delta):
	if player_inside and Input.is_action_just_pressed("interact") and not isRotating:
		isRotating = true
		await interact()

func interact():
	print("Interaction triggered: " + SWITCH_TYPES.find_key(type) + ", " + "%s" % isOn)
	match type:
		SWITCH_TYPES.CUTSCENE:
			if isOn:
				return
			isOn = !isOn
			sprite.flip_h = isOn
			CutsceneManager.start_cutscene(cutscene_name)
		#activated.emit(isOn, cutscene_name)
		SWITCH_TYPES.COUNTER_CLOCKWISE:
			#activated.emit(isOn, door_toggles)
			sprite.flip_h = !isOn
			LevelManager.toggle_doors(door_toggles)
			await LevelManager.rotate_temple(isOn)
			isOn = !isOn
		SWITCH_TYPES.CLOCKWISE:
			#activated.emit(isOn, door_toggles)
			sprite.flip_h = !isOn
			LevelManager.toggle_doors(door_toggles)
			await LevelManager.rotate_temple(!isOn)
			isOn = !isOn
	
	isRotating = false
