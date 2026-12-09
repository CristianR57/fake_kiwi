extends MovementState
class_name HeadTorso

func _init() -> void:
	move_speed = 2 # default value is 5. The goal is to simulate crawling
	move_acc = 5 # default is 10

# overrides default jump to do nothing (no legs cant jump)
func jump() -> void:
	pass

# detach head
#func detach_main(state_machine: MovementStateMachine, player_array: Array[Player]) -> void:
func detach_main(state_machine: MovementStateMachine, player_array: Array[Player], apply_impulse: bool = false) -> void:
	var detached_head: Player = get_tree().get_first_node_in_group("player_head")
	var torso: Player = get_tree().get_first_node_in_group("player_torso")
	# update transforms
	var head_global_transform: Transform3D = detached_head.global_transform
	var torso_global_transform: Transform3D = player.global_transform
	detached_head.reparent(get_tree().get_first_node_in_group("player_manager"))
	detached_head.global_transform = head_global_transform
	torso.global_transform = torso_global_transform
	# toggle collisions
	detached_head.collision_layer = 1 # is player
	detached_head.collision_mask = 0b101 # collide with another player and the environment
	torso.collision_layer = 1
	torso.collision_mask = 0b101
	player.collision_layer = 0
	player.collision_mask = 0
	# toggle processes
	detached_head.set_process(true)
	detached_head.set_physics_process(true)
	torso.set_process(true)
	torso.set_physics_process(true)
	player.set_process(false)
	player.set_physics_process(false)
	# handle states, by default control will be transfered to the head
	state_machine.set_state("head_torso", "empty")
	player.is_active = false
	torso.is_active = false
	detached_head.is_active = true
	# update player manager's player array
	player_array.erase(player)
	player_array.append(detached_head)
	player_array.append(torso)
	# toggle visibility
	player.visible = false
	detached_head.visible = true
	torso.visible = true
	# update player manager's active player
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	manager.active_player = detached_head

func attempt_reattach(other: Player) -> bool:
	return other.attach_to_head_torso()

func attach_to_legs(state_machine: MovementStateMachine) -> bool:
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	var legs: Player = get_tree().get_first_node_in_group("player_legs")
	# toggle collisions
	legs.collision_layer = 0
	legs.collision_mask = 0
	state_machine.set_state("head_torso", "full_body")
	# toggle processes
	legs.set_process(false)
	legs.set_physics_process(false)
	# update player manager
	manager.players.erase(legs)
	# fallback in case player switches to head mid reattachment
	player.is_active = true
	legs.is_active = false
	manager.active_player = player 
	# animate reattachment
	var tween = create_tween()
	tween.tween_property(player, "global_position", legs.global_position+Vector3(0,1.5,1), 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	# toggle hurtboxes
	player.l_leg_hurtbox.collision_layer = 16
	player.l_leg_hurtbox.collision_mask = 0b1010
	player.r_leg_hurtbox.collision_layer = 16
	player.r_leg_hurtbox.collision_mask = 0b1010
	# toggle visibility
	legs.visible = false
	player.l_leg_bone.visible = true
	player.r_leg_bone.visible = true
	player.visible = true
	
	return true
