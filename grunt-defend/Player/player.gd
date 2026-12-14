extends CharacterBody2D
class_name Player

const MAX_SPEED : float = 600
const ROLL : float = 800
const RECOIL : float = 600
const STAMINA_REGEN_SEC : float = 40
const PERCENT_HEALTH_PER_SEC : float = 0.05
const SHOOT_SFX = preload("res://SFX/universfield-shotgun-blast-352038.mp3")

#Checks
var using_UI : bool = false:
	set(value):
		using_UI = value
		if !using_UI: 
			OutOfUI.emit()

#Stats
var acceleration : float = 400
var deceleration : float = 400
var max_health : int = 100
var health : int = 100:
	set(value):
		if value < health:
			post_damage.stop()
			health_regen.stop()
			post_damage.start()
			
		health = clamp(value, 0, max_health)
		HealthUpdated.emit(health)
		
		if (health == 0):
			dead = true
		
		
var stamina : float = 100:
	set(value):
		stamina = clamp(value, 0, 100)
var rolling : bool = false #Player is immune during this period
var stamina_regen : bool = false
var damage : int = 100
var dead : bool = false

#Player Death Velocity
var death_velocity : float = -500
var death_acceleration : float = 500

signal OutOfUI()
signal HealthUpdated(current_health : int)
#Timers
@onready var roll_timer: Timer = $RollTimer
@onready var fire_rate: Timer = $FireRate
@onready var post_roll: Timer = $PostRoll
@onready var post_damage: Timer = $PostDamage
@onready var health_regen: Timer = $HealthRegen

#Misc
@onready var shotgun_blast: Area2D = $ShotgunBlast
@onready var blast_shape: CollisionShape2D = $ShotgunBlast/BlastShape

#Visual
@onready var player_body: AnimatedSprite2D = $PlayerBody
@onready var hands: AnimatedSprite2D = $Hands

@onready var player_animation: AnimationPlayer = $PlayerAnimation
@onready var shotgun_animation: AnimationPlayer = $ShotgunAnimation

func _ready() -> void:
	roll_timer.timeout.connect(roll_ended)
	fire_rate.timeout.connect(shotgun_ended)
	post_roll.timeout.connect(start_stamina_regen)
	post_damage.timeout.connect(start_heal_regen)
	health_regen.timeout.connect(regen_health)
	
	PlayerGlobal.player = self
	set_animation("Idle", 1)
	shotgun_animation.play("Idle")
	
func _process(delta: float) -> void:
	if dead:
		position.y += delta*death_velocity
		death_velocity += delta*death_acceleration
		return
		
	if stamina_regen && stamina < 100:
		stamina += delta*STAMINA_REGEN_SEC
	
	var mouse_to_player : int = sign(get_global_mouse_position().x - global_position.x)
	var flip = true
	
	if mouse_to_player == 1:
		flip = false
	
	player_body.flip_h = flip
	hands.flip_v = flip
	
	hands.look_at(get_global_mouse_position())
	
	
func _physics_process(delta: float) -> void:
	if dead: return
	var previous_magnitude : float = velocity.length()
	player_walk(delta)
	player_roll()
	player_shoot()
	move_and_slide()
	update_animation(previous_magnitude)

func start_heal_regen() -> void:
	health_regen.start()

func regen_health() -> void:
	health += max_health*PERCENT_HEALTH_PER_SEC
	health_regen.start()
	
func player_walk(delta : float) -> void:
	if rolling: return
	var direction : Vector2 = get_move_dir()
	
	if direction != Vector2.ZERO:
		var previous_magnitude : float = velocity.length()
		velocity += direction*delta*acceleration
		velocity = velocity.normalized()*min(velocity.length(), MAX_SPEED)
		
		if (velocity.length() < previous_magnitude):
			apply_deceleration(delta)
		
	elif (velocity != Vector2.ZERO):
		apply_deceleration(delta)
		if (velocity.length() < 100):
			velocity = Vector2.ZERO

func apply_deceleration(delta) -> void:
	velocity -= velocity.normalized()*delta*deceleration
func player_roll() -> void:
	if rolling: return
		
	if Input.is_action_just_released("Roll") && stamina >= 33:
		stamina_regen = false
		
		stamina -= 33
		
		var direction : Vector2 = get_move_dir()
		
		if !direction:
			direction = Vector2.RIGHT
			
		roll_timer.start()
		player_animation.play("Roll", -1, 3.2)
		rolling = true
		velocity = ROLL*direction
	
func player_shoot() -> void:
	if using_UI: return
	
	if fire_rate.is_stopped() && Input.is_action_pressed("Shoot"):
		fire_rate.start()
		var direction : Vector2 = -(get_global_mouse_position()-global_position).normalized()
		
		velocity += RECOIL*direction
		
		shotgun_blast.monitoring = true
		shotgun_blast.look_at(get_global_mouse_position())
		
		shotgun_animation.play("Fire", -1, 1/fire_rate.wait_time)
		AudioHandler.create_temporary_audio(self, SHOOT_SFX, 0, 1, "Sound Effect")
		await shotgun_animation.animation_finished
		shotgun_animation.play("Idle")
		shotgun_blast.monitoring = false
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

func start_stamina_regen() -> void:
	stamina_regen = true

func update_animation(previous_magnitude : float) -> void:
	if rolling: return
	var current_magnitude : float = velocity.length()
	if current_magnitude > previous_magnitude || current_magnitude+50 > MAX_SPEED:
		var ratio : float = (current_magnitude/MAX_SPEED)+0.3
		set_animation("Walking", ratio)
	elif current_magnitude < previous_magnitude && current_magnitude > 1:
		set_animation("Decelerating", 1)
	else:
		set_animation("Idle", 1)
	
func set_animation(animation : String, speed : float) -> void:
	if rolling: return
	player_animation.speed_scale = speed
	if (!player_animation.current_animation == animation):
		player_animation.play(animation)

func when_gun_shoot_someone(body: Node2D) -> void:
	if body is GranPlayer:
		body.damageNPC(damage)
