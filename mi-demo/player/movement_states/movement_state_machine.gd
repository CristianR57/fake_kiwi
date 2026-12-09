extends Node
class_name MovementStateMachine

@onready var full_body: FullBody = $FullBody
@onready var torso_legs: TorsoLegs = $TorsoLegs
@onready var head_torso: HeadTorso = $HeadTorso
@onready var empty: MovementState = $Empty


var states: Dictionary[String, MovementState] = {}
var current_state: MovementState
var wants_to_jump: bool = false # player will flip this to true whenever it catches a jump input

@export var player: Player

func _ready() -> void:
	states = {"full_body": full_body,
			"head_torso": head_torso,
			"torso_legs": torso_legs,
			"empty": empty}
	current_state = states["full_body"]
	for child in get_children():
		if child is MovementState:
			child.player = player

func set_state(curr_state: String, new_state: String) -> void:
	current_state = states[new_state]
	if player.collisions[curr_state]:
		player.collisions[curr_state].disabled = true
	if player.collisions[new_state]:
		player.collisions[new_state].disabled = false
	

func move(delta) -> void:
	current_state.move(delta)

func jump() -> void:
	wants_to_jump = false # consume the input (to avoid infinite jumping)
	current_state.jump()

# State transitions
#func detach_main(player_array: Array[Player]) -> void:
#	current_state.detach_main(self, player_array)
	
func detach_main(player_array: Array[Player], apply_impulse: bool = false) -> void:
	current_state.detach_main(self, player_array, apply_impulse)

func detach_secondary(player_array: Array[Player]) -> void:
	current_state.detach_secondary(self, player_array)

func attempt_reattach(other: Player) -> bool:
	return current_state.attempt_reattach(other)

func attach_to_head() -> bool:
	return current_state.attach_to_head(self)

func attach_to_legs() -> bool:
	return current_state.attach_to_legs(self)
