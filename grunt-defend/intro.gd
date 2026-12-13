extends Control

@onready var scene: TextureRect = $Scene
@onready var animation_player: AnimationPlayer = $ColorRect/AnimationPlayer

var scene_pack : Array[CompressedTexture2D] = [
	preload("uid://dh1pfxghu185m"),
	preload("uid://b1skm1rk3f7nx"),
	preload("uid://bgcnyjqg3lnj0"),
	preload("uid://qyjho84ywprk"),
	preload("uid://dusi5flaf4ioa")
]

var index : int = 0
var loading : bool = false

const INTRO_SFX = preload("res://SFX/Bowser fart - Incredible GassyXd3.mp3")

func _ready() -> void:
	animation_player.play("Out")
	AudioHandler.create_temporary_audio(self, INTRO_SFX, 0, 1, "Music")
	scene.size = get_viewport_rect().size

func _process(_delta: float) -> void:
	scene.size = get_viewport_rect().size

func _input(event: InputEvent) -> void:
	if loading: return
	if !event is InputEventKey: return
	loading = true
	index+=1
	animation_player.play("In")
	await animation_player.animation_finished
	
	if index == scene_pack.size():
		get_tree().change_scene_to_file("res://scenes/world.tscn")
		return
	loading = false
	animation_player.play("Out")
	scene.texture = scene_pack[index]
