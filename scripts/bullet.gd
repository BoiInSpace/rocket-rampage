extends CharacterBody2D
const BLAST = preload("res://scenes/blast.tscn")

#region Variables
@export var fwAcceleration: float = 450.0
@export var fwVelocityInitial: float = 240.0
@export var maxVelocity: float  = 500.0
@export var fwVelocity: float = fwVelocityInitial

@export var fwLifeTime: float = 1.5
var fwLifeTimer: float = fwLifeTime
#endregion

func _process(delta: float) -> void:
	
	#region Timers
	fwLifeTimer -= delta
	if fwLifeTimer <= 0.0:
		explode()
		return
	#endregion
	
	fwVelocity = move_toward(fwVelocity, maxVelocity, fwAcceleration * delta)
	velocity = transform.x * fwVelocity
	
	var hit := move_and_collide(velocity * delta)
	if hit:
		var slideDirection := velocity.slide(hit.get_normal())
		if slideDirection.length() < 1.0:
			fwVelocity = 0.0
			fwAcceleration = 0.0
		else:
			rotation = slideDirection.angle()
		
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
	
func explode() -> void:
	var blast = BLAST.instantiate()
	get_tree().root.add_child(blast)
	blast.position = global_position
	queue_free()
