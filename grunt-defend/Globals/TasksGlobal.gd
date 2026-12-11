extends Node

const TASK_EXPIRY : int = 10 #seconds
enum Tasks {
	WaterPlants,
	TicTacToe,
	FeedTheCat,
}

var task_info : Dictionary[Tasks, Dictionary] = {
	Tasks.WaterPlants : {
		"Description" : "The evil plant needs watering. NOW!",
		"Title": "Water The Evil Plant!",
		"Game" : preload("uid://b736ku01y2bp")
	},
	Tasks.TicTacToe : {
		"Description" : "I need to beat you in tic-tac-toe THIS INSTANT!",
		"Title": "Fail Tic-Tac-Toe!",
		"Game" : preload("uid://b736ku01y2bp")
	},
	Tasks.FeedTheCat : {
		"Description" : "The evil cat is starving! She needs MEAT!",
		"Title": "Avoid And Feed The Cat!",
		"Game" : preload("uid://b736ku01y2bp")
	},
}
