extends Node

@export var levels: Array[PackedScene] = []
var current_level_index := 0

func start_game() -> void:
	current_level_index = 0
	get_tree().change_scene_to_packed(levels[current_level_index])

func next_level() -> void:
	current_level_index += 1
	if current_level_index < levels.size():
		get_tree().change_scene_to_packed(levels[current_level_index])
	else:
		print("¡No hay más niveles!")
