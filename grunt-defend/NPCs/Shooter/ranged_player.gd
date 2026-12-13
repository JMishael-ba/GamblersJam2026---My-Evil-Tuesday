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
@export_category("Class Type")
@export var stats: NPC_class

@onready var point = $Arms/Marker2D as Marker2D
const bullet = preload("res://NPCs/Shooter/Bullets/Bullet.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Statistics
	destination = PlayerGlobal.player #it's a attacker so it goes to the player first
	minDistance = stats.minDistance
	health = stats.health
	damage = stats.damage
	walkSpeed = stats.walkSpeed
	cooldown = stats.cooldown
	spriteBody.modulate = stats.bodyColorOverlay
	spriteArms.modulate = stats.armColorOverlay
	spriteArms.rotation = -PI/2 #makes it so that the gun is pointed right, may change
	
	handAnim.play("Idle")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	checkHealth()
	if inRange and inCooldown == false and isAlive: shootWeapon()
	
func shootWeapon():
		setCooldown()
		var bullet_instance = bullet.instantiate()
		handAnim.play_section_with_markers("Attack","","It Flies")
		await handAnim.animation_finished
		if NpcGlobal.isAtMaxBullets == false:
			handAnim.play_section_with_markers("Attack","It Flies","")
			get_tree().root.add_child(bullet_instance)
			bullet_instance.global_position = point.global_position
			bullet_instance.damage=damage
			bullet_instance.rotation = spriteArms.rotation
		await handAnim.animation_finished
		handAnim.play("Idle")
#
#func didAnimationReach(sec:float, AnimPlayer:AnimationPlayer):
	#if AnimPlayer.current_animation_position == sec:
		#animationReached.emit
#
#signal animationReached()
	
	
