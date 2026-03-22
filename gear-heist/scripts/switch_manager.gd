extends Node

@export var switches: Array[Node2D] = []

func _ready():
	for switch in switches:
		print(switch.type)
		match switch.type:
			0:	
				switch.activated.connect(_on_cutscene_activated)
			1:
				if switch.isOn:
					switch.activated.connect(_on_counter_clockwise_activated)
			2:
				switch.activated.connect(_on_clockwise_activated)

func _on_cutscene_activated(isOn, cutscene_name: String):
	CutsceneManager.start_cutscene(cutscene_name)

func _on_counter_clockwise_activated(isOn, door_toggles: Array[Node2D] = []):
	LevelManager.toggle_doors(door_toggles)
	LevelManager.rotate_temple(!isOn)

	
func _on_clockwise_activated(isOn, door_toggles: Array[Node2D] = []):
	LevelManager.toggle_doors(door_toggles)
	LevelManager.rotate_temple(isOn)
