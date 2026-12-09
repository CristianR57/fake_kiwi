extends Player

@onready var head_pivot: Node3D = $Armature/Skeleton3D/head_bone/head_pivot

func _ready() -> void:
	super()

# detach head
#func detach_main(player_array: Array[Player]) -> void:
func detach_main(player_array: Array[Player], apply_impulse: bool = false) -> void:
	var detached_head: Player = get_tree().get_first_node_in_group("player_head")
	var legs: Player = get_tree().get_first_node_in_group("player_legs")
	# update transforms
	var head_global_transform: Transform3D = detached_head.global_transform
	var legs_global_transform: Transform3D = global_transform
	detached_head.reparent(get_tree().get_first_node_in_group("player_manager"))
	detached_head.global_transform = head_global_transform
	legs.global_transform = legs_global_transform
	# toggle collisions
	detached_head.collision_layer = 1 # is player
	detached_head.collision_mask = 0b101 # collide with another player and the environment
	legs.collision_layer = 1
	legs.collision_mask = 0b101
	collision_layer = 0
	collision_mask = 0
	# toggle processes
	detached_head.set_process(true)
	detached_head.set_physics_process(true)
	legs.set_process(true)
	legs.set_physics_process(true)
	set_process(false)
	set_physics_process(false)
	# handle states, by default control will be transfered to the head
	is_active = false
	legs.is_active = false
	detached_head.is_active = true
	# update player manager's player array
	player_array.erase(self)
	player_array.append(detached_head)
	player_array.append(legs)
	# toggle visibility
	visible = false
	legs.visible = true
	detached_head.visible = true
	# update player manager's active player
	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	manager.active_player = detached_head
	#
	print("4")

func attempt_reattach(other: Player) -> bool:
	#
	print("5")
	return other.attach_to_head_legs()
