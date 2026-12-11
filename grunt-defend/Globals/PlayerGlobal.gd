extends Node

var player : Player
var powers : Dictionary[PowersGlobal.PowerType, int]
var tasks_failed : int = 0
var current_tasks : Array[TasksGlobal.Tasks]
var task_timers : Dictionary[TasksGlobal.Tasks, Timer]
var upgrade_timer : Timer = Timer.new()

const POWER_UP_UI = preload("uid://der783efht2jt")

signal AddNotifTask(task : TasksGlobal.Tasks)
signal RemoveNotifTask(task : TasksGlobal.Tasks, succeeded : bool)
signal PowerAdded(power : PowersGlobal.PowerType)

func _ready() -> void:
	get_tree().current_scene.add_child(upgrade_timer)
	upgrade_timer.one_shot = true
	upgrade_timer.timeout.connect(call_upgrades)
	upgrade_timer.start(5)
	await upgrade_timer.timeout
	add_task(TasksGlobal.Tasks.WaterPlants)
	add_task(TasksGlobal.Tasks.TicTacToe)
	add_task(TasksGlobal.Tasks.FeedTheCat)
func call_upgrades() -> void:
	var power_up_screen : PowerUpScreen = POWER_UP_UI.instantiate()
	get_tree().current_scene.add_child(power_up_screen)
	await power_up_screen.finished
	upgrade_timer.start(5)

func add_power(power : PowersGlobal.PowerType) -> void:
	PowerAdded.emit(power)
	
	if !powers.has(power):
		powers[power] = 1
	else:
		powers[power] += 1

func add_task(task : TasksGlobal.Tasks) -> void:
	current_tasks.append(task)
	
	var timer : Timer = Timer.new()
	timer.wait_time = TasksGlobal.TASK_EXPIRY
	
	get_tree().current_scene.add_child(timer)
	timer.start()
	task_timers[task] = timer
	
	timer.timeout.connect(task_expired.bind(task))
	
	AddNotifTask.emit(task)

func remove_task(task : TasksGlobal.Tasks) -> void:
	task_timers[task].queue_free()
	task_timers.erase(task)
	current_tasks.erase(task)
	RemoveNotifTask.emit(task, true)
	
func task_expired(task : TasksGlobal.Tasks) -> void:
	task_timers[task].queue_free()
	task_timers.erase(task)
	current_tasks.erase(task)
	RemoveNotifTask.emit(task, false)
