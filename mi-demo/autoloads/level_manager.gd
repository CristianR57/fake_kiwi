extends Node

@export var levels: Array[PackedScene] = []
var current_level_index := 0

@export var main_menu: PackedScene
@export var credits: PackedScene

func start_game() -> void:
	current_level_index = 0
	get_tree().change_scene_to_packed(levels[current_level_index])

func next_level() -> void:
	current_level_index += 1
	if current_level_index < levels.size():
		get_tree().change_scene_to_packed(levels[current_level_index])
	else:
		print("¡No hay más niveles!")
		
func go_to_main_menu() -> void:
	if not main_menu:
		return
	get_tree().change_scene_to_packed(main_menu)
	
func go_to_credits() -> void:
	if not credits:
		return
	get_tree().change_scene_to_packed(credits)
