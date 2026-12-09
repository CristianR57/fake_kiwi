extends Player

var collision_radius = 0.295

func _ready() -> void:
	collision = $DetachedHeadCollision
	model_pivot = $mesh_pivot
	move_speed = 5.0
	move_acc = 10.0 # acceleration
	move_decc = 7.5 # deceleration
	fall_acc = -15.0 # gravity
	super()

func _unhandled_key_input(event: InputEvent) -> void:
	pass

func _physics_process(delta: float) -> void:
	if wants_to_jump and is_on_floor():
		wants_to_jump = false
		jump()
	move(delta)

func move(delta) -> void:
	super(delta)
	var horizontal_velocity: Vector3 = Vector3(velocity.x, 0, velocity.z)
	if horizontal_velocity.length_squared() > 0.001:
		# calculate angle of rotation based on distance travelled
		var distance_traveled: float = horizontal_velocity.length() * delta
		var rotation_angle: float = distance_traveled / collision_radius
		# find rotation axis (cross product between UP and direction of movement)
		var move_direction: Vector3 = horizontal_velocity.normalized()
		var rotation_axis: Vector3 = Vector3.UP.cross(move_direction).normalized()
		# rotate the model
		model_pivot.global_rotate(rotation_axis, rotation_angle)

func jump() -> void:
	pass

func attempt_reattach(other: Player) -> bool:
	return other.attach_to_head()

func attach_to_torso_legs() -> bool:
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	var full_body: Player = get_tree().get_first_node_in_group("full_player_body")
	# toggle collisions
	collision_layer = 0
	collision_mask = 0
	full_body.movement_state_machine.set_state("torso_legs", "full_body")
	#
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
	tween.tween_property(self, "global_position", full_body.global_position + Vector3(0,1.5,0), 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		self.reparent(full_body.head_bone)
		self.global_transform = full_body.head_bone.global_transform
		self.model_pivot.rotation = Vector3.ZERO)
	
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
	full_body.movement_state_machine.set_state("empty", "head_torso")
	# update position
	var current_global_transform = torso.global_transform
	full_body.global_transform = current_global_transform
	full_body.global_position += Vector3(0,-1,0)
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
	tween.tween_property(self, "global_position", full_body.global_position + Vector3(0,1.3,0), 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		self.reparent(full_body.head_bone)
		self.global_transform = full_body.head_bone.global_transform
		self.model_pivot.rotation = Vector3.ZERO)
	# toggle hurtboxes
	full_body.l_leg_hurtbox.collision_layer = 0
	full_body.l_leg_hurtbox.collision_mask = 0
	full_body.r_leg_hurtbox.collision_layer = 0
	full_body.r_leg_hurtbox.collision_mask = 0
	# toggle visibility
	torso.visible = false
	full_body.l_leg_bone.visible = false
	full_body.r_leg_bone.visible = false
	full_body.visible = true
		
	return true

func attach_to_legs() -> bool:
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	var legs: Player = get_tree().get_first_node_in_group("player_legs")
	var head_legs: Player = get_tree().get_first_node_in_group("player_head_legs")
	# update position
	var current_global_transform = legs.global_transform
	head_legs.global_transform = current_global_transform
	# toggle collisions
	collision_layer = 0
	collision_mask = 0
	legs.collision_layer = 0
	legs.collision_mask = 0
	head_legs.collision_layer = 1
	head_legs.collision_mask = 0b101
	# toggle processes
	set_process(false)
	set_physics_process(false)
	legs.set_process(false)
	legs.set_physics_process(false)
	head_legs.set_process(true)
	head_legs.set_physics_process(true)
	# update player manager
	manager.players.erase(self)
	manager.players.erase(legs)
	manager.players.append(head_legs)
	# update cameras and active player
	is_active = false
	legs.is_active = false
	head_legs.is_active = true
	manager.active_player = head_legs 
	# animate reattachment
	var tween = create_tween()
	tween.tween_property(self, "global_position", legs.global_position + Vector3(0,1.3,0), 0.3)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		self.reparent(head_legs.head_pivot)
		self.global_transform = head_legs.head_pivot.global_transform
		self.model_pivot.rotation = Vector3.ZERO)
	# animate camera
	manager.camera_transition(legs.camera, legs.camera_arm, head_legs.camera, head_legs.camera_arm)
	# toggle visibility
	legs.visible = false
	head_legs.visible = true
		
	return true
