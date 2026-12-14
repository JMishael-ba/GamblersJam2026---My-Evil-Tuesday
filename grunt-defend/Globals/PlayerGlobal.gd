extends Node

var player : Player

#Load Cigar Images
var cigar_images : Array[CompressedTexture2D]

#Powers
var powers : Dictionary[PowersGlobal.PowerType, int]
var power_up_screen : PowerUpScreen 
var compounding_power_ups : int = 0

#Tasks
var tasks_failed : int = 0
var game_win_time : float = 660
var task_time : float = 40
var task_time_accelerate : float = 0.02
var current_tasks : Array[TasksGlobal.Tasks]
var compounded_tasks : int = 0
var removing_task_notif : bool = false

#Task Timers
var task_timers : Dictionary[TasksGlobal.Tasks, Timer]
var upgrade_timer : Timer = Timer.new()
var new_task_timer : Timer = Timer.new()
var game_timer : Timer = Timer.new()
var music : AudioStreamPlayer

const POWER_UP_UI = preload("uid://der783efht2jt")
const THE_PLAYER_S_DISS_TRACK = preload("uid://dq04nrv7ejl6x")

signal AddNotifTask(task : TasksGlobal.Tasks)
signal RemoveNotifTask(task : TasksGlobal.Tasks, succeeded : bool)
signal PowerAdded(power : PowersGlobal.PowerType)
signal RemovingNotification()
signal GameWon()

func _ready() -> void:
	var directory : DirAccess = DirAccess.open("res://Sprites/cigarette_sprites/")
	
	if (!directory):
		push_warning("Room data could not be loaded!")
		return
	
	directory.list_dir_begin()
	
	for file : String in directory.get_files():
		if (file.contains(".import")):
			var cigar_sprite : CompressedTexture2D = load(directory.get_current_dir() + "/" + file.trim_suffix(".import"))
			cigar_images.append(cigar_sprite)

func reinitialize() -> void:
	upgrade_timer = Timer.new()
	new_task_timer = Timer.new()
	game_timer = Timer.new()
	task_timers.clear()
	current_tasks.clear()
	task_time = 40
	
func start_game() -> void:
	get_tree().current_scene.add_child(upgrade_timer)
	get_tree().current_scene.add_child(new_task_timer)
	get_tree().current_scene.add_child(game_timer)
	
	upgrade_timer.one_shot = false
	upgrade_timer.timeout.connect(call_upgrades)
	upgrade_timer.start(33)
	
	new_task_timer.one_shot = true
	new_task_timer.timeout.connect(add_task.bind(false))
	new_task_timer.start(task_time)
	
	game_timer.one_shot = true
	game_timer.timeout.connect(game_won)
	game_timer.start(game_win_time)
	
	music = AudioStreamPlayer.new()
	get_tree().current_scene.add_child(music)
	music.bus = "Music"
	music.stream = THE_PLAYER_S_DISS_TRACK
	music.volume_db = -10
	music.process_mode = Node.PROCESS_MODE_ALWAYS
	music.play()
	
	add_task(true)

func _process(delta: float) -> void:
	task_time -= delta*task_time_accelerate
	
	if music:
		music.pitch_scale = 1.5 - (game_timer.time_left/game_win_time)*0.5

func removePlayerHealth(damage):
	if player != null and player.rolling == false:
		player.health-=damage

func call_upgrades() -> void:
	compounding_power_ups +=1
	if (power_up_screen != null): return
	
	power_up_screen = POWER_UP_UI.instantiate()
	get_tree().current_scene.add_child(power_up_screen)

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
	if (!task_timers.has(task)): return
	task_timers[task].queue_free()
	task_timers.erase(task)
	current_tasks.erase(task)
	RemoveNotifTask.emit(task, true)
	
func task_expired(task : TasksGlobal.Tasks) -> void:
	if (!task_timers.has(task)): return
	task_timers[task].queue_free()
	task_timers.erase(task)
	current_tasks.erase(task)
	RemoveNotifTask.emit(task, false)

func game_won() -> void:
	GameWon.emit()
	music.stop()
	
