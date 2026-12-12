extends Resource
class_name NPC_class

@export_category("'Player' behavior")
@export var minDistance : int = 300 ##When to stop following the player
@export var slipMulti: float = 0.0005 ##the lower the slipperier

@export_category("Stats")
@export var NPC_type : String##which type are they
@export var health: int = 3 ##How many hits till it goes away
@export var damage:int = 10 ##Damage to player
@export var walkSpeed: int = 200 ##Base speed, Varies it's walkspeed from 0.8x till 2x multiplier. If it moves too fast then it bounces when it reaches
@export var cooldown: float = 1
#@export var NPC_sprite : Texture2D = AtlasTexture.new()
#@export var NPC_scene : PackedScene 
