extends CanvasLayer

class_name GameUI

const POWER_ICON = preload("uid://b000x3aiwhvme")
const TASK_NOTIFICATION = preload("uid://bhtlvoo1aw7jd")

@onready var power_stacks: HBoxContainer = $PowerStacks
@onready var task_bar: VBoxContainer = $TaskBar
@onready var compounded_task_timer: Timer = $CompoundedTaskTimer

var power_icons : Dictionary[PowersGlobal.PowerType, PowerIcon]
var task_notifications : Dictionary[TasksGlobal.Tasks, TaskNotification]

func _ready() -> void:
	PlayerGlobal.PowerAdded.connect(power_added)
	PlayerGlobal.AddNotifTask.connect(task_added)
	PlayerGlobal.RemoveNotifTask.connect(task_remove)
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
