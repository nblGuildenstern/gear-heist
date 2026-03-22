extends CharacterBody2D

@export var gravity = 1200
var activeGravity = true
@export var base_speed = 60
@export var run_speed = 100
var speed = base_speed
@export var jump_force = -300
var can_move = true
signal reached_target
var target_position = Vector2.ZERO
var walking_to_target = false
@export var resetPoint: Node2D

func _physics_process(delta):

	# Apply gravity
	if not is_on_floor() and activeGravity:
		velocity.y += gravity * delta
		
	if walking_to_target:
		if position.x < target_position.x:
			velocity.x = base_speed
		else:
			velocity.x = -base_speed

		if position.distance_to(target_position) < 5:
			velocity = Vector2.ZERO
			walking_to_target = false
			emit_signal("reached_target")
	
	# Movement
	if Input.is_action_pressed("ui_shift"):
		speed = run_speed
	else:
		speed = base_speed

	if can_move:
		var direction = Input.get_axis("ui_left", "ui_right")
		velocity.x = direction * speed

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor() and can_move:
		velocity.y = jump_force
		
	if Input.is_action_just_pressed("reset"):
		position.x = resetPoint.position.x
		position.y = resetPoint.position.y
		
	move_and_slide()
	
	if velocity.length() > 60:
		$AnimatedSprite2D.play("run")
	elif velocity.length() > 0:
		$AnimatedSprite2D.play("walk")
	else:
		$AnimatedSprite2D.play("idle")

	if velocity.x < 0:
		$AnimatedSprite2D.flip_h = true
	elif velocity.x > 0:
		$AnimatedSprite2D.flip_h = false
		

func start_cutscene_walk():
	walking_to_target = true
		
func stop():
	can_move = false
	velocity = Vector2.ZERO
	$AnimatedSprite2D.play("idle")
	set_physics_process(false)
	
func resume():
	can_move = true
	set_physics_process(true)
	
	
