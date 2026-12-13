extends CanvasLayer

class_name GameUI

const POWER_ICON = preload("uid://b000x3aiwhvme")
const TASK_NOTIFICATION = preload("uid://bhtlvoo1aw7jd")

@onready var power_stacks: HBoxContainer = $PowerStacks
@onready var task_bar: VBoxContainer = $TaskBar
@onready var compounded_task_timer: Timer = $CompoundedTaskTimer
@onready var health_bar_icon: TextureRect = $HealthBarIcon
@onready var health_label: Label = $HealthBarIcon/HealthLabel
@onready var time: Label = $TimerBomb/Time
@onready var bomb_animator: AnimationPlayer = $TimerBomb/BombAnimator
@onready var health_animator: AnimationPlayer = $HealthBarIcon/HealthAnimator

var power_icons : Dictionary[PowersGlobal.PowerType, PowerIcon]
var task_notifications : Dictionary[TasksGlobal.Tasks, TaskNotification]

var cigar_images : Array[CompressedTexture2D]
var cigar_index : int = 0:
	set(value):
		cigar_index = clamp(value, 0, 95)
var displayed_health : int

func _ready() -> void:
	var directory : DirAccess = DirAccess.open("res://Sprites/cigarette_sprites/")
	
	if (!directory):
		push_warning("Room data could not be loaded!")
		return
	
	directory.list_dir_begin()
	
	for file : String in directory.get_files():
		if (file.contains(".import")): continue
		var cigar_sprite : CompressedTexture2D = load(directory.get_current_dir() + "/" + file)
		cigar_images.append(cigar_sprite)
	
	PlayerGlobal.PowerAdded.connect(power_added)
	PlayerGlobal.AddNotifTask.connect(task_added)
	PlayerGlobal.RemoveNotifTask.connect(task_remove)
	PlayerGlobal.player.HealthUpdated.connect(health_updated)
	
	health_updated(PlayerGlobal.player.health)
	bomb_animator.play("Loop")

func _process(_delta: float) -> void:
	var chosen_image : CompressedTexture2D = cigar_images[cigar_index]
	
	if health_bar_icon.texture != chosen_image:
		health_bar_icon.texture = chosen_image
	
	if str(PlayerGlobal.player.health) != health_label.text:
		health_label.text = str(displayed_health) + "/" + str(PlayerGlobal.player.max_health)
		health_label.text = health_label.text.replace("0", "0 ")
	
	var minutes : String = str(int(PlayerGlobal.game_timer.time_left/60))
	var seconds : String = str(int(PlayerGlobal.game_timer.time_left)%60)
	
	if seconds.length() < 2:
		seconds = "0" + seconds
	
	time.text = minutes+":"+seconds
	
func health_updated(health : int) -> void:
	var max_health : int = PlayerGlobal.player.max_health
	var ratio : float = float(health) / float(max_health)
	var difference = float(abs(displayed_health - health)) / float(max_health)
	var index : int = (cigar_images.size()-1) - int((cigar_images.size()-1)*ratio)
	var tween : Tween = create_tween()
	
	tween.tween_property(self, "cigar_index", index, 0.5).set_trans(Tween.TRANS_SINE)
	tween.play()
	tween.parallel()
	tween.tween_property(self, "displayed_health", health, 0.5).set_trans(Tween.TRANS_SINE)
	tween.play()
	
	if health < displayed_health:
		if difference >= 0.2:
			health_animator.play("Critically_Damaged")
		else:
			health_animator.play("Damaged")
	
func power_added(power : PowersGlobal.PowerType) -> void:
	if !power_icons.has(power):
		power_icons[power] = POWER_ICON.instantiate()
		
		power_stacks.add_child(power_icons[power])
		
		power_icons[power].texture_rect.texture = PowersGlobal.power_info[power]["Icon"]
	
	power_icons[power].stacks+=1

func task_added(task : TasksGlobal.Tasks) -> void:
	task_notifications[task] = TASK_NOTIFICATION.instantiate()
	task_notifications[task].task_type = task
	task_notifications[task].expire_timer = PlayerGlobal.task_timers[task]
	
	task_bar.add_child(task_notifications[task])

func task_remove(task : TasksGlobal.Tasks, _succeeded : bool) -> void:
	PlayerGlobal.removing_task_notif = true
	
	await task_notifications[task].exit_task()
	task_notifications[task].queue_free()
	task_notifications[task] = null
	
	PlayerGlobal.removing_task_notif = false
	PlayerGlobal.RemovingNotification.emit()
	
	if (PlayerGlobal.compounded_tasks > 0):
		PlayerGlobal.add_task(true)
