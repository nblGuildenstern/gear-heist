extends Node

@onready var player = get_tree().get_nodes_in_group("player")[0]
@onready var camera_rig = get_tree().get_nodes_in_group("camera")[0]
@onready var shake_node = camera_rig.get_node("ShakeNode")
@onready var camera = shake_node.get_node("Camera")
@onready var doors = get_tree().get_nodes_in_group("door")
@onready var npcs = get_tree().get_nodes_in_group("npc")
@onready var movePoints = get_tree().get_nodes_in_group("move_point")

var dialogBox = preload("res://prefabs/dialogue_box.tscn")
var oldManObject = preload("res://prefabs/old_man.tscn")
#var minibossObject = preload("res://prefabs/miniboss.tscn")
var switchObject = preload("res://prefabs/old_man.tscn")

signal task_finished
var isShaking = false
var rezoom = true
	
func start_cutscene(cutsceneName: String):
	var baseZoom = camera.zoom
	var _basePositioning = player.position
	camera_rig.followEnabled = false
	player.stop()

	match cutsceneName:
		"intro":
			await dialogue("...")
			camera_shake(4, 4.0)
			var target = movePoints[0]
			camera_rig.changeFollow(target)
			await camera_zoom(Vector2(.5, .5))
			player.activeGravity = false;
			doors[0].close()
			await LevelManager.rotate_temple(false, 1.5);
			await get_tree().create_timer(0.5).timeout
			camera_rig.resetFollow()
			camera_rig.followEnabled = true
			await camera_zoom(baseZoom, .6)
			player.activeGravity = true;
			await get_tree().create_timer(1.0).timeout
			await dialogue("BWA HA HA HA HA HA HA HA HA", "???")
			await dialogue("...")
			await doors[1].open()
			
			var oldMan = await spawn_object(oldManObject, movePoints[1].global_position)
			character_walk_to(movePoints[2].global_position, oldMan)
			await dialogue("Never been in a gear temple before, huh?", "Old man")
			await dialogue("They seem to be designed to be as complicated as possible. Perhaps for efficiency, perhaps due to paranoia, nobody knows why.", "Old man")
			await dialogue("What I do know is there's an eerie nature about 'em, I try to avoid them altogether.", "Old man")
			await dialogue("Speaking of, why are you here?", "Old man")
			await dialogue("I heard that there are gems...", "Jax")
			await dialogue("Oh, most certainly. One could get very rich if they were to figure out the intricacies of the place. Though nobody ever has.", "Old man")
			await dialogue("If by some miracle you manage to though, I'll be back at the town west of here. You should come see me, I'll make it worth your while.", "Old man")
			await dialogue("Now if only I could figure out how to get out of here...", "Old man")	

		"boss_intro":
			await camera_pan(movePoints[3].global_position.x, movePoints[3].global_position.y, Vector2(1.1, 1.1), .5)
			await get_tree().create_timer(1).timeout
			camera_shake(5, 4)
			#var miniboss = await spawn_object(minibossObject, movePoints[4].global_position)
			
			rezoom = false

		"ending":
			await dialogue("Hello")
			await camera_pan(400, player.position.y)
			await dialogue("Testing")
			
	if rezoom:
		await camera_pan(player.position.x, player.position.y, baseZoom)  # Reset zoom
		camera_rig.followEnabled = true
	print("Testing")
	player.resume()
	
func dialogue(text, speaker = ""):
	var box = dialogBox.instantiate()
	get_tree().current_scene.add_child(box)

	box.start_dialogue({"speaker": speaker, "text": text})

	await box.tree_exited
	
func character_walk_to(target_position: Vector2, character = player):
	character.target_position = target_position
	character.start_cutscene_walk()

	await character.reached_target
	
func spawn_object(object, position: Vector2, back = true):
	var obj = object.instantiate()
	obj.global_position = position
	var location = ("../GrasslandsTemple/Objects_back" if back 
					else "../GrasslandsTemple/Objects_front")
	get_node(location).add_child(obj)
	task_finished.emit()
	return obj

func camera_pan(x, y, zoom: Variant = null, duration: float = 1.0):
	var target = Vector2(x, y)
	var tween = create_tween()
	
	tween.parallel().tween_property(camera_rig, "position", target, duration)
	
	if zoom != null:
		tween.parallel().tween_property(camera, "zoom", zoom, duration)
	await tween.finished

func camera_zoom(zoom: Vector2, duration: float = 1.0):
	var tween = create_tween()

	tween.tween_property(camera, "zoom", zoom, duration)
	await tween.finished

func camera_shake(intensity, duration):
	var elapsed = 0.0
	var shake_speed = .1 / intensity
	
	while elapsed < duration:
		var current_intensity = intensity * (1.0 - elapsed / duration)
		shake_node.position = Vector2(
			randf_range(-current_intensity, current_intensity),
			randf_range(-current_intensity, current_intensity)
		)

		await get_tree().create_timer(shake_speed).timeout
		elapsed += shake_speed

	shake_node.position = Vector2.ZERO
		
