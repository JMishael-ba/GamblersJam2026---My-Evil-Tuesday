extends TaskMinigame

const UNCLIPPING = preload("uid://ccl5sncqoirve")
const CLIPPING = preload("uid://bln1dpe1w73h5")
const CLIPPED_IMAGES : Array[CompressedTexture2D] = [
	preload("uid://cytqma1t7gxuj"),
	preload("uid://bul20oge0x6ar"),
	preload("uid://bvaty30mhq6fd"),
	preload("uid://d3tt27jq2tfhg"),
	preload("uid://beni7wgpxcnsp")
]
const NAIL = preload("uid://dibakf6rp4hu")
const CLIP_SFX = preload("res://SFX/xpmonster-scissors-snip-1-422255.mp3")

@onready var nail_clipper: TextureRect = $NailClipper
@onready var foot_base: TextureRect = $FootBase

var mouse_offset : Vector2 = Vector2(-139, -230)
var state_clipped : Array[bool] = [false, false, false, false, false]
var toes : Array[TextureRect]

func _ready() -> void:
	var index : int = 0
	
	for node : Node in foot_base.get_children():
		if node is TextureRect:
			toes.append(node)
			var button : Button = node.find_child("Button")
			button.pressed.connect(clip_toe.bind(index))
			index +=1
			
func _process(_delta: float) -> void:
	var final_position : Vector2 = get_global_mouse_position() + mouse_offset
	
	nail_clipper.global_position = lerp(nail_clipper.global_position, final_position, 0.05)

func clip_toe(index : int) -> void:
	if !state_clipped.has(false): return
	if !state_clipped[index]:
		state_clipped[index] = true
		toes[index].texture = CLIPPED_IMAGES[index]
		
		var nail : Control = NAIL.instantiate()
		
		nail.global_position = get_global_mouse_position()
		add_child(nail)
		AudioHandler.create_temporary_audio(self, CLIP_SFX, 0, 1, "Sound Effect")
		#Infinitely falling nails that I do not want to care about lowk
		check_all_clipped()
	else:
		fail_minigame()

func check_all_clipped() -> void:
	if !state_clipped.has(false):
		exit_game()
func _input(_event: InputEvent) -> void:
	if Input.is_action_pressed("Shoot"):
		nail_clipper.texture = CLIPPING
	else:
		nail_clipper.texture = UNCLIPPING
