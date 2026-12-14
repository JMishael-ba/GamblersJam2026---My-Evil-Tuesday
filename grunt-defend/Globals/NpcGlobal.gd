extends Node

#var summon = NPCsummoner #how to what
var ThirtyFiveTimer : Timer
var possibleSpawn: Array

var isAtMaxBullets: bool
var currentlySpawning: bool
var wavesPassed: int
var totalEnemies: int
var waveWaitTime: int = 33 #660 seconds divided by 33 = total waves


var test = {"SlingShotKid":100}
var wave ={ #the number beside the string is the 'rarity' of it, higher it is the more common the lower its less common, its not bound by 100%
	0:{"NoodleKid":100}, #15
	1:{"NoodleKid":70, "SlingshotKid":30}, #30  #Super Round 1
	2:{"NoodleKid":70, "CardBoardKid":20,"SlingshotKid":30}, #45
	3:{"NoodleKid":40, "CardBoardKid":60,"SlingshotKid":30}, #60
	4:{"CardBoardKid":60,"AdvancedSlingshotKid":40}, #75
	5:{"AdvancedSlingshotKid":40,"SlingshotKid":60}, #90
	6:{"CardBoardKid":70,"AdvancedSlingshotKid":40,"SlingshotKid":50}, #105
	7:{"NoodleKid":70,"AdvancedSlingshotKid":40}, #120
	8:{"CardBoardKid":60,"AdvancedSlingshotKid":40,"NoodleKid":30, "SlingshotKid":15}, #135 #Super Round 2
	9:{"PlasticPipeKid":20,"CardBoardKid":70,"AdvancedSlingshotKid":40}, #150
	10:{"NoodleKid":20,"PlasticPipeKid":10,"CardBoardKid":40}, #165
	11:{"PlasticPipeKid":40,"SniperShotKid":1,"SlingshotKid":70}, #180
	12:{"PlasticPipeKid":60,"RapidShotKid":80}, #195
	13:{"PlasticPipeKid":70,"RapidShotKid":40,"CardBoardKid":50,"AdvancedSlingshotKid":60,"NoodleKid":20, "SlingshotKid":30}, #210 #Super Round 3
	14:{"MetalPipeKid":10,"RapidShotKid":90}, #225
	15:{"MetalPipeKid":40,"PlasticPipeKid":60,"CardBoardKid":30,"NoodleKid":20}, #240
	16:{"RapidShotKid":70,"SniperShotKid":5,"AdvancedSlingshotKid":50,"SlingshotKid":30}, #255
	17:{"SniperShotKid":20,"MetalPipeKid":70}, #270
	18:{"SniperShotKid":30,"MetalPipeKid":70}, #285
	19:{"SniperShotKid":10,"MetalPipeKid":40,"PlasticPipeKid":50,"RapidShotKid":50,"CardBoardKid":75,"AdvancedSlingshotKid":60,"NoodleKid":20, "SlingshotKid":20}, #300 #Super Round 4
	}
	
var maxWaves = wave.size() #before it reaches this number, it stops
var rng = RandomNumberGenerator.new()

func start_game():
	#queue_freeAllEnemies()
	ThirtyFiveTimer = Timer.new()
	get_tree().current_scene.add_child(ThirtyFiveTimer)
	ThirtyFiveTimer.wait_time=35
	ThirtyFiveTimer.timeout.connect(After35Seconds)
	ThirtyFiveTimer.start()
	possibleSpawn=get_tree().get_nodes_in_group("NPCspawn")
	wavesPassed=0
	totalEnemies=15
	currentlySpawning = false
	isAtMaxBullets = false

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

func queue_freeAllEnemies():
	var previousEnemies=get_tree().get_nodes_in_group("npc") 
	for ene in previousEnemies: ene.queue_free() 

func next_wave():
	#Do a dictionary like tasks thing to select waves through how many seconds have past by
	#figure out how to calculate 33 seconds per gua
	#do a for loop with a range from 0 till totalEnemies -1
	if wavesPassed < maxWaves:
		rng.randomize()
		var currentwave = wave[wavesPassed]
		
		for i in range(0,totalEnemies-1):
			var spawn = possibleSpawn[randi_range(0,possibleSpawn.size()-1)] #random spawn
			var enemy = choose_weighted_random_enemy(currentwave)
			spawn.spawnNPC(enemy)
		#after spawning the enemies, add wave passed by 1
		wavesPassed +=1
		totalEnemies += 15

func choose_weighted_random_enemy(currentwave):
	var weighted_sum = 0
	for n in currentwave:
		weighted_sum+=currentwave[n]
	var selectedWeight = rng.randi_range(0,weighted_sum)
			
	for enemy in currentwave:
		if selectedWeight <= currentwave[enemy]:
			return enemy
		selectedWeight -= currentwave[enemy] #it lowers the weight
