extends Control

@onready var video_stream_player: VideoStreamPlayer = $VideoStreamPlayer
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var retry: TextureButton = $Retry
@onready var quit: TextureButton = $Quit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await video_stream_player.finished
	animation_player.play("Enter")
	retry.pressed.connect(retry_game)
	quit.pressed.connect(quit_game)
	
func retry_game() -> void:
	PlayerGlobal.reinitialize()
	get_tree().change_scene_to_file("res://scenes/world.tscn")
	
func quit_game() -> void:
	get_tree().quit()
