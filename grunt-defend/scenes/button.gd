extends TextureButton

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	mouse_entered.connect(hover)
	mouse_exited.connect(unhover)
	pressed.connect(clicked)

func hover() -> void:
	animation_player.play("Hover")
	
func clicked() -> void:
	animation_player.play("Click")
	
func unhover() -> void:
	animation_player.play("Unhover")
