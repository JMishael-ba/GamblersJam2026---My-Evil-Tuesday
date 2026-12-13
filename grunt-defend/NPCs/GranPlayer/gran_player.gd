class_name GranPlayer #done so we can use this for inheretance
extends CharacterBody2D

@export_category("'Player' behavior")
@export var destination : Node2D ##This selects it's target/destination, could be used for sabotage but might be out of scope for this one
@export var minDistance : int = 300 ##When to stop following the player
@export var slipMulti: float = 1 ##the lower the slipperier

@export_category("Stats")
@export var NPC_type : String##which type are they
@export var health: int = 3 ##How many hits till it goes away
@export var damage:int = 10 ##Damage to player
@export var walkSpeed: int = 200 ##Base speed, Varies it's walkspeed from 0.8x till 2x multiplier. If it moves too fast then it bounces when it reaches
@export var cooldown: float =  1##How long till their next attack

@onready var collisionShape := $CollisionShape2D as CollisionShape2D
@onready var navAgent := $NavigationAgent2D as NavigationAgent2D
@onready var timepath := $PathTimer as Timer
@onready var downTime := $Downtime as Timer
@onready var timeTillGone := $TimeTillGone as Timer


@onready var spriteBody := $Body as AnimatedSprite2D
@onready var spriteArms := $Arms as Node2D
@onready var spriteHands := $Arms/Hands as AnimatedSprite2D
@onready var handAnim := $HandAnimate as AnimationPlayer
@onready var bodyAnim := $BodyAnimate as AnimationPlayer

#@onready var entity_sfx = $EntitySFX 

var inRange = false
var isAlive = true
var inCooldown = false #turn to true every attack
var disMulti = randf_range(0.7,0.9)
var speedMulti = randf_range(0.70,2)

func _ready() -> void:
	set_animation("Idle",1)

func _physics_process(delta: float) -> void:
	
	var walk_time : float = 0.01 #for sfx
	var walk_volume : float = -6 #for sfx
	var previous_magnitude : float = velocity.length()
	var dir = to_local(navAgent.get_next_path_position()).normalized()
	if destination != null:
		var despos = Vector2(destination.position.x - self.position.x,destination.position.y - self.position.y)
		var ang = despos.angle()
		var lineToDestination = sqrt((despos.x**2) + (despos.y**2)) #this calculate the distance from the player/destination in a straight line
		
		spriteArms.rotation = ang  #could be reused for arm swing
		var destination_to_player : int = sign(destination.position.x - global_position.x)
		var flip = true
		if destination_to_player == 1: flip = false
		spriteBody.flip_h = flip
		spriteHands.flip_v = flip
		
		slipMulti=2
		#Fix this by testing again
		if lineToDestination > minDistance: #if your farther than minimum distance, run towards
			inRange = false
			velocity += dir*speedMulti*delta*lineToDestination*slipMulti
			velocity = velocity.normalized()*min(velocity.length(), walkSpeed)
			if (velocity.length() < previous_magnitude):
				velocity -= velocity.normalized()*delta*slipMulti*lineToDestination
		elif lineToDestination < (minDistance*disMulti): #if your closer than minimum distance, run away
			inRange=true
			velocity -= velocity.normalized()*delta*slipMulti*lineToDestination*2
			if velocity.length() < 200:
				velocity = Vector2.ZERO
		update_animation(previous_magnitude)
	'''
	if next_velocity != Vector2.ZERO:
		entity_sfx.play_footstep(walk_time, walk_volume) used previously for footsteps
		update_animation(true)
	else:
		update_animation(false)
	'''
	move_and_slide()

#for pathfinding
func makePath() -> void:
	var xPos = destination.global_position.x
	var yPos = destination.global_position.y
	#this only works if you defined what is "walkable" using navigation layers
	navAgent.target_position = Vector2(xPos,yPos) #WHATTT

func _on_path_timer_timeout() -> void:
	if(destination!=null): 
		makePath()
	else:  
		#print("no point")
		pass
	timepath.start()

func set_animation(animation : String, speed : float) -> void: 
	#stolen from Jm, changes current animation to that animation
	bodyAnim.speed_scale = speed
	if (!bodyAnim.current_animation == animation):
		bodyAnim.play(animation)

func update_animation(previous_magnitude : float) -> void:
	var current_magnitude : float = velocity.length()
	if current_magnitude > previous_magnitude || current_magnitude+50 > walkSpeed:
		var ratio : float = (current_magnitude/walkSpeed)+0.3
		set_animation("Walking", ratio)
	else:
		set_animation("Idle", 1)

'''
func update_animation(moving : bool) -> void:
	var next_animation : String = ""
	if !moving:
		next_animation = "Idle"
	else:
		next_animation = "Walking"
	
	
	if animation_player.current_animation == next_animation: return
	
	var animation_speed : float = 1.15
		
	animation_player.play(next_animation, 0, animation_speed)
'''
func damageNPC(damage:int):
	health -= damage

func damagePlayer():
	PlayerGlobal.removePlayerHealth(damage)

func checkHealth():
	if health <=0 and isAlive == true: 
		showDeath()

func showDeath():
	isAlive=false
	var x=600
	handAnim.play("Death", -1, timeTillGone.wait_time)
	bodyAnim.play("Death", -1, timeTillGone.wait_time)
	destination=null
	collisionShape.disabled=true
	timeTillGone.start()
	velocity.y = -600 #go up
	await get_tree().create_timer(0.5).timeout
	spriteBody.flip_v = true
	spriteHands.flip_h = true
	velocity.y=600 #go down
	await get_tree().create_timer(0.05).timeout
	velocity.y=4800 #go down faster
	
func setCooldown():
	inCooldown=true
	downTime.start(cooldown)

func _on_cooldown_timeout() -> void:
	inCooldown=false

func _on_time_till_gone_timeout() -> void:
	print("actually gone")
	queue_free()
