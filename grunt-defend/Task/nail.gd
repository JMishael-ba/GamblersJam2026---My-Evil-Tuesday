extends Control

var velocity : Vector2
var angular_velocity : float

const ACCELERATION : Vector2 = Vector2(0, 200)

func _ready() -> void:
	velocity = Vector2(randf_range(-20, 20), randf_range(-200, -100))
	angular_velocity = randf_range(-10, 10)
func _process(delta: float) -> void:
	velocity += ACCELERATION*delta
	position += velocity*delta
	rotation += angular_velocity*delta
