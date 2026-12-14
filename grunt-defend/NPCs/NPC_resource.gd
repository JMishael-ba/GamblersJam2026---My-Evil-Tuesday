extends Resource
class_name NPC_class

@export_category("'Player' behavior")
@export var minDistance : int = 300 ##When to stop following the player
@export var slipMulti: float = 0.0005 ##the lower the slipperier

@export_category("Stats")
@export var NPC_type : PackedScene ##Are they ranged or melee?
@export var Tier_level: int = 1##for the user's sake, so they know how difficult this should be. i.e(Tier 1: dmg, Tier 2: dmg * 1.5, Tier 3: dmg *1.5 *1.5 *1.5 *1.5, Tier 4: dmg * 1.5 * 1.5 * 1.5 * 1.5 * 1.5 * 1.5 * 1.5
@export var health: int = 3 ##How many hits till it goes away
@export var damage:int = 10 ##Damage to player
@export var walkSpeed: int = 200 ##Base speed, Varies it's walkspeed from 0.8x till 2x multiplier. If it moves too fast then it bounces when it reaches
@export var cooldown: float = 1##How long till they do their attack
@export var bodyColorOverlay : Color = Color(1.0, 1.0, 1.0, 1.0)##what color should it look like, to differentiate between tiers. DONT FORGET INTENSITY
@export var armColorOverlay : Color = Color(1.0, 1.0, 1.0, 1.0)##what color should it look like, to differentiate between tiers. DONT FORGET INTENSITY
#@export var NPC_scene : PackedScene 
