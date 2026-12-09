extends MovementState
class_name FullBody

# detach head
# func detach_main(state_machine: MovementStateMachine, player_array: Array[Player]) -> void:
func detach_main(state_machine: MovementStateMachine, player_array: Array[Player], apply_impulse: bool = false) -> void:
	var detached_head: Player = player.head_bone.get_node("DetachedHead") as Player
	var current_global_transform: Transform3D = detached_head.global_transform
	detached_head.reparent(get_tree().get_first_node_in_group("player_manager"))
	detached_head.global_transform = current_global_transform
	# enable collisions
	detached_head.collision_layer = 1 # is player
	detached_head.collision_mask = 0b101 # collide with another player and the environment
	# enable processes (needed even if its inactive to calculate gravity)
	detached_head.set_process(true)
	detached_head.set_physics_process(true)
	
	# Impulso al separar la cabeza
	if apply_impulse:
		var up: Vector3 = Vector3.UP
		var right: Vector3 = player.global_basis.x.normalized()
		detached_head.apply_knockback(up * 3.0 + right * 2.5)
	
	# handle states, by default control will be transfered to the head
	state_machine.set_state("full_body", "torso_legs")
	player.is_active = false
	detached_head.is_active = true
	# swap cameras
	# animate camera
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	# update player manager's player array
	player_array.append(detached_head)
	# update player manager's active player
	manager.active_player = detached_head
	
# detach both legs
func detach_secondary(state_machine: MovementStateMachine, player_array: Array[Player]) -> void:
	pass

func attempt_reattach(other: Player) -> bool:
	return false
