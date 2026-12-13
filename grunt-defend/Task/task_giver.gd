extends Node2D

class_name TaskGiver

const TASK_GAME_UI = preload("uid://c2d6m5flyp8of")

@export var task_type : TasksGlobal.Tasks

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var label: Label = $Control/Label

var proximity : bool = false
var active : bool = false
var task_game : TaskGameUI

func _ready() -> void:
	label.scale = Vector2(0,0)
	label.text = "E to " + TasksGlobal.task_info[task_type]["Title"]
	PlayerGlobal.AddNotifTask.connect(new_task)
	PlayerGlobal.RemoveNotifTask.connect(removed_task)

func new_task(task : TasksGlobal.Tasks) -> void:
	if task == task_type:
		active = true
		
		if proximity:
			animation_player.play("ShowText")

func removed_task(task : TasksGlobal.Tasks, _succeeded : bool) -> void:
	if task == task_type:
		active = false
		
		if proximity:
			animation_player.play("HideText")
		
func _on_area_2d_area_entered(_area: Area2D) -> void:
	proximity = true
	
	if active:
		animation_player.play("ShowText")

func _on_area_2d_area_exited(_area: Area2D) -> void:
	proximity = false
	
	if active:
		animation_player.play("HideText")

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("Interact") && !task_game && active && proximity && !PlayerGlobal.player.using_UI:
		task_game = TASK_GAME_UI.instantiate()
		task_game.task_type = task_type
		
		get_tree().current_scene.add_child(task_game)
