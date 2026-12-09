extends Player

func _ready() -> void:
	camera_arm = %PlayerLegsCameraArm
	camera = %LegsMainCamera
	move_speed = 7 # default value is 5
	move_acc = 10 # default is 10
	move_decc = 6
	super()

func attempt_reattach(other: Player) -> bool:
	#
	print("2")
	var full_body: Player = get_tree().get_first_node_in_group("full_player_body")
	full_body.reset_torso_damage_state()
	return other.attach_to_legs()

func attach_to_head_torso() -> bool:
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	var full_body: Player = get_tree().get_first_node_in_group("full_player_body")
	# toggle collisions
	collision_layer = 0
	collision_mask = 0
	#
	full_body.movement_state_machine.set_state("head_torso", "full_body")
	#
	print("REENSAMBLAJE: PlayerLegs.attach_to_head_torso()")
	full_body.reset_torso_damage_state()
	
	# toggle processes
	set_process(false)
	set_physics_process(false)
	# update player manager
	manager.players.erase(self)
	# fallback in case player switches to head mid reattachment
	full_body.is_active = true
	is_active = false
	manager.active_player = full_body 
	# animate reattachment
	var tween = create_tween()
	tween.tween_property(self, "global_position", full_body.global_position, 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	# toggle hurtboxes
	full_body.l_leg_hurtbox.collision_layer = 16
	full_body.l_leg_hurtbox.collision_mask = 0b1010
	full_body.r_leg_hurtbox.collision_layer = 16
	full_body.r_leg_hurtbox.collision_mask = 0b1010
	# toggle visibility
	visible = false
	full_body.l_leg_bone.visible = true
	full_body.r_leg_bone.visible = true
	full_body.visible = true
	
	return true

func attach_to_head() -> bool:
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	var head: Player = get_tree().get_first_node_in_group("player_head")
	var head_legs: Player = get_tree().get_first_node_in_group("player_head_legs")
	# update position
	var current_global_transform = global_transform
	head_legs.global_transform = current_global_transform
	# toggle collisions
	collision_layer = 0
	collision_mask = 0
	head.collision_layer = 0
	head.collision_mask = 0
	head_legs.collision_layer = 1
	head_legs.collision_mask = 0b101
	# toggle processes
	set_process(false)
	set_physics_process(false)
	head.set_process(false)
	head.set_physics_process(false)
	head_legs.set_process(true)
	head_legs.set_physics_process(true)
	# update player manager
	manager.players.erase(self)
	manager.players.erase(head)
	manager.players.append(head_legs)
	# update cameras and active player
	is_active = false
	head.is_active = false
	head_legs.is_active = true
	manager.active_player = head_legs 
	# animate reattachment
	var tween = create_tween()
	tween.tween_property(head, "global_position", global_position+Vector3(0,1,0), 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		head.reparent(head_legs.head_pivot)
		head.global_transform = head_legs.head_pivot.global_transform
		head.model_pivot.rotation = Vector3.ZERO)
	# toggle visibility
	visible = false
	head_legs.visible = true
	#
	print("3")
	return true

func attach_to_torso() -> bool:
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	var full_body: Player = get_tree().get_first_node_in_group("full_player_body")
	var torso: Player = get_tree().get_first_node_in_group("player_torso")
	# toggle collisions
	collision_layer = 0
	collision_mask = 0
	torso.collision_layer = 0
	torso.collision_mask = 0
	full_body.collision_layer = 1
	full_body.collision_mask = 0b101
	#
	full_body.movement_state_machine.set_state("empty", "torso_legs")
	#
	print("REENSAMBLAJE: PlayerLegs.attach_to_torso()")
	full_body.reset_torso_damage_state()

	# update position
	var current_global_transform = global_transform
	full_body.global_transform = current_global_transform
	# toggle processes
	set_process(false)
	set_physics_process(false)
	torso.set_process(false)
	torso.set_physics_process(false)
	full_body.set_process(true)
	full_body.set_physics_process(true)
	# update player manager
	manager.players.erase(self)
	manager.players.erase(torso)
	manager.players.append(full_body)
	# update cameras and active player
	full_body.is_active = true
	is_active = false
	torso.is_active = false
	manager.active_player = full_body 
	# animate reattachment
	var tween = create_tween()
	tween.tween_property(torso, "global_position", global_position + Vector3(0,1.3,0), 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	# toggle hurtboxes
	full_body.l_leg_hurtbox.collision_layer = 16
	full_body.l_leg_hurtbox.collision_mask = 0b1010
	full_body.r_leg_hurtbox.collision_layer = 16
	full_body.r_leg_hurtbox.collision_mask = 0b1010
	# toggle visibility
	torso.visible = false
	visible = false
	full_body.l_leg_bone.visible = true
	full_body.r_leg_bone.visible = true
	full_body.visible = true
		
	return true
