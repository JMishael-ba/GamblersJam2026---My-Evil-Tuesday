extends CanvasLayer

class_name GameUI

const POWER_ICON = preload("uid://b000x3aiwhvme")

@onready var power_stacks: HBoxContainer = $PowerStacks

var power_icons : Dictionary[PowersGlobal.PowerType, PowerIcon]

func _ready() -> void:
	PlayerGlobal.PowerAdded.connect(power_added)

func power_added(power : PowersGlobal.PowerType) -> void:
	if !power_icons.has(power):
		power_icons[power] = POWER_ICON.instantiate()
		
		power_stacks.add_child(power_icons[power])
		
		power_icons[power].texture_rect.texture = PowersGlobal.power_info[power]["Icon"]
	
	power_icons[power].stacks+=1
