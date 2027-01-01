extends AnimatedSprite2D



func _process(_delta: float) -> void:
	updateDisplay()

#@onready var ammo_display: AnimatedSprite2D = $Ammo_Display
#
#func _ready() -> void:
#	updateDisplay()
#
#func _process(_delta: float) -> void:
#	updateDisplay()
#	print(Global.ammoAmount)
#
func updateDisplay() -> void:
	animation = "ammo"
	frame = Global.ammoAmount
