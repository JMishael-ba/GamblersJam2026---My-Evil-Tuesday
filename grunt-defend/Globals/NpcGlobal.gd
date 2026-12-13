extends Node

#var summon = NPCsummoner #how to what
var ThirtyFiveTimer : Timer
var possibleSpawn: Array

const grandPa = preload("res://NPCs/GranPlayer/gran_player.tscn")
const melee = preload("res://NPCs/Melee/melee_player.tscn")
const ranged = preload("res://NPCs/Shooter/ranged_player.tscn")

var isAtMaxBullets: bool
var currentlySpawning: bool
var wavesPassed: int
var totalEnemies: int
var waveWaitTime: int = 33 #660 seconds divided by 33 = total waves

var test = {"SlingShotKid":ranged}
var wave ={ 
	0:{"NoodleKid":melee}, #15
	1:{"NoodleKid":melee, "SlingshotKid":ranged}, #30  #Super Round 1
	2:{"NoodleKid":melee, "CardBoardKid":melee,"SlingshotKid":ranged}, #45
	3:{"CardBoardKid":melee, "SlingshotKid":ranged}, #60
	4:{"CardBoardKid":melee,"AdvancedSlingshotKid":ranged}, #75
	5:{"AdvancedSlingshotKid":ranged,"SlingshotKid":ranged}, #90
	6:{"CardBoardKid":melee,"AdvancedSlingshotKid":ranged,"SlingshotKid":ranged}, #105
	7:{"NoodleKid":melee,"AdvancedSlingshotKid":ranged}, #120
	8:{"CardBoardKid":melee,"AdvancedSlingshotKid":ranged,"NoodleKid":melee, "SlingshotKid":ranged}, #135 #Super Round 2
	9:{"PlasticPipeKid":melee,"CardBoardKid":melee,"AdvancedSlingshotKid":ranged}, #150
	10:{"NoodleKid":melee,"PlasticPipeKid":melee,"CardBoardKid":melee}, #165
	11:{"PlasticPipeKid":melee,"SniperShotKid":ranged,"SlingshotKid":ranged}, #180
	12:{"PlasticPipeKid":melee,"RapidShotKid":ranged}, #195
	13:{"PlasticPipeKid":melee,"RapidShotKid":ranged,"CardBoardKid":melee,"AdvancedSlingshotKid":ranged,"NoodleKid":melee, "SlingshotKid":ranged}, #210 #Super Round 3
	14:{"MetalPipeKid":melee,"RapidShotKid":ranged}, #225
	15:{"MetalPipeKid":melee,"PlasticPipeKid":melee,"CardBoardKid":melee,"NoodleKid":melee}, #240
	16:{"RapidShotKid":ranged,"SniperShotKid":ranged,"AdvancedSlingshotKid":ranged,"SlingshotKid":ranged}, #255
	17:{"SniperShotKid":ranged,"MetalPipeKid":melee}, #270
	18:{"SniperShotKid":ranged,"MetalPipeKid":melee}, #285
	19:{"SniperShotKid":ranged,"MetalPipeKid":melee,"PlasticPipeKid":melee,"RapidShotKid":ranged,"CardBoardKid":melee,"AdvancedSlingshotKid":ranged,"NoodleKid":melee, "SlingshotKid":ranged}, #300 #Super Round 4
	}
var maxWaves = wave.size() #before it reaches this number, it stops

func _process(_delta: float) -> void:
	if get_tree().get_nodes_in_group("Bullet").size() > 500: isAtMaxBullets=true
	else: isAtMaxBullets=false
	
func start_game():
	var previousEnemies=get_tree().get_nodes_in_group("npc") ###################
	for ene in previousEnemies: ene.queue_free() #################
	ThirtyFiveTimer = Timer.new()
	get_tree().current_scene.add_child(ThirtyFiveTimer)
	ThirtyFiveTimer.wait_time=5
	ThirtyFiveTimer.timeout.connect(After35Seconds)
	ThirtyFiveTimer.start()
	possibleSpawn=get_tree().get_nodes_in_group("NPCspawn")
	wavesPassed=0
	totalEnemies=15
	currentlySpawning = false
	isAtMaxBullets = false

func After35Seconds():
	next_wave()
	ThirtyFiveTimer.start()

func next_wave():
	#Do a dictionary like tasks thing to select waves through how many seconds have past by
	#figure out how to calculate 33 seconds per gua
	#do a for loop with a range from 0 till totalEnemies -1
	if wavesPassed < maxWaves:
		print(wavesPassed)
		var currentwave = wave[wavesPassed]
		
		for i in range(0,totalEnemies-1):
			var spawn = possibleSpawn[randi_range(0,possibleSpawn.size()-1)] #random spawn
			var dictSize = currentwave.size() #gets the size of the dictionary
			var ranDictKey = currentwave.keys()[randi() % dictSize] #randomly selects a key in dictionary 
			var enemy = currentwave[ranDictKey] #returns the random 
			spawn.spawnNPC(enemy,ranDictKey)
		#after spawning the enemies, add wave passed by 1
		wavesPassed +=1
		totalEnemies += 15
