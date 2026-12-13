extends Node

const TASK_EXPIRY : int = 40 #seconds
enum Tasks {
	WaterPlants,
	TicTacToe,
	FeedTheCat,
	Homework,
	ClipToes
}

var task_info : Dictionary[Tasks, Dictionary] = {
	Tasks.WaterPlants : {
		"Description" : "The evil plant needs watering. NOW!",
		"Title": "Water The Evil Plant!",
		"Game" : preload("uid://b736ku01y2bp")
	},
	Tasks.TicTacToe : {
		"Description" : "I need to beat YOU in tic-tac-toe! THIS INSTANT!",
		"Title": "Fail Tic-Tac-Toe!",
		"Game" : preload("uid://c4wiise4juvrd")
	},
	Tasks.FeedTheCat : {
		"Description" : "The evil cat is starving! She needs MEAT!",
		"Title": "Avoid And Feed The Cat!",
		"Game" : preload("uid://2vtag1ls7b0w")
	},
	Tasks.Homework : {
		"Description" : "My HOMEWORK is taking too long! FINISH IT!",
		"Title": "Multiple Choice!",
		"Game" : preload("uid://dcgmw2ywx3cik")
	},
	Tasks.ClipToes : {
		"Description" : "My toenails are too long! Clip them!",
		"Title": "Clip the toenails!",
		"Game" : preload("uid://unhqfqhoksrg")
	},
}
