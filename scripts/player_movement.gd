extends CharacterBody2D
#region Variables
@export var gravity: float = 900.0
@export var halfGravLimit: float = 40.0
@export var maxAirFall: float = 160.0
@export var maxWallFall: float = 40.0
@export var maxFall: float = 40.0
@export var jumpSpeedY: float = -105.0
@export var jumpSpeedX: float = 40.0
@export var airMulti: float = 0.65
var maxSpeed: Vector2 = Vector2(90.0,0)

@export var runAccel: float = 1000.0
@export var friction: float = 400.0

@export var wallFriction: float = -400.0
@export var wallJumpSpeedX: float = maxSpeed.x + jumpSpeedX
@export var wallJumpCheckDistance = 2.0

@export var coyoteTime: float = .1
var coyoteTimer: float =  0.0
@export var jumpBuffer: float = 0.08
var jumpBufferTimer: float = 0.0
@export var varJumpTime: float = 0.2
var varJumpTimer: float = 0.0
@export var wallJumpForceTime: float = 0.16
var wallJumpForceTimer: float = 0.0
#endregion

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	var jumpedOngoing := Input.is_action_pressed("jump")
	var jumpedFrame := Input.is_action_just_pressed("jump")
	var onGround := is_on_floor()
	var onWall := is_on_wall()
	var wallRight := test_move(global_transform, Vector2(wallJumpCheckDistance, 0))
	var wallLeft := test_move(global_transform, Vector2(-wallJumpCheckDistance, 0))
	var awayFromWall := 0.0 #which direction is away from the wall (0 = no wall)
	
	if wallRight:
		awayFromWall = -1.0
	elif wallLeft:
		awayFromWall = 1.0
		
	var wallHold :=  direction * awayFromWall < 0
	var wallPush :=  direction * awayFromWall > 0
	var groundJump := jumpBufferTimer > 0.0 and coyoteTimer > 0.0
	var wallJump := !groundJump and !onGround and jumpBufferTimer > 0.0 and awayFromWall != 0
	
	#region timers
	#Coyote Time
	if onGround:
		coyoteTimer = coyoteTime
	else:
		coyoteTimer -= delta
		
	# Jump Timer
	if jumpedFrame: 
		jumpBufferTimer = jumpBuffer
	else:
		jumpBufferTimer -= delta
		
	# Variable Jump Timer
	if groundJump or wallJump:
		varJumpTimer = varJumpTime
	else:
		varJumpTimer -= delta
		
	# Wall Force Timer
	wallJumpForceTimer -= delta

	#endregion
	
	#region Gravity
	if not onGround:
		if onWall and velocity.y > 0 and wallHold:
			velocity.y += (gravity + wallFriction) * delta
			maxFall = maxWallFall
		elif abs(velocity.y) <= halfGravLimit:
			velocity.y += gravity * delta / 2
			maxFall = maxAirFall
		else: 
			velocity.y += gravity * delta
			maxFall = maxAirFall
		velocity.y = min(velocity.y, maxFall)
	#endregion
	
	#region Movement
	if wallJumpForceTimer <= 0.0:
		var totalAccel := runAccel
		if onGround:
			if velocity.x * direction >= maxSpeed.x:
				if jumpBufferTimer <= 0.0:
					velocity.x = maxSpeed.x * direction
				totalAccel = 0
			elif velocity.x * direction <= maxSpeed.x and direction != 0:
				totalAccel = runAccel
			elif direction == 0:
				totalAccel = friction
		elif !onGround: 
			totalAccel *= airMulti
		velocity.x = move_toward(velocity.x, direction * maxSpeed.x, totalAccel * delta)
	#endregion
	
	#region Jumping
	if groundJump:
		velocity.y = jumpSpeedY
		velocity.x += (jumpSpeedX * direction)
		coyoteTimer = 0.0
		jumpBufferTimer =  0.0
	elif wallJump:
		velocity.y = jumpSpeedY
		jumpBufferTimer =  0.0
		if wallPush:
			velocity.y = jumpSpeedY
			velocity.x = wallJumpSpeedX * awayFromWall
			jumpBufferTimer =  0.0
			wallJumpForceTimer = wallJumpForceTime
			
	if varJumpTimer > 0.0:
		if jumpedOngoing and !is_on_ceiling():
			velocity.y = min(velocity.y , jumpSpeedY)
		else:
			varJumpTimer = 0
	#endregion
	
	move_and_slide()
