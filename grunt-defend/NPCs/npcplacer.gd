extends Node2D
class_name NPCsummoner

const grandPa = preload("res://NPCs/GranPlayer/gran_player.tscn")
const melee = preload("res://NPCs/Melee/melee_player.tscn")
const ranged = preload("res://NPCs/Shooter/ranged_player.tscn")


'''
Make NavigationRegion2D this object's child in the world <- its so that the npc can see it


Summons npc
Changes per tier
Tier changes
	+Health, +Damage, Different color

'''

func _process(_delta: float) -> void:
	#take a list
	#calls spawn npc on it, and pops it out
	
	#test reasons
	#if Input.is_action_just_released("Test"):
		#spawnNPC(melee,"Duelist")
	pass

func spawnNPC(type:String):
	var resource = load("res://Resources/NPCs/"+type+".tres") #make sure you write it right
	var npc = resource.NPC_type #HIIII THIS ISNT RIGHT MAYBE 
	var npc_instance = npc.instantiate()
	npc_instance.stats=resource #does this work??
	get_tree().root.add_child(npc_instance)
	npc_instance.global_position = global_position
