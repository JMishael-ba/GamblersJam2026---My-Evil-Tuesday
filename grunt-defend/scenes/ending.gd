extends Control
@onready var video_stream_player: VideoStreamPlayer = $VideoStreamPlayer

func _ready() -> void:
	var x : float = get_viewport_rect().size.x / size.x
	var y : float = get_viewport_rect().size.y / size.y
	video_stream_player.scale = Vector2(x, y)
