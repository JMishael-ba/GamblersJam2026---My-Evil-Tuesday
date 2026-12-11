extends Control

class_name PowerIcon

var color_values : Array[Color] = [
	Color.WHITE,
	Color("#9ab2ff"),
	Color("#00c6f0"),
	Color("#ceb200"),
	Color("#ff4342"),
	Color("#ac01e4"),
]

var stacks : int = 0:
	set(value):
		stacks = value
		label.text = str(value)
		if stacks-1 < color_values.size():
			label.add_theme_color_override("font_color", color_values[stacks-1])

@onready var texture_rect: TextureRect = $TextureRect
@onready var label: Label = $TextureRect/Label
