extends Control

class_name Settings

var screen_width: int
var screen_height: int
var sliders: Array[HSlider]
var labels: Array[RichTextLabel]

@onready var master_slider: HSlider = $"Master Volume/MasterSlider"
@onready var music_slider: HSlider = $Music/MusicSlider
@onready var sfx_slider: HSlider = $"Sound Effects/SFXSlider"
func _on_texture_button_pressed() -> void:
	get_tree().paused = false
	queue_free()
		
func _on_master_slider_drag_ended(value_changed: bool) -> void:
	if value_changed:
		SettingsGlobal.master_volume = master_slider.value

func _on_music_slider_drag_ended(value_changed: bool) -> void:
	if value_changed:
		SettingsGlobal.bgm_volume = music_slider.value

func _on_sfx_slider_drag_ended(value_changed: bool) -> void:
	if value_changed:
		SettingsGlobal.sfx_volume = sfx_slider.value
