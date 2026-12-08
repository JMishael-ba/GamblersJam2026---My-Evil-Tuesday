extends CharacterBody2D
class_name Player

const MAX_SPEED : float = 1000
const ACCELERATION : float = 600
const DECELERATION : float = 300
const ROLL : float = 2000
const RECOIL : float = 600

var stamina : float = 100
var rolling : bool = false

@onready var roll_timer: Timer = $RollTimer

func _ready() -> void:
	roll_timer.timeout.connect(roll_ended)
	
func _physics_process(delta: float) -> void:
	player_walk(delta)
	player_roll()
	player_shoot()
	move_and_slide()

func player_walk(delta : float) -> void:
	if rolling: return
	var direction : Vector2 = get_move_dir()
	
	if direction != Vector2.ZERO:
		velocity += direction*delta*ACCELERATION
		velocity = velocity.normalized()*min(velocity.length(), MAX_SPEED)
	elif (velocity != Vector2.ZERO):
		velocity -= velocity.normalized()*delta*DECELERATION
		
		if (velocity.length() < 100):
			velocity = Vector2.ZERO

func player_roll() -> void:
	if rolling: return
	
	var direction : Vector2 = get_move_dir()
	
	if direction && Input.is_action_just_released("Roll"):
		roll_timer.start()
		rolling = true
		velocity = ROLL*direction
	
func player_shoot() -> void:
	if Input.is_action_just_pressed("Shoot"):
		var direction : Vector2 = -(get_local_mouse_position()-position).normalized()
		
		velocity += RECOIL*direction
	

func get_move_dir() -> Vector2:
	var x_direction : float = Input.get_axis("Walk_Left", "Walk_Right")
	var y_direction : float = Input.get_axis("Walk_Up", "Walk_Down")
	return Vector2(x_direction, y_direction).normalized()

func roll_ended() -> void:
	if get_move_dir() == Vector2.ZERO:
		velocity = Vector2.ZERO
	rolling = false
