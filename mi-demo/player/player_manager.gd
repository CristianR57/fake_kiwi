extends Node3D
class_name PlayerManager

# transition camera
@onready var camera_arm: CameraArm = %MainCameraArm
@onready var camera: Camera3D = %MainCamera
var mouse_sensitivity: float = 0.005
var camera_pitch_min: float = -60
var camera_pitch_max: float = 60

# composite bodies
@onready var player_full_body: Player = %FullPlayerBody
@onready var player_legs: Player = %PlayerLegs
@onready var player_torso: Player = %PlayerTorso
@onready var player_head_legs: Player = %PlayerHeadLegs

var players: Array[Player] = []

var active_player: Player

func _ready() -> void:
	for player in get_tree().get_nodes_in_group("players"):
		if player is Player:
			player.camera_arm = camera_arm
			player.camera = camera
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# initiallize active player
	active_player = player_full_body
	players.append(player_full_body)
	# disable inactive composite bodies (both legs, torso & arms)
	player_legs.visible = false
	player_torso.visible = false
	player_head_legs.visible = false

# mainly used for camera movement
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
		camera_arm.rotation.y -= mouse_motion.relative.x * mouse_sensitivity
		camera_arm.rotation.x = clamp(
			camera_arm.rotation.x - mouse_motion.relative.y * mouse_sensitivity,
			deg_to_rad(camera_pitch_min),
			deg_to_rad(camera_pitch_max))

func _unhandled_key_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("detach_primary"):
		active_player.detach_main(players)
		camera_arm.switch_target(active_player, active_player.camera_offset)
	if Input.is_action_just_pressed("control_next_body"):
		if players.size() > 1:
			next_player()
	if Input.is_action_just_pressed("reattach"):
		if players.size() > 1:
			active_player.reattach(players)
			camera_arm.switch_target(active_player, active_player.camera_offset)
func next_player() -> void:
	var next_idx: int = (players.find(active_player) + 1) % players.size()
	active_player.is_active = false
	active_player = players[next_idx]
	active_player.is_active = true
	camera_arm.switch_target(active_player, active_player.camera_offset)
