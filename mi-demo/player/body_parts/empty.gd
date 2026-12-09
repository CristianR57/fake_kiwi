extends MovementState

func move(delta) -> void:
	pass

func jump() -> void:
	pass

#func detach_main(state_machine: MovementStateMachine, player_array: Array[Player]) -> void:
func detach_main(state_machine: MovementStateMachine, player_array: Array[Player], apply_impulse: bool = false) -> void:
	pass

func detach_secondary(state_machine: MovementStateMachine, player_array: Array[Player]) -> void:
	pass
