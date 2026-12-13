extends Control

const SETTINGS_MENU = preload("res://scenes/settings.tscn")
@onready var animation_player: AnimationPlayer = $ColorRect/AnimationPlayer

var settings_menu : Settings

func _on_play_pressed() -> void:
	animation_player.play("In")
	await animation_player.animation_finished
	get_tree().change_scene_to_file("res://scenes/intro.tscn")

func _on_settings_pressed() -> void:
	settings_menu = SETTINGS_MENU.instantiate()
	add_child(settings_menu)

func _on_quit_pressed() -> void:
	get_tree().quit()
