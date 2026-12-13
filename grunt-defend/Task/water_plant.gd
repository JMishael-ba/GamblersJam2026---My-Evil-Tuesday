extends TaskMinigame

#Constants
const WATER_DROP = preload("uid://bhnkrtq82hoxy")
const DROPLETS_REQUIRED : int = 20
const FINAL_STATE : int = 3
const DROPLET_VELOCITY : int = 300
const WATER_SFX = preload("res://SFX/freesound_community-tap-water-45520.mp3")
const GROW_SFX = preload("res://SFX/floraphonic-cartoon-slide-whistle-up-2-176650.mp3")

#States
var plant_states : Array[CompressedTexture2D] = [
	preload("uid://c3v2o4i0ygx55"),
	preload("uid://danumq5ojxaun")
]
var state : int = 0
var current_droplets : int = 0:
	set(value):
		current_droplets = value
		
		if (value == DROPLETS_REQUIRED):
			current_droplets = 0
			state+=1
			AudioHandler.create_temporary_audio(self, GROW_SFX, 0, 1, "Sound Effect")
			if state == FINAL_STATE:
				exit_game()
			else:
				plant.texture = plant_states[state-1]
var can_water : bool = true
var droplets : Array[Control]

#Nodes
@onready var droplet_spawn_points: Control = $WateringCan/DropletSpawnPoints
@onready var droplet_range: Control = $DropletRange
@onready var watering_can: TextureRect = $WateringCan
@onready var droplet_interval: Timer = $DropletInterval
@onready var plant: TextureRect = $Plant

var droplet_range_rect : Rect2

func start_game() -> void:
	super()
	droplet_interval.timeout.connect(interval_ended)
	
func _process(delta: float) -> void:
	if (Input.is_action_pressed("Shoot") && can_water): #Spawn if shoot not cooldown and m1
		can_water = false
		droplet_interval.start()
		spawn_droplet()
		
	var final_position : Vector2 = get_global_mouse_position() - Vector2(watering_can.size.x, 0)
	
	watering_can.global_position = lerp(watering_can.global_position, final_position, 0.05)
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
	AudioHandler.create_temporary_audio(self, WATER_SFX, 0, 1, "Sound Effect")
func interval_ended() -> void:
	can_water = true
