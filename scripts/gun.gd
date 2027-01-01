extends Sprite2D

const BULLET = preload("res://scenes/bullets.tscn")
@onready var release: Marker2D = $"../release"
@onready var sprite_firework: Sprite2D = $"."

func _ready() -> void:
	print("gun ready, ammo = ", Global.ammoAmount)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	look_at(get_global_mouse_position())
	rotation_degrees = wrap(rotation_degrees, 0, 360)
	if rotation_degrees > 90 and rotation_degrees < 270:
		scale.y = -1
	else:
		scale.y = 1
	if Global.ammoAmount > 0:
		sprite_firework.visible = true
		if Input.is_action_just_pressed("shoot"):
			Global.ammoAmount -= 1
			var bullet_instance = BULLET.instantiate()
			get_tree().root.add_child(bullet_instance)
			bullet_instance.global_position = release.global_position
			bullet_instance.rotation = rotation
			bullet_instance.global_scale = global_scale
	else:
		sprite_firework.visible = false
