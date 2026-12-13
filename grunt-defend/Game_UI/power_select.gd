extends Control

class_name PowerUp

@onready var image: TextureRect = $Image
@onready var text_label: RichTextLabel = $Image/Name
@onready var description_label: RichTextLabel = $Image/Description
@onready var button: TextureButton = $Image/Button
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var power : PowersGlobal.PowerType

var enabled : bool = false:
	set(value):
		enabled = value
		
		if value:
			on_enabled()

func _ready() -> void:
	text_label.text = PowersGlobal.power_info[power]["Name"]
	description_label.text = PowersGlobal.power_info[power]["Description"]
	image.texture = PowersGlobal.power_info[power]["Icon"]
	animation_player.play("Enter")
	button.mouse_entered.connect(hover)
	button.mouse_exited.connect(unhover)

func on_enabled() -> void:
	if button.get_global_rect().has_point(get_global_mouse_position()):
		animation_player.play("Hover")
		
func hover() -> void:
	if enabled:
		animation_player.play("Hover")
	
func unhover() -> void:
	if enabled:
		animation_player.play("Unhover")

func disappear() -> void:
	animation_player.play("Disappear")
