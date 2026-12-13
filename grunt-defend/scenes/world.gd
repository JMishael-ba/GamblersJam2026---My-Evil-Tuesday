extends Node2D

func _ready() -> void:
	PlayerGlobal.start_game()
	NpcGlobal.start_game()

func _process(_delta: float) -> void:
	print(NpcGlobal.ThirtyFiveTimer.time_left)
