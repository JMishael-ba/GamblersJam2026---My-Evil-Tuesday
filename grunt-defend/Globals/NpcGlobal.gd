extends Node

#var summon = NPCsummoner #how to what
var time_till_next_wave : Timer = Timer.new()
var possibleSpawn

const grandPa = preload("res://NPCs/GranPlayer/gran_player.tscn")
const melee = preload("res://NPCs/Melee/melee_player.tscn")
const ranged = preload("res://NPCs/Shooter/ranged_player.tscn")

var totalEnemies
var isAtMaxBullets = false

var currentwave = {}
var test = {"SlingShotKid":ranged}
var wave1 = {"NoodleKid":melee,"SlingshotKid":ranged}

'''
33seconds per wave
wave = +15 per wave
Use list^2 for wave summonings
'''

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	currentwave = wave1
	time_till_next_wave.wait_time=33 #in seconds
	time_till_next_wave.timeout.connect(next_wave)
	possibleSpawn=get_tree().get_nodes_in_group("NPCspawn")
	
func _process(_delta: float) -> void:
	if get_tree().get_nodes_in_group("Bullet").size() > 500: isAtMaxBullets=true
	else: isAtMaxBullets=false
	print(get_tree().get_nodes_in_group("Bullet").size())
	
	if Input.is_action_pressed("Test"):
		currentwave=test
		next_wave()
	
func next_wave():
	#random from the class types, weighted per tier
	#change the dictionary per tier
	#random selection
	var spawn = possibleSpawn[randi_range(0,possibleSpawn.size()-1)] #random spawn
	var dictSize = currentwave.size() #gets the size of the dictionary
	var ranDictKey = currentwave.keys()[randi() % dictSize] #randomly selects a key in dictionary 
	var enemy = currentwave[ranDictKey] #returns the random 
	spawn.spawnNPC(enemy,ranDictKey)
