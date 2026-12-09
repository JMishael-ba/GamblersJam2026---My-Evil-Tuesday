class_name GranPlayer #done so we can use this for inheretance
extends CharacterBody2D

const WALKSPEED: int = 200

@export var destination : Node2D
@onready var navAgent := $NavigationAgent2D as NavigationAgent2D
@onready var sprite := $AnimatedSprite2D as AnimatedSprite2D
@onready var timepath := $PathTimer as Timer
#@onready var entity_sfx = $EntitySFX 

func _ready() -> void:
	timepath.start() #starts the timer
	
func _physics_process(_delta: float) -> void:
	
	var walk_time : float = 0.01 #for sfx
	var walk_volume : float = -6 #for sfx
	var next_velocity : Vector2 = Vector2.ZERO
	var dir = to_local(navAgent.get_next_path_position()).normalized()
	var despos = Vector2(destination.position.x - self.position.x,destination.position.y - self.position.y)
	var ang = despos.angle()
	var lineToDestination = sqrt((despos.x**2) + (despos.y**2)) #this calculate the distance from the player/destination in a straight line
	
	#CHANGE THIS PART
	next_velocity= dir*(WALKSPEED+randi_range(50,120))
	sprite.rotation = ang + PI/2
	
	print(lineToDestination)
	
	#copy player stuff so that it slides 
	if lineToDestination < 200: #if they're closer than that, stop 
		velocity = Vector2(0,0)
	else:
		velocity = next_velocity 
	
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

func _on_kill_radius_area_entered(_area: Area2D) -> void:
	#on_touched_player.emit() #signals and such
	#AudioHandler.create_temporary_audio(PlayerGlobal.player, WEEPYNURSE, 0, randf_range(2,3), "SFX")
	queue_free()
