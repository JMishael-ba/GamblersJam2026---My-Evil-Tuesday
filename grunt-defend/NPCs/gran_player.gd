class_name GranPlayer #done so we can use this for inheretance
extends CharacterBody2D

@export_category("'Player' behavior")
@export var destination : Node2D ##This selects it's target/destination, could be used for sabotage but might be out of scope for this one
@export var minDistance : int = 300 ##When to stop following the player
@export var slipMulti: float = 0.0005 ##the lower the slipperier

@export_category("Stats")
@export var NPC_type : String##which type are they
@export var health: int = 3 ##How many hits till it goes away
@export var damage:int = 10 ##Damage to player
@export var walkSpeed: int = 200 ##Base speed, Varies it's walkspeed from 0.8x till 2x multiplier. If it moves too fast then it bounces when it reaches

@onready var navAgent := $NavigationAgent2D as NavigationAgent2D
@onready var timepath := $PathTimer as Timer
@onready var spriteBody := $Body as AnimatedSprite2D
@onready var spriteArms := $Arms as Node2D
@onready var spriteHands := $Arms/Hands as AnimatedSprite2D
@onready var AnimPlayer := $AnimationPlayer as AnimationPlayer
#@onready var entity_sfx = $EntitySFX 

var inRange = false
var disMulti = randf_range(0.8,1)
var speedMulti = randf_range(0.70,2)

func _physics_process(delta: float) -> void:
	
	var walk_time : float = 0.01 #for sfx
	var walk_volume : float = -6 #for sfx
	var next_velocity : Vector2 = Vector2.ZERO
	var dir = to_local(navAgent.get_next_path_position()).normalized()
	if destination != null:
		var despos = Vector2(destination.position.x - self.position.x,destination.position.y - self.position.y)
		var ang = despos.angle() + (PI/2)
		var lineToDestination = sqrt((despos.x**2) + (despos.y**2)) #this calculate the distance from the player/destination in a straight line
		
		next_velocity= dir*walkSpeed*speedMulti
		spriteArms.rotation = ang  #could be reused for arm swing
		
		#fucking github ruined my progress on here bro why
		#Fix this by testing again
		if lineToDestination > minDistance: #if your farther than minimum distance, run towards
			inRange = false
			if velocity <= next_velocity:
				velocity += next_velocity*delta*lineToDestination*slipMulti
			if lineToDestination > 1000:
				velocity = next_velocity
		elif lineToDestination < (minDistance*disMulti): #if your closer than minimum distance, run away
			if velocity >= -next_velocity:
				velocity -= next_velocity*delta*lineToDestination*slipMulti
		else:
			if velocity.length() < 600:
				velocity = Vector2.ZERO
				inRange=true
			
		print(self,lineToDestination)
		print(self, velocity.length())
	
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
		print("no point")
	timepath.start()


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
func checkHealth():
	if health <=0:
		queue_free()

func _on_kill_radius_area_entered(_area: Area2D) -> void:
	#on_touched_player.emit() #signals and such
	#AudioHandler.create_temporary_audio(PlayerGlobal.player, WEEPYNURSE, 0, randf_range(2,3), "SFX")
	queue_free()
