extends Control

class_name PowerUp

enum PowerType {
	SteelSheath,
	HigherCaliber,
	TriggerHappy,
	Vegetables,
	LegDay,
	SlimBarrel
}

var power_info : Dictionary[PowerType, Dictionary] = {
	PowerType.SteelSheath : {
		"Description" : "You decelerate 1.2x faster",
		"Icon" : preload("uid://ckhx41j1wrbw5"),
		"Name" : "Steel-Sheathed Boots"
	},
	PowerType.HigherCaliber : {
		"Description" : "You decelerate 1.1x faster",
		"Icon" : preload("uid://ckhx41j1wrbw5"),
		"Name" : "Higher Caliber"
	},
	PowerType.TriggerHappy : {
		"Description" : "You fire your shotgun 1.2x faster",
		"Icon" : preload("uid://ckhx41j1wrbw5"),
		"Name" : "Trigger Happy"
	},
	PowerType.Vegetables : {
		"Description" : "You're 1.45x tankier",
		"Icon" : preload("uid://ckhx41j1wrbw5"),
		"Name" : "Vegetables"
	},
	PowerType.LegDay : {
		"Description" : "You 1.2x faster to top speed",
		"Icon" : preload("uid://ckhx41j1wrbw5"),
		"Name" : "Leg Day"
	},
	PowerType.SlimBarrel : {
		"Description" : "Your shotgun range is 1.1x longer",
		"Icon" : preload("uid://ckhx41j1wrbw5"),
		"Name" : "Slim Barrel"
	},
}
@onready var image: TextureRect = $Image
@onready var text_label: RichTextLabel = $Image/Name
@onready var description_label: RichTextLabel = $Image/Description
@onready var button: TextureButton = $Image/Button

@export var power : PowerType

func _ready() -> void:
	text_label.text = power_info[power]["Name"]
	description_label.text = power_info[power]["Description"]
	image.texture = power_info[power]["Icon"]
	
