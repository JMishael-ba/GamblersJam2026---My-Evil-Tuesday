extends TaskMinigame

var questions : Array[Dictionary] = [
	{
		"Question": "1 + 1 = ?",
		1 : "11",
		2 : "2",
		3 : "3",
		4 : "1",
		"Correct Answer" : 2
	},
	{
		"Question": "What is the general antiderivative of 5?",
		1 : "y = 5x + C",
		2 : "y = 5x",
		3 : "y = 5",
		4 : "y = (5/2)x^2 + C",
		"Correct Answer" : 1
	},
	{
		"Question": "What is the capital of France?",
		1 : "Oh oui oui.",
		2 : "It is Paris.",
		3 : "Hi",
		4 : "Boblox",
		"Correct Answer" : 2
	},
	{
		"Question": "Who is the best!",
		1 : "You!",
		2 : "No one because everybody stinks",
		3 : "My Mom.",
		4 : "Mr. Evil",
		"Correct Answer" : 4
	},
	{
		"Question": "How many Shrek movies are currently out?",
		1 : "3",
		2 : "4",
		3 : "5",
		4 : "Literally no one cares about this.",
		"Correct Answer" : 2
	},
	{
		"Question": "Which Chinese rebellion was led by the supposed brother of Jesus Christ?",
		1 : "Yellow Turban",
		2 : "Boxer Rebellion",
		3 : "Taiping Rebellion",
		4 : "What.",
		"Correct Answer" : 3
	},
	{
		"Question": "Who is the Lorax?",
		1 : "The Lorax is the defender of the forest.",
		2 : "The enemy.",
		3 : "Dr. Suess himself.",
		4 : "My neighbor.",
		"Correct Answer" : 1
	},
	{
		"Question": "Which is an element?",
		1 : "Veritasium",
		2 : "Borate",
		3 : "Lichtensteinium",
		4 : "Lithium",
		"Correct Answer" : 4
	},
	{
		"Question": "What engine was used in the production of this game?",
		1 : "Unity",
		2 : "Godot",
		3 : "Unreal",
		4 : "Purely Assembly",
		"Correct Answer" : 2
	},
	{
		"Question": "Are you sorry for eating the food in my fridge?",
		1 : "I didn't eat it",
		2 : "No",
		3 : "You ate it already",
		4 : "Yes I am very sorry",
		"Correct Answer" : 2
	},
	{
		"Question": "Why are we setting this bomb off?",
		1 : "it would highkey kinda be cool",
		2 : "idk",
		3 : "Just following orders",
		4 : "To exact revenge on those who wronged us...",
		"Correct Answer" : 1
	},
	{
		"Question": "Why do people say I stink and suck?",
		1 : "cuz you kinda do",
		2 : "idk",
		3 : "cuz you have pure unfettered aura.",
		4 : "cuz i havent clipped your toenails yet",
		"Correct Answer" : 3
	},
	{
		"Question": "What makes a build chinese?",
		1 : "Magic Carpet",
		2 : "They come from the eastern continent of CHina",
		3 : "They are chinese???",
		4 : "Idk bruh",
		"Correct Answer" : 1
	},
]

var question_labels : Array[Label]
@onready var paper: TextureRect = $Paper
@onready var question: Label = $Question
@onready var grunt_pencil: TextureRect = $GruntPencil
@onready var suffering_and_waiting: Timer = $SufferingAndWaiting

var question_info : Dictionary
var answered : bool = false
var mouse_offset : Vector2 = Vector2(-10,-200)

const SCRIBBLE_SFX = preload("res://SFX/freesound_community-scribble_short-104286.mp3")

func _ready() -> void:
	question_info  = questions.pick_random()
	
	question.text = question_info["Question"]
	
	var index : int = 0
	
	for label : Label in paper.get_children():
		index+=1
		question_labels.append(label)
		label.text = label.name + ")" + question_info[index]
		
		var button : Button = label.find_child("Button")
		var circle_in : TextureRect = label.find_child("CircleIn")
		
		button.pressed.connect(option_selected.bind(circle_in, index))

func _process(_delta: float) -> void:
	var final_position : Vector2 = get_global_mouse_position() + mouse_offset
	
	grunt_pencil.global_position = lerp(grunt_pencil.global_position, final_position, 0.05)
	
func option_selected(circle_in : TextureRect, index : int) -> void:
	if answered: return
	
	circle_in.visible = true
	answered = true
	
	suffering_and_waiting.start()
	await suffering_and_waiting.timeout
	AudioHandler.create_temporary_audio(self, SCRIBBLE_SFX, 0, 1, "Sound Effect")
	
	if question_info["Correct Answer"] == index:
		exit_game()
	else:
		fail_minigame()
		
