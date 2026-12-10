extends Control

class_name Settings

var screen_width: int
var screen_height: int
var sliders: Array[HSlider]
var labels: Array[RichTextLabel]

@onready var settings: Settings = $"."
@onready var settings_background: TextureRect = $SettingsBackground
@onready var exit_button: TextureButton = $ExitButton
@onready var master: HSlider = $Master
@onready var bgm: HSlider = $BGM
@onready var sfx: HSlider = $SFX
@onready var master_label: RichTextLabel = $Master/RichTextLabel
@onready var bgm_label: RichTextLabel = $BGM/RichTextLabel
@onready var sfx_label: RichTextLabel = $SFX/RichTextLabel

func _ready() -> void:
	screen_width = get_viewport_rect().size.x
	screen_height = get_viewport_rect().size.y
	sliders.append(master)
	sliders.append(bgm)
	sliders.append(sfx)
	labels.append(master_label)
	labels.append(bgm_label)
	labels.append(sfx_label)
	
	settings.size.x = screen_width * 0.75
	settings.size.y = screen_height * 2 / 3
	settings.position.x = screen_width / 8
	settings.position.y = screen_height / 6
	settings_background.size.x = settings.size.x
	settings_background.size.y = settings.size.y
	exit_button.size.x = screen_width / 16
	exit_button.size.y = screen_height / 12
	exit_button.position.x = settings.size.x - exit_button.size.x
	exit_button.position.y = 0
	for i in 3:
		sliders[i].size.x = screen_width / 3.2
		sliders[i].size.y = screen_height / 24
		sliders[i].position.x = settings.size.x * 19 / 48
		sliders[i].position.y = (i + 2) * screen_height / 2
	
	master.value = SettingsGlobal.master_volume
	bgm.value = SettingsGlobal.bgm_volume
	sfx.value = SettingsGlobal.sfx_volume
	
func _on_texture_button_pressed() -> void:
	get_tree().paused = false
	queue_free()
	

func _on_master_drag_ended(value_changed: bool) -> void:
	if value_changed:
		SettingsGlobal.master_volume = master.value
		
func _on_bgm_drag_ended(value_changed: bool) -> void:
	if value_changed:
		SettingsGlobal.bgm_volume = bgm.value
		
func _on_sfx_drag_ended(value_changed: bool) -> void:
	if value_changed:
		SettingsGlobal.sfx_volume = sfx.value
