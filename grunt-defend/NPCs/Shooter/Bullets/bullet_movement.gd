extends Node2D
class_name Bullet

var bulletSpeed = 100
@onready var despawnTimer = $Despawn
var damage

func _process(delta: float) -> void:
	position += transform.x*bulletSpeed*delta

func _on_despawn_timeout() -> void:
	queue_free()
	
func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		PlayerGlobal.removePlayerHealth(damage)
		queue_free()
