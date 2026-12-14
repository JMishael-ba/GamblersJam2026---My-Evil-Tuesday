extends TaskMinigame

const MEAT = preload("uid://cj6eoye3ku1yn")
const MEAT_VELOCITY : float = 200

const CAT_EAT = preload("uid://dotqg66v4v1qo")
const CAT_EAT_HAND = preload("uid://cmx3bpr62un3q")
const CAT_HEAD = preload("uid://cdmudm0vo6lwt")
const HAND_NOT_HOLD_MEAT = preload("uid://bh16drc7cg4qv")
const MEAT_HOLD = preload("uid://bl1r27h7322d2")
const EAT_SFX = preload("res://SFX/freesound_community-eating-chips-81092.mp3")

#Visuals
@onready var cat_body: TextureRect = $CatBody
@onready var cat_neck: TextureRect = $CatNeck
@onready var cat_head: TextureRect = $CatHead
@onready var hand_meat: TextureRect = $HandMeat
@onready var eat_hit_box: Control = $CatHead/EatHitBox
@onready var hand_hit_box: Control = $HandMeat/HandHitBox

#Timers
@onready var time_before_munch: Timer = $TimeBeforeMunch
@onready var pause: Timer = $Pause
@onready var feed_cooldown: Timer = $FeedCooldown

var neck_offset : Vector2
var head_offset : Vector2
var body_offset : Vector2
var hand_hitbox_offset : Vector2

var cat_paused : bool = true
var can_feed : bool = true
var meat_pieces_needed : int = 3

var meat_pieces : Array[Control]
var mouse_offset : Vector2 = Vector2(200,170)

func _ready() -> void:
	neck_offset = Vector2(cat_neck.size.x/2, 0)
	head_offset = cat_head.size/2
	body_offset = Vector2(cat_neck.size.x/2, 66)
	hand_hitbox_offset = hand_hit_box.size/2
	
	pause.start()
	time_before_munch.timeout.connect(cat_bite)
	pause.timeout.connect(cat_unpaused)
	feed_cooldown.timeout.connect(feed_restore)
	
func _process(delta: float) -> void:
	for meat : Control in meat_pieces:
		meat.position.y += MEAT_VELOCITY*delta
		
		if meat.position.y > get_viewport_rect().size.y: # Destroy if out of bounds
			meat_pieces.erase(meat)
			meat.queue_free()
	
	var final_position : Vector2 = get_global_mouse_position() + mouse_offset
	
	hand_meat.global_position = lerp(hand_meat.global_position, final_position, 0.3)
	
	if !cat_paused:
		move_cat()

func _input(_event: InputEvent) -> void:
	if (Input.is_action_just_pressed("Shoot") && can_feed):
		can_feed = false
		hand_meat.texture = HAND_NOT_HOLD_MEAT
		
		var meat_piece : Control = MEAT.instantiate()
		
		add_child(meat_piece)
		meat_pieces.append(meat_piece)
		meat_piece.global_position = hand_meat.global_position
		feed_cooldown.start()
		
func move_cat() -> void:
	var cat_final_position : Vector2 = hand_hitbox_offset + hand_hit_box.global_position - head_offset
	
	cat_head.global_position = lerp(cat_head.global_position, cat_final_position, 0.02)
	
	var head_joint : Vector2 = cat_head.global_position + head_offset - neck_offset
	var body_joint : Vector2 = cat_body.global_position + body_offset - neck_offset
	
	cat_neck.global_position = head_joint
	cat_neck.size.y = head_joint.distance_to(body_joint) + 50
	cat_neck.rotation = head_joint.angle_to_point(body_joint) - PI/2

func cat_bite() -> void:
	cat_paused = true
	pause.start()
	
	var bite_rect : Rect2 = eat_hit_box.get_rect()
	var hand_rect : Rect2 = hand_hit_box.get_rect()
	
	bite_rect.position = eat_hit_box.global_position
	hand_rect.position = hand_hit_box.global_position
	AudioHandler.create_temporary_audio(self, EAT_SFX, 0, 1, "Sound Effect")
	
	if hand_rect.intersects(bite_rect):
		fail_minigame()
		cat_head.texture = CAT_EAT_HAND
		hand_meat.texture = null
		return
	
	cat_head.texture = CAT_HEAD
	
	for meat : Control in meat_pieces:
		var meat_rect : Rect2 = meat.get_rect()
		meat_rect.position = meat.global_position
		
		if meat_rect.intersects(bite_rect):
			meat_pieces.erase(meat)
			meat.queue_free()
			meat_pieces_needed -=1
			
			if meat_pieces_needed == 0:
				exit_game()
				return
	

func cat_unpaused() -> void:
	cat_paused = false
	time_before_munch.start()
	cat_head.texture = CAT_EAT

func feed_restore() -> void:
	can_feed = true
	hand_meat.texture = MEAT_HOLD
