extends Node

const SCENES : Dictionary[String, PackedScene] = {
	"World" : preload("uid://bouf0jhap4ej8"),
	"Lose" : preload("uid://jgb82l3er0wj"),
	"Intro" : preload("uid://b56o3wfvsaaho"),
	"Win" : preload("uid://dvpri5rr4pada")
}

func change_scene(scene_name : String) -> void:
	if !SCENES.has(scene_name): return
	
	get_tree().change_scene_to_packed.call_deferred(SCENES[scene_name])
