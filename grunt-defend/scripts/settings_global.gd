extends Node

const SETTINGS_MENU = preload("res://scenes/settings.tscn")

var master_volume: float:
	set (new_volume):
		AudioServer.set_bus_volume_db(master_bus, new_volume)
var bgm_volume: float = 50:
	set (new_volume):
		AudioServer.set_bus_volume_db(bgm_bus, new_volume)
var sfx_volume: float = 50:
	set (new_volume):
		AudioServer.set_bus_volume_db(sfx_bus, new_volume)
var master_bus: int
var bgm_bus: int
var sfx_bus: int

var settings_menu: Settings
var canvas_layer : CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	master_bus = AudioServer.get_bus_index("Master")
	bgm_bus = AudioServer.get_bus_index("BGM")
	sfx_bus = AudioServer.get_bus_index("SFX")
	
func _input(_event: InputEvent) -> void:
	if Input.is_action_just_released("open_settings"):
		if !settings_menu:
			get_tree().paused = true
			settings_menu = SETTINGS_MENU.instantiate()
			canvas_layer = CanvasLayer.new()
			canvas_layer.add_child(settings_menu)
			get_tree().current_scene.add_child(canvas_layer)
			# PlayerGlobal.player_UI.add_child(settings_menu) - needs player autoload script and player ui
		else:
			canvas_layer.queue_free()
			get_tree().paused = false
