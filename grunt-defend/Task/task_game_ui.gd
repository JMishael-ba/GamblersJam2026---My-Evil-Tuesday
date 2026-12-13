extends CanvasLayer
class_name TaskGameUI
@export var task_type : TasksGlobal.Tasks
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var title: Label = $Title
@onready var minigame_holder: Control = $MinigameHolder

var win_text : Array[String] = [
	"NICE!",
	"GREAT!",
	"AMAZING!",
	"WOWIE!",
	"ZAMN!",
	"EPIC!"
]

var fail_text : Array[String] = [
	"YOU SUCK!",
	"LOSER!",
	"FAILURE!",
	"YOU STINK!",
	"L!",
	"TRASH!"
]

func _ready() -> void:
	if PlayerGlobal.player.using_UI:
		await PlayerGlobal.player.OutOfUI
		
	PlayerGlobal.player.using_UI = true
	var task_game : TaskMinigame = TasksGlobal.task_info[task_type]["Game"].instantiate()
	
	minigame_holder.add_child(task_game)
	task_game.global_position = minigame_holder.global_position
	title.text = TasksGlobal.task_info[task_type]["Title"]
	
	animation_player.play("Start")
	
	task_game.start_game()
	task_game.minigame_failed.connect(task_failed)
	task_game.minigame_finished.connect(task_won)

func task_failed() -> void:
	PlayerGlobal.task_expired(task_type)
	PlayerGlobal.tasks_failed+=1
	title.text = fail_text.pick_random()
	animation_player.play("End")
	
	await animation_player.animation_finished
	queue_free()
	PlayerGlobal.player.using_UI = false
	
func task_won() -> void:
	PlayerGlobal.remove_task(task_type)
	title.text = win_text.pick_random()
	animation_player.play("End")
	
	await animation_player.animation_finished
	queue_free()
	PlayerGlobal.player.using_UI = false
	PlayerGlobal.compounded_tasks +=1
	PlayerGlobal.call_upgrades()
