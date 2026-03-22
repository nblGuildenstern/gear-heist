extends CharacterBody2D

@export var base_speed = 60
signal reached_target

var target_position = Vector2.ZERO
var walking_to_target = false

func _physics_process(_delta):
	if walking_to_target:
		if position.x < target_position.x:
			velocity.x = base_speed
		else:
			velocity.x = -base_speed
			
		if position.distance_to(target_position) < 5:
			velocity = Vector2.ZERO
			walking_to_target = false
			emit_signal("reached_target")
			

	move_and_slide()
	
	if velocity.length() > 0:
		$AnimatedSprite2D.play("walk")
	else:
		$AnimatedSprite2D.stop()
		
	
func start_cutscene_walk():
	walking_to_target = true
