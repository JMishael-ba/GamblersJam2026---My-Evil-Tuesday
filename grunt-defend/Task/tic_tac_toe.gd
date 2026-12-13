extends TaskMinigame

const TIC_TAC_TOE_CIRCLE = preload("uid://d11oqqotdwyhw")
const TIC_TAC_TOE_X = preload("uid://dssmkotepkf5h")
const SCRIBBLE_SFX = preload("res://SFX/freesound_community-scribble_short-104286.mp3")

@onready var paper: TextureRect = $Paper
@onready var grunt_pencil: TextureRect = $GruntPencil
@onready var turn_timer: Timer = $TurnTimer

var mouse_offset : Vector2 = Vector2(-10,-200)
var grid : Array[Array] = [
	[-1, -1, -1],
	[-1, -1, -1],
	[-1, -1, -1]
]
var buttons : Array[TicTacToeButton]
var awaiting_turn : bool = false

#1 for player, 0 for ai
func _ready() -> void:
	var index : int = 0
	for button : Node in paper.get_children():
		if button is TicTacToeButton:
			buttons.append(button)
			button.pressed.connect(button_pressed.bind(index))
			index +=1
			
func _process(_delta: float) -> void:
	var final_position : Vector2 = get_global_mouse_position() + mouse_offset
	
	grunt_pencil.global_position = lerp(grunt_pencil.global_position, final_position, 0.05)
	
func button_pressed(index : int) -> void:
	if awaiting_turn: return
	
	var x : int = buttons[index].x_position
	var y : int = buttons[index].y_position
	
	if grid[x][y] == -1:
		grid[x][y] = 1
		buttons[index].texture_normal = TIC_TAC_TOE_CIRCLE
		AudioHandler.create_temporary_audio(self, SCRIBBLE_SFX, 0, 1, "Sound Effect")
		awaiting_turn = true
		turn_timer.start()
		await turn_timer.timeout
		
		if !check_state():
			boss_turn()

func boss_turn() -> void:
	var found : bool = false
	
	while !found:
		var button : TicTacToeButton = buttons.pick_random()
		var x : int = button.x_position
		var y : int = button.y_position
		
		if grid[x][y] == -1:
			grid[x][y] = 0
			AudioHandler.create_temporary_audio(self, SCRIBBLE_SFX, 0, 1, "Sound Effect")
			button.texture_normal = TIC_TAC_TOE_X
			turn_timer.start()
			found = true
			await turn_timer.timeout
			if !check_state():
				awaiting_turn = false
		
func check_state() -> bool:
	#Check Columns
	for x : int in range(3):
		var previous_value : int = grid[x][0]
		var perfect : bool = true
		if previous_value == -1:
			continue
		for y : int in range(1, 3):
			if grid[x][y] != previous_value:
				perfect = false
				break
		if perfect:
			determine_winner(previous_value)
			return true
	#Check rows
	for y : int in range(3):
		var previous_value : int = grid[0][y]
		var perfect : bool = true
		if previous_value == -1:
			continue
		for x : int in range(1, 3):
			if grid[x][y] != previous_value:
				perfect = false
				break
		if perfect:
			determine_winner(previous_value)
			return true
	
	#Check Diagonals
	if (grid[0][0] == grid[1][1] && grid[0][0] == grid[2][2] && grid[1][1] != -1):
		determine_winner(grid[1][1])
		return true
	if (grid[0][2] == grid[1][1] && grid[0][2] == grid[2][0] && grid[1][1] != -1):
		determine_winner(grid[1][1])
		return true
	#Check Stalemate
	var stalemate : bool = true
	for y : int in range(3):
		if !stalemate: break;
		for x : int in range(3):
			if grid[x][y] == -1:
				stalemate = false
				break
	if stalemate: 
		exit_game()
		return true
	return false

func determine_winner(winner_value : int) -> void:
	if winner_value == 0:
		exit_game()
	else:
		fail_minigame()
