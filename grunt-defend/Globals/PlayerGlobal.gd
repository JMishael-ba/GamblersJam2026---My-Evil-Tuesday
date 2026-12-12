extends Node

var player : Player

#Powers
var powers : Dictionary[PowersGlobal.PowerType, int]
var power_up_screen : PowerUpScreen 
var compounding_power_ups : int = 0

#Tasks
var tasks_failed : int = 0
var game_win_time : float = 660
var task_time : float = 1
var task_time_accelerate : float = 0.05
var current_tasks : Array[TasksGlobal.Tasks]
var compounded_tasks : int = 0
var removing_task_notif : bool = false

#Task Timers
var task_timers : Dictionary[TasksGlobal.Tasks, Timer]
var upgrade_timer : Timer = Timer.new()
var new_task_timer : Timer = Timer.new()
var game_timer : Timer = Timer.new()

const POWER_UP_UI = preload("uid://der783efht2jt")

signal AddNotifTask(task : TasksGlobal.Tasks)
signal RemoveNotifTask(task : TasksGlobal.Tasks, succeeded : bool)
signal PowerAdded(power : PowersGlobal.PowerType)
signal RemovingNotification()

func _ready() -> void:
	get_tree().current_scene.add_child(upgrade_timer)
	get_tree().current_scene.add_child(new_task_timer)
	get_tree().current_scene.add_child(game_timer)
	
	upgrade_timer.one_shot = true
	upgrade_timer.timeout.connect(call_upgrades.bind(false))
	upgrade_timer.start(33)
	
	new_task_timer.one_shot = true
	new_task_timer.timeout.connect(add_task.bind(false))
	new_task_timer.start(task_time)
	
	game_timer.one_shot = true
	#set to win connection
	game_timer.start(game_win_time)

func _process(delta: float) -> void:
	task_time -= delta*task_time_accelerate

func call_upgrades(compounding : bool) -> void:
	if (!compounding):
		upgrade_timer.start(33)
	
	if (power_up_screen != null):
		compounding_power_ups +=1
		return
		
	power_up_screen = POWER_UP_UI.instantiate()
	get_tree().current_scene.add_child(power_up_screen)
	
	if compounding:
		compounding_power_ups-=1

func add_power(power : PowersGlobal.PowerType) -> void:
	PowerAdded.emit(power)
	
	if !powers.has(power):
		powers[power] = 1
	else:
		powers[power] += 1

func add_task(compounded_task : bool) -> void:
	if removing_task_notif:
		await RemovingNotification
		
	if compounded_task:
		compounded_tasks -=1
	
	if current_tasks.size() == 3:
		compounded_tasks+=1;
		new_task_timer.start(task_time)
		return
		
	var task : TasksGlobal.Tasks = TasksGlobal.Tasks.values().pick_random()
	
	while current_tasks.has(task):
		task = TasksGlobal.Tasks.values().pick_random()
		
	current_tasks.append(task)
	
	var timer : Timer = Timer.new()
	timer.wait_time = TasksGlobal.TASK_EXPIRY
	
	get_tree().current_scene.add_child(timer)
	timer.start()
	task_timers[task] = timer
	
	timer.timeout.connect(task_expired.bind(task))
	
	AddNotifTask.emit(task)
	
	if !compounded_task:
		new_task_timer.start(task_time)
	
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
