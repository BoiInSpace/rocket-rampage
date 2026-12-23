extends CharacterBody2D

@export var gravity: float = 900.0
@export var halfGravThresh: float = 10.0
@export var runAccel: float = 1000.0
@export var friction: float = 400.0
@export var airFriction: float = 260.0
var maxSpeed: Vector2 = Vector2(90.0,0)
@export var jumpSpeedY: float = -150.0
@export var jumpSpeedX: float = 115.0
@export var jumpHBoost: float = 40.0
@export var airMulti: float = 0.65
var coyoteTimer: float =  0.0
@export var coyoteTime: float = 0.1
@export var jumpBuffer: float = 0.1
var jumpBufferTimer: float = 0.0
@export var jumpCut: float = 0.4


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		if abs(velocity.y) >= halfGravThresh :
			velocity.y += gravity * delta / 2
		else: 
			velocity.y += gravity * delta
			
	# Coyote Time
	if is_on_floor():
		coyoteTimer = coyoteTime
	else:
		coyoteTimer -= delta
	
	# Handle jump.
	if Input.is_action_just_pressed("jump"):
		jumpBufferTimer = jumpBuffer
	else:
		jumpBufferTimer -= delta
		
	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("move_left", "move_right")
	@warning_ignore("unused_variable")
	var jumped := false
	if jumpBufferTimer > 0.0 and coyoteTimer > 0.0:
		velocity.y = jumpSpeedY
		coyoteTimer = 0.0
		jumpBufferTimer = 0.0
		jumped = true
		if direction:
			velocity.x = move_toward(velocity.x, direction * jumpSpeedX, jumpHBoost)
	
	var onGround := is_on_floor() and not jumped
	var airAccel := runAccel - airFriction
	if not onGround:
		airAccel = airAccel * airMulti
		
	if direction:
		if velocity.x * direction <= maxSpeed.x:
			velocity.x = move_toward(velocity.x, direction * maxSpeed.x, (runAccel - airFriction) * delta)
		elif onGround:
			velocity.x = move_toward(velocity.x, direction * maxSpeed.x, (runAccel - friction) * delta)
	elif onGround:
		velocity.x = move_toward(velocity.x, 0, friction * delta)
	else: 
		velocity.x = 0
	
	if not Input.is_action_pressed("jump") and velocity.y < jumpSpeedY * jumpCut:
		velocity.y = jumpSpeedY * jumpCut
	
	move_and_slide()
