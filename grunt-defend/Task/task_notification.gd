extends Control

class_name TaskNotification

var task_type : TasksGlobal.Tasks
var expire_timer : Timer

@onready var task_description: Label = $Background/TaskDescription
@onready var timer: Label = $Background/Timer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	task_description.text = TasksGlobal.task_info[task_type]["Description"]
	animation_player.play("Enter")
	
func _process(_delta: float) -> void:
	if !expire_timer: return
	var minutes : String = str(int(expire_timer.time_left/60))
	var seconds : String = str(int(expire_timer.time_left)%60)
	if seconds.length() < 2:
		seconds = "0" + seconds
		
	timer.text = "EXPIRES IN " + minutes+":"+seconds
	
	timer.text = timer.text.replace("0", "0 ")

func exit_task() -> void:
	animation_player.play("Exit")
	await animation_player.animation_finished
