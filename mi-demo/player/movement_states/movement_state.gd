extends Node
class_name MovementState

## -------- THIS CLASS IS A TEMPLATE FOR SPECIFIC STATES (with some default values)--------

@export var move_speed: float = 4.0
@export var move_acc: float = 7.5 # acceleration
@export var move_decc: float = 7.5 # deceleration
@export var jump_speed: float = 6.0
@export var fall_acc: float = -15.0 # gravity

var player: Player

# default move function. state machine runs this unless overwritten in the specific state node's script
func move(delta) -> void:
	# handle gravity
	if !player.is_on_floor():
		player.velocity.y += fall_acc * delta
	# handle input only if this character is active
	if player.is_active:
		var move_input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		var direction: Vector2 = move_input.rotated(-player.camera_arm.rotation.y)
		var target: Vector2 = direction * move_speed
		var current_speed: Vector2 = Vector2(player.velocity.x, player.velocity.z)
		var result_speed: Vector2 = current_speed.move_toward(target, move_acc * delta)
		
		player.velocity.x = result_speed.x
		player.velocity.z = result_speed.y
		if direction:
			player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x, -direction.y), 0.1)
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, move_decc)
		player.velocity.z = move_toward(player.velocity.z, 0, move_decc)
	# always call move_and_slide() on the player, active or not
	player.move_and_slide()

# default jump function. state machine runs this unless overwritten in the specific state node's script
func jump() -> void:
	player.velocity.y = jump_speed

# state transitions

# most will only use this one
#func detach_main(state_machine: MovementStateMachine, player_array: Array[Player]) -> void:
#	pass
func detach_main(state_machine: MovementStateMachine, player_array: Array[Player], apply_impulse: bool = false) -> void:
	pass

func detach_secondary(state_machine: MovementStateMachine, player_array: Array[Player]) -> void:
	pass

# reattach functions

func attempt_reattach(other: Player) -> bool:
	return false

func attach_to_head(state_machine: MovementStateMachine) -> bool:
	return false

func attach_to_legs(state_machine: MovementStateMachine) -> bool:
	return false
