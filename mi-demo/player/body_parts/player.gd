extends CharacterBody3D
class_name Player

var is_active: bool = false

# Knockback: impulso externo al movimiento normal
var knockback_timer: float = 0.0

var reattach_radius: float = 1.5

var model_pivot: Node3D
var collision: CollisionShape3D
var collisions: Dictionary[String, CollisionShape3D]

var wants_to_jump: bool = false

var move_speed: float = 4.0
var move_acc: float = 7.5 # acceleration
var move_decc: float = 7.5 # deceleration
var jump_speed: float = 6.0
var fall_acc: float = -15.0 # gravity
var movement_state_machine: MovementStateMachine = null

var camera: Camera3D
var camera_arm: SpringArm3D
var camera_offset: Vector3 = Vector3(0,1,0)

func _ready() -> void:
	# disable collisions
	collision_layer = 0
	collision_mask = 0
	# disable process
	set_process(false)
	set_physics_process(false)

func _unhandled_key_input(event: InputEvent) -> void:
	if is_active:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			wants_to_jump = true

func _physics_process(delta: float) -> void:
	if wants_to_jump and is_on_floor():
		wants_to_jump = false
		jump()
	move(delta)

# default move function
func move(delta) -> void:
	# handle gravity
	if !is_on_floor():
		velocity.y += fall_acc * delta
	# handle input only if this character is active
	if is_active:
		var move_input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		var direction: Vector2 = move_input.rotated(-camera_arm.rotation.y)
		var target: Vector2 = direction * move_speed
		var current_speed: Vector2 = Vector2(velocity.x, velocity.z)
		var result_speed: Vector2 = current_speed.move_toward(target, move_acc * delta)
		
		velocity.x = result_speed.x
		velocity.z = result_speed.y
		if direction:
			rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.y), 0.1)
		#else:
		#	velocity.x = move_toward(velocity.x, 0, move_decc * delta)
		#	velocity.z = move_toward(velocity.z, 0, move_decc * delta)
		else:
			if knockback_timer > 0.0:
				knockback_timer -= delta
			else:
				velocity.x = move_toward(velocity.x, 0, move_decc * delta)
				velocity.z = move_toward(velocity.z, 0, move_decc * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, move_decc * delta)
		velocity.z = move_toward(velocity.z, 0, move_decc * delta)
	# always call move_and_slide() on the player, active or not
	move_and_slide()

# default jump function. state machine runs this unless overwritten in the specific state node's script
func jump() -> void:
	velocity.y = jump_speed
	
func apply_knockback(impulse: Vector3, duration: float = 0.5) -> void:
	velocity += impulse
	knockback_timer = duration

# main detach button detected
#func detach_main(player_array: Array[Player]) -> void:
func detach_main(player_array: Array[Player], apply_impulse: bool = false) -> void:
	pass

# reattach functionality's first part template
func reattach(players: Array[Player]) -> void:
	#
	print("6")
	for p: Player in players:
		var distance: float = global_position.distance_to(p.global_position) # calculate distance to other body
		if distance < reattach_radius:
			if attempt_reattach(p): # if reattachment is succesfull stop looking for candidates
				break

# each player implements this differently
func attempt_reattach(other: Player) -> bool:
	return false

# double dispatch for reattach methods

func attach_to_torso_legs() -> bool:
	#
	print("7")
	return false

func attach_to_head_torso() -> bool:
	#
	print("8")
	return false

func attach_to_head() -> bool:
	#
	print("9")
	return false

func attach_to_torso() -> bool:
	#
	print("10")
	return false

func attach_to_legs() -> bool:
	#
	print("11")
	return false

func attach_to_head_legs() -> bool:
	#
	print("12")
	return false
