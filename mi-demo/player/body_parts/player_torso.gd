extends Player
@onready var torso_health_2: HealthComponent = $Armature/Skeleton3D/spine_bone/DetachedTorso/TorsoHealth2

func _ready() -> void:
	camera_arm = %TorsoCameraArm
	camera = %TorsoCamera
	move_speed = 2 # default value is 5. The goal is to simulate crawling
	move_acc = 5 # default is 10
	super()
	
	torso_health_2.health_depleted.connect(_on_torso_destroyed)

func jump() -> void:
	pass

func attempt_reattach(other: Player) -> bool:
	#
	print("1")
	return other.attach_to_torso()

func attach_to_head() -> bool:
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	var full_body: Player = get_tree().get_first_node_in_group("full_player_body")
	var head: Player = get_tree().get_first_node_in_group("player_head")
	# toggle collisions
	collision_layer = 0
	collision_mask = 0
	head.collision_layer = 0
	head.collision_mask = 0
	full_body.collision_layer = 1
	full_body.collision_mask = 0b101
	#
	full_body.movement_state_machine.set_state("empty", "head_torso")
	#
	print("REENSAMBLAJE: PlayerTorso.attach_to_head()")
	full_body.reset_torso_damage_state()
	
	# update position
	var current_global_transform = global_transform
	full_body.global_transform = current_global_transform
	full_body.global_position += Vector3(0,-1,0) # offset torso to floor height
	# toggle processes
	set_process(false)
	set_physics_process(false)
	head.set_process(false)
	head.set_physics_process(false)
	full_body.set_process(true)
	full_body.set_physics_process(true)
	# update player manager
	manager.players.erase(self)
	manager.players.erase(head)
	manager.players.append(full_body)
	# update cameras and active player
	full_body.is_active = true
	is_active = false
	head.is_active = false
	manager.active_player = full_body 
	# animate reattachment
	var tween = create_tween()
	tween.tween_property(head, "global_position", global_position+Vector3(0,1.15,0), 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		head.reparent(full_body.head_bone)
		head.global_transform = full_body.head_bone.global_transform
		head.model_pivot.rotation = Vector3.ZERO)
	# toggle hurtboxes
	full_body.l_leg_hurtbox.collision_layer = 0
	full_body.l_leg_hurtbox.collision_mask = 0
	full_body.r_leg_hurtbox.collision_layer = 0
	full_body.r_leg_hurtbox.collision_mask = 0
	# toggle visibility
	visible = false
	full_body.l_leg_bone.visible = false
	full_body.r_leg_bone.visible = false
	full_body.visible = true
		
	return true

func attach_to_legs() -> bool:
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	var full_body: Player = get_tree().get_first_node_in_group("full_player_body")
	var legs: Player = get_tree().get_first_node_in_group("player_legs")
	# toggle collisions
	collision_layer = 0
	collision_mask = 0
	legs.collision_layer = 0
	legs.collision_mask = 0
	full_body.collision_layer = 1
	full_body.collision_mask = 0b101
	#
	full_body.movement_state_machine.set_state("empty", "torso_legs")
	#
	print("REENSAMBLAJE: PlayerTorso.attach_to_legs()")
	full_body.reset_torso_damage_state()
	
	# update position
	var current_global_transform = legs.global_transform
	full_body.global_transform = current_global_transform
	# toggle processes
	set_process(false)
	set_physics_process(false)
	legs.set_process(false)
	legs.set_physics_process(false)
	full_body.set_process(true)
	full_body.set_physics_process(true)
	# update player manager
	manager.players.erase(self)
	manager.players.erase(legs)
	manager.players.append(full_body)
	# update active player
	full_body.is_active = true
	is_active = false
	legs.is_active = false
	manager.active_player = full_body 
	# animate reattachment
	var tween = create_tween()
	tween.tween_property(self, "global_position", full_body.global_position + Vector3(0,1.3,0), 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	# toggle hurtboxes
	full_body.l_leg_hurtbox.collision_layer = 16
	full_body.l_leg_hurtbox.collision_mask = 0b1010
	full_body.r_leg_hurtbox.collision_layer = 16
	full_body.r_leg_hurtbox.collision_mask = 0b1010
	# toggle visibility
	legs.visible = false
	visible = false
	full_body.l_leg_bone.visible = true
	full_body.r_leg_bone.visible = true
	full_body.visible = true
		
	return true
	
func _on_torso_destroyed() -> void:
	print("¡El torso independiente2 ha recibido un impacto letal!")
