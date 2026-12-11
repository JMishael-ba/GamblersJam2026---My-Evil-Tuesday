extends CanvasLayer
class_name PowerUpScreen

const POWER_SELECT = preload("uid://3lkl46hly7f2")

@onready var h_box_container: HBoxContainer = $CenterContainer/HBoxContainer
@onready var color: ColorRect = $Color
@onready var power_intervals: Timer = $PowerIntervals

var power_ups : Array[PowerUp]
var active : bool = true

signal finished()

func _ready() -> void:
	if PlayerGlobal.player.using_UI:
		await PlayerGlobal.player.OutOfUI
		
	PlayerGlobal.player.using_UI = true
	
	var selected : Array[PowersGlobal.PowerType]
	
	while selected.size() < 3:
		var power : PowersGlobal.PowerType = PowersGlobal.PowerType.values().pick_random()
		
		if !selected.has(power):
			selected.append(power)
	
	for power_up : PowersGlobal.PowerType in selected:
		var power_select : PowerUp = POWER_SELECT.instantiate()
		power_select.power = power_up
		
		power_ups.append(power_select)
		
		h_box_container.add_child(power_select)
		power_intervals.start()
		await power_intervals.timeout
	
	await power_ups[2].animation_player.animation_finished
	enable_power_up_select(true)

func power_chosen(power : PowersGlobal.PowerType) -> void:
	if !active: return
	PlayerGlobal.add_power(power)
		
	match(power):
		PowersGlobal.PowerType.SteelSheath:
			steel_sheathed()
		PowersGlobal.PowerType.HigherCaliber:
			higher_caliber()
		PowersGlobal.PowerType.TriggerHappy:
			trigger_happy()
		PowersGlobal.PowerType.Vegetables:
			vegetables()
		PowersGlobal.PowerType.LegDay:
			leg_day()
		PowersGlobal.PowerType.SlimBarrel:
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
	active = false
	PlayerGlobal.player.using_UI = false
	
	enable_power_up_select(false)
	for power_select : PowerUp in power_ups:
		power_select.animation_player.play("Disappear")
		power_intervals.start()
		await power_intervals.timeout
	
	await power_ups[2].animation_player.animation_finished
	
	if PlayerGlobal.compounding_power_ups > 0:
		PlayerGlobal.call_upgrades(true)
		
	finished.emit()
	queue_free()
	
func enable_power_up_select(enabled : bool) -> void:
	for power_select : PowerUp in power_ups:
		if enabled:
			power_select.button.pressed.connect(power_chosen.bind(power_select.power))
		else:
			power_select.button.pressed.disconnect(power_chosen)
		power_select.enabled = enabled
