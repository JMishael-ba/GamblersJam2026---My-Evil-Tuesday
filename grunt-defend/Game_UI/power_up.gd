extends CanvasLayer
class_name PowerUpScreen

const POWER_SELECT = preload("uid://3lkl46hly7f2")

@onready var h_box_container: HBoxContainer = $CenterContainer/HBoxContainer

signal finished()

func _ready() -> void:
	PlayerGlobal.player.using_UI = true
	
	var selected : Array[PowerUp.PowerType]
	
	while selected.size() < 3:
		var power : PowerUp.PowerType = PowerUp.PowerType.values().pick_random()
		
		if !selected.has(power):
			selected.append(power)
	
	for power_up : PowerUp.PowerType in selected:
		var power_select : PowerUp = POWER_SELECT.instantiate()
		power_select.power = power_up
		
		h_box_container.add_child(power_select)
		power_select.button.pressed.connect(power_chosen.bind(power_up))

func power_chosen(power : PowerUp.PowerType) -> void:
	match(power):
		PowerUp.PowerType.SteelSheath:
			steel_sheathed()
		PowerUp.PowerType.HigherCaliber:
			higher_caliber()
		PowerUp.PowerType.TriggerHappy:
			trigger_happy()
		PowerUp.PowerType.Vegetables:
			vegetables()
		PowerUp.PowerType.LegDay:
			leg_day()
		PowerUp.PowerType.SlimBarrel:
			slim_barrel()
	finish()

func steel_sheathed() -> void:
	PlayerGlobal.player.deceleration *=1.2
func higher_caliber() -> void:
	PlayerGlobal.player.damage *= 1.5
func trigger_happy() -> void:
	PlayerGlobal.player.fire_rate.wait_time /= 1.2
func vegetables() -> void:
	PlayerGlobal.player.health *= 1.5
func leg_day() -> void:
	PlayerGlobal.player.acceleration *=1.2
func slim_barrel() -> void:
	var extra_width : float = PlayerGlobal.player.blast_shape.shape.size.x * 0.1
	PlayerGlobal.player.blast_shape.shape.size.x += extra_width
	PlayerGlobal.player.blast_shape.position.x = PlayerGlobal.player.blast_shape.shape.size.x*0.5

func finish() -> void:
	PlayerGlobal.player.using_UI = false
	finished.emit()
	queue_free()
	
