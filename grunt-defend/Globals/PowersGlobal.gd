extends Node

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
		"Icon" : preload("uid://b77e4f6r2rfqr"),
		"Name" : "Steel-Sheathed Boots"
	},
	PowerType.HigherCaliber : {
		"Description" : "Your bullets deal 1.1x more damage",
		"Icon" : preload("uid://cxncf504tbbkv"),
		"Name" : "Higher Caliber"
	},
	PowerType.TriggerHappy : {
		"Description" : "You fire your shotgun 1.2x faster",
		"Icon" : preload("res://Sprites/TriggerHappy.png"),
		"Name" : "Trigger Happy"
	},
	PowerType.Vegetables : {
		"Description" : "You're 1.45x tankier",
		"Icon" : preload("uid://cxpque5lqflx5"),
		"Name" : "Vegetables"
	},
	PowerType.LegDay : {
		"Description" : "You accelerate 1.2x faster",
		"Icon" : preload("uid://bchcesdbiii1f"),
		"Name" : "Leg Day"
	},
	PowerType.SlimBarrel : {
		"Description" : "Your shotgun range is 1.1x longer",
		"Icon" : preload("res://Sprites/SlimBarrel.png"),
		"Name" : "Slim Barrel"
	},
}
