extends Control

class_name TaskMinigame

@export var task_type : TasksGlobal.Tasks

signal minigame_finished()
signal minigame_failed()

var failed : bool = false
func _ready() -> void:
	PlayerGlobal.RemoveNotifTask.connect(expired)

func expired(task : TasksGlobal.Tasks, succeeded : bool) -> void:
	if task == task_type && !succeeded:
		fail_minigame()
		
func start_game() -> void:
	pass

func exit_game() -> void:
	minigame_finished.emit()

func fail_minigame() -> void:
	if failed: return # avoid circular thing loop pmo this system was made while so tired at night
	failed = true
	minigame_failed.emit()
