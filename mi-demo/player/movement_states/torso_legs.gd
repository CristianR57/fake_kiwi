extends MovementState
class_name TorsoLegs
#0.9
# detach torso
#func detach_main(state_machine: MovementStateMachine, player_array: Array[Player]) -> void:
func detach_main(state_machine: MovementStateMachine, player_array: Array[Player], apply_impulse: bool = false) -> void:
	var player_legs: Player = get_tree().get_first_node_in_group("player_legs")
	var player_torso: Player = get_tree().get_first_node_in_group("player_torso")
	var current_global_transform: Transform3D = player.global_transform
	# calculate global transforms
	player_legs.global_transform = current_global_transform
	player_torso.global_transform = current_global_transform
	player_torso.global_position += Vector3(0, 0.9, 0) # puts it at torso height
	# toggle collisions
	player_legs.collision_layer = 1 # is player
	player_legs.collision_mask = 0b101 # collide with another player and the environment
	player_torso.collision_layer = 1 # is player
	player_torso.collision_mask = 0b101 # collide with another player and the environment
	player.collision_layer = 0
	player.collision_mask = 0
	# toggle processes
	player_legs.set_process(true)
	player_legs.set_physics_process(true)
	player_torso.set_process(true)
	player_torso.set_physics_process(true)
	
	# Impulsos al separar torso y piernas
	if apply_impulse:
		var right: Vector3 = player.global_basis.x.normalized()

		player_torso.apply_knockback(Vector3.UP * 3.5 + right * 2.0)
		player_legs.apply_knockback(Vector3.UP * 2.0 - right * 1.5)
	
	player.set_process(false)
	player.set_physics_process(false)
	# handle states, by default control will be transfered to the head
	state_machine.set_state("torso_legs", "empty")
	player.is_active = false
	player_torso.is_active = true
	# update player manager's player array
	player_array.erase(player)
	player_array.append(player_legs)
	player_array.append(player_torso)
	# update player manager's active player
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	manager.active_player = player_torso
	# toggle visibility
	player_legs.visible = true
	player_torso.visible = true
	player.visible = false

# no secondary
func detach_secondary(state_machine: MovementStateMachine, player_array: Array[Player]) -> void:
	pass

func attempt_reattach(other: Player) -> bool:
	return other.attach_to_torso_legs()

func attach_to_head(state_machine: MovementStateMachine) -> bool:
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	var head: Player = get_tree().get_first_node_in_group("player_head")
	# toggle collisions
	head.collision_layer = 0
	head.collision_mask = 0
	state_machine.set_state("torso_legs", "full_body")
	# toggle processes
	head.set_process(false)
	head.set_physics_process(false)
	# update player manager
	manager.players.erase(head)
	# fallback in case player switches to head mid reattachment
	player.is_active = true
	head.is_active = false
	manager.active_player = player 
	# animate reattachment
	var tween = create_tween()
	tween.tween_property(head, "global_position", player.global_position+Vector3(0,2,0), 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		head.reparent(player.head_bone)
		head.global_transform = player.head_bone.global_transform
		head.model_pivot.rotation = Vector3.ZERO)
	
	return true
