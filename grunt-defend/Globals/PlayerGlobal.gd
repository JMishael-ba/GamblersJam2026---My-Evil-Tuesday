extends Node

var player : Player
var powers : Array
var upgrade_timer : Timer = Timer.new()

const POWER_UP_UI = preload("uid://der783efht2jt")


func _ready() -> void:
	get_tree().current_scene.add_child(upgrade_timer)
	upgrade_timer.one_shot = true
	upgrade_timer.timeout.connect(call_upgrades)
	upgrade_timer.start(5)
	
func call_upgrades() -> void:
	var power_up_screen : PowerUpScreen = POWER_UP_UI.instantiate()
	get_tree().current_scene.add_child(power_up_screen)
	await power_up_screen.finished
	upgrade_timer.start(5)
