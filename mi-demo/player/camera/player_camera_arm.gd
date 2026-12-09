extends SpringArm3D
class_name CameraArm

@export var target: Node3D
@export var speed: float = 10.0

var offset: Vector3

var camera: Camera3D

func _ready() -> void:
	camera = get_tree().get_first_node_in_group("main_camera")
	camera.current = true
	var default_player: Player = get_tree().get_first_node_in_group("full_player_body")
	offset = default_player.camera_offset
	target = default_player

# manually updates global position and restricts z rotation
func _physics_process(delta: float) -> void:
	rotation.z = 0
	if target:
		var target_interpolated_pos = target.get_global_transform_interpolated().origin
		global_position = global_position.lerp(target_interpolated_pos+offset, speed * delta)

# switches camera anchor point
func switch_target(new_target: Node3D, new_offset: Vector3) -> void:
	target = new_target
	offset = new_offset
