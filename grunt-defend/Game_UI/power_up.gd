extends CanvasLayer
class_name PowerUpScreen

signal finished()
@onready var power_select_3: PowerUp = $CenterContainer/HBoxContainer/PowerSelect3
@onready var power_select_2: PowerUp = $CenterContainer/HBoxContainer/PowerSelect2
@onready var power_select: PowerUp = $CenterContainer/HBoxContainer/PowerSelect

func _ready() -> void:
	power_select.texture_button.pressed.connect(health)
	power_select_2.texture_button.pressed.connect(fire_rate)
	power_select_3.texture_button.pressed.connect(damage)

func health() -> void:
	finish()
	PlayerGlobal.player.health *= 1.5
func fire_rate() -> void:
	finish()
	PlayerGlobal.player.fire_rate.wait_time /= 1.2
func damage() -> void:
	finish()
	PlayerGlobal.player.damage *= 1.5

func finish() -> void:
	finished.emit()
	queue_free()
	
