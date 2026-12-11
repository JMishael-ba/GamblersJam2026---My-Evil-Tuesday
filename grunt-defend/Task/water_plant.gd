extends TaskMinigame

#Constants
const WATER_DROP = preload("uid://bhnkrtq82hoxy")
const DROPLETS_REQUIRED : int = 2
const FINAL_STATE : int = 3
const DROPLET_VELOCITY : int = 200

#States
var plant_states : Array[CompressedTexture2D]
var state : int = 0
var current_droplets : int = 0:
	set(value):
		current_droplets = value
		print(value)
		if (value == DROPLETS_REQUIRED):
			current_droplets = 0
			state+=1
			
			if state == FINAL_STATE:
				exit_game()
				
var can_water : bool = true
var droplets : Array[Control]

#Nodes
@onready var droplet_spawn_points: Control = $WateringCan/DropletSpawnPoints
@onready var droplet_range: Control = $DropletRange
@onready var watering_can: TextureRect = $WateringCan
@onready var droplet_interval: Timer = $DropletInterval

var droplet_range_rect : Rect2

func start_game() -> void:
	super()
	droplet_interval.timeout.connect(interval_ended)
	
func _process(delta: float) -> void:
	if (Input.is_action_pressed("Shoot") && can_water): #Spawn if shoot not cooldown and m1
		can_water = false
		droplet_interval.start()
		spawn_droplet()
		
	watering_can.global_position = lerp(watering_can.global_position, get_global_mouse_position(), 0.05)
	droplet_range_rect = droplet_range.get_rect()
	for droplet : Control in droplets:
		droplet.position.y += DROPLET_VELOCITY*delta
		if (droplet.get_rect().intersects(droplet_range_rect)): #Destroy if touch rect
			droplets.erase(droplet)
			droplet.queue_free()
			current_droplets += 1
		if droplet.position.y > get_viewport_rect().size.y: # Destroy if out of bounds
			droplets.erase(droplet)
			droplet.queue_free()
	
func spawn_droplet() -> void:
	var droplet : Control = WATER_DROP.instantiate()
	add_child(droplet)
	droplet.global_position = Vector2(
		randf_range(droplet_spawn_points.global_position.x, droplet_spawn_points.global_position.x + droplet_spawn_points.size.x),
		randf_range(droplet_spawn_points.global_position.y, droplet_spawn_points.global_position.y + droplet_spawn_points.size.y)
		)
	droplets.append(droplet)
func interval_ended() -> void:
	can_water = true
