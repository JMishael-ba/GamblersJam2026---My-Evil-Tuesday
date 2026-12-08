extends CharacterBody2D
class_name Player

const MAX_SPEED : float = 1000
const ACCELERATION : float = 600
const DECELERATION : float = 300
const ROLL : float = 2000
const RECOIL : float = 600
const STAMINA_REGEN_SEC : float = 40

var health : int = 100
var stamina : float = 100:
	set(value):
		stamina = clamp(value, 0, 100)
var rolling : bool = false #Player is immune during this period
var stamina_regen : bool = false
var damage : int = 100

#Timers
@onready var roll_timer: Timer = $RollTimer
@onready var fire_rate: Timer = $FireRate
@onready var post_roll: Timer = $PostRoll

#Misc
@onready var shotgun_blast: Area2D = $ShotgunBlast

func _ready() -> void:
	roll_timer.timeout.connect(roll_ended)
	fire_rate.timeout.connect(shotgun_ended)
	post_roll.timeout.connect(start_stamina_regen)
	
	PlayerGlobal.player = self
	
func _process(delta: float) -> void:
	if stamina_regen && stamina < 100:
		stamina += delta*STAMINA_REGEN_SEC
		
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
		
	if Input.is_action_just_released("Roll") && stamina >= 33:
		stamina_regen = false
		
		stamina -= 33
		
		var direction : Vector2 = get_move_dir()
		
		if !direction:
			direction = Vector2.RIGHT
			
		roll_timer.start()
		rolling = true
		velocity = ROLL*direction
	
func player_shoot() -> void:
	if fire_rate.is_stopped() && Input.is_action_just_pressed("Shoot"):
		fire_rate.start()
		var direction : Vector2 = -(get_global_mouse_position()-global_position).normalized()
		
		velocity += RECOIL*direction
		
		shotgun_blast.monitoring = true
		shotgun_blast.position = shotgun_blast.global_position.distance_to(global_position)*-direction.normalized()
		shotgun_blast.look_at(get_global_mouse_position())
		#set monitoring to false after the shotgun animation ends
	

func get_move_dir() -> Vector2:
	var x_direction : float = Input.get_axis("Walk_Left", "Walk_Right")
	var y_direction : float = Input.get_axis("Walk_Up", "Walk_Down")
	return Vector2(x_direction, y_direction).normalized()

func roll_ended() -> void:
	if get_move_dir() == Vector2.ZERO:
		velocity = Vector2.ZERO
	rolling = false
	post_roll.start()

func shotgun_ended() -> void:
	fire_rate.stop()
	shotgun_blast.monitoring = false

func start_stamina_regen() -> void:
	stamina_regen = true
