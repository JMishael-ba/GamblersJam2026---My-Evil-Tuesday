extends GranPlayer

'''
Melee 'player'
It goes close to you 

Apply Resources
*Tank
	Increase health, long windup, slow speed, large damage
*Duelist
	Lower health, fast windup, fast speed, small damage
'''

@export_category("Class Type")
@export var stats: NPC_class

# Called when the node enters the scene tree for the first time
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
	
	handAnim.play("Idle")
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	checkHealth()
	if inRange and not inCooldown and isAlive: swingWeapon()

func swingWeapon():
	handAnim.play("Attack")
	damagePlayer()
	setCooldown()
	await handAnim.animation_finished
	handAnim.play("Idle")
	
