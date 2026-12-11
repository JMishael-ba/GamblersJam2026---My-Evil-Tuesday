extends Node2D
class_name Bullet

@export var bulletSpeed = 1000
@onready var despawnTimer = $Despawn as Timer

func _process(delta: float) -> void:
	position += transform.x*bulletSpeed*delta
	
func _on_despawn_timeout() -> void:
	queue_free()
