extends GranPlayer

'''
Ranged 'Player'
It stays away from you

Apply resources
#idk what type of ranged weapon
*Healer
	Shoots teammates in radius and bullets heal, Player can intercept them to get heals

*Shooter (idk which type)
	Shoots basic bullets/things that hurt when hit, kinda slow-medium speed, medium health
'''
@onready var cooldown = $Cooldown as Timer
@onready var point = $Arms/Marker2D as Marker2D
const bullet = preload("res://NPCs/Shooter/Bullets/Bullet.tscn")

var inCooldown = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Statistics
	destination = PlayerGlobal.player #it's a attacker so it goes to the player first
	minDistance = 550
	walkSpeed=200
	spriteHands.rotation = -PI/2 #makes it so that the gun is pointed right, may change

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	checkHealth()
	if inRange:
		if inCooldown == false:
			shootWeapon()
		else:
			cooldown.start()
		

func shootWeapon():
		var bullet_instance = bullet.instantiate()
		AnimPlayer.play("Basic/Shoot")
		get_tree().root.add_child(bullet_instance)
		bullet_instance.global_position = point.global_position
		bullet_instance.rotation = spriteArms.rotation - PI/2
		inCooldown=true


func _on_cooldown_timeout() -> void:
	inCooldown=false
