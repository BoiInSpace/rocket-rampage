extends Area2D

@onready var blast_animation: AnimatedSprite2D = $Blast_animation

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	blast_animation.animation_finished.connect(queue_free)
	blast_animation.play("explosion")

func _on_body_entered(target: Node2D) -> void:
	if target.has_method("take_damage"):
		target.take_damage(1)
