extends Player

@onready var full_body_collision: CollisionShape3D = %FullBodyCollision
@onready var torso_legs_collision: CollisionShape3D = %TorsoLegsCollision
@onready var head_torso_collision: CollisionShape3D = %HeadTorsoCollision

# bones (body part positions)
@onready var head_bone: BoneAttachment3D = $Armature/Skeleton/head_bone
@onready var spine_bone: BoneAttachment3D = $Armature/Skeleton/spine_bone
@onready var l_arm_bone: BoneAttachment3D = $Armature/Skeleton/l_arm_bone
@onready var r_arm_bone: BoneAttachment3D = $Armature/Skeleton/r_arm_bone
@onready var l_leg_bone: BoneAttachment3D = $Armature/Skeleton/l_leg_bone
@onready var r_leg_bone: BoneAttachment3D = $Armature/Skeleton/r_leg_bone

# hurtboxes (except head)
@onready var torso_hurtbox: Area3D = $Armature/Skeleton/spine_bone/TorsoHurtbox
@onready var l_arm_hurtbox: Area3D = $Armature/Skeleton/l_arm_bone/LeftArmHurtbox
@onready var r_arm_hurtbox: Area3D = $Armature/Skeleton/r_arm_bone/RightArmHurtbox
@onready var l_leg_hurtbox: Area3D = $Armature/Skeleton/l_leg_bone/LeftLegHurtbox
@onready var r_leg_hurtbox: Area3D = $Armature/Skeleton/r_leg_bone/RightLegHurtbox

@onready var torso_health_1: HealthComponent = $Armature/Skeleton/spine_bone/TorsoHurtbox/TorsoHealth1
var torso_destroyed := false

func _ready() -> void:
	is_active = true
	camera_offset = Vector3(0,2,0)
	# enable only full body collision
	torso_legs_collision.disabled = true
	head_torso_collision.disabled = true
	full_body_collision.disabled = false
	collisions = {"full_body": full_body_collision,
			"head_torso": head_torso_collision,
			"head_legs": null,
			"torso_legs": torso_legs_collision,
			"empty": null}
	movement_state_machine = %MovementStateMachine
	torso_health_1.health_depleted.connect(_on_torso_destroyed)

func _unhandled_key_input(event: InputEvent) -> void:
	if is_active:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			movement_state_machine.wants_to_jump = true

func _physics_process(delta: float) -> void:
	if movement_state_machine.wants_to_jump:
		movement_state_machine.jump()
	movement_state_machine.move(delta)

#func detach_main(player_array: Array[Player]) -> void:
#	movement_state_machine.detach_main(player_array)
func detach_main(player_array: Array[Player], apply_impulse: bool = false) -> void:
	movement_state_machine.detach_main(player_array, apply_impulse)

func attempt_reattach(other: Player) -> bool:
	#
	print("13")
	return movement_state_machine.attempt_reattach(other)

func attach_to_head() -> bool:
	#
	print("14")
	return movement_state_machine.attach_to_head()

func attach_to_legs() -> bool:
	#
	print("15")
	return movement_state_machine.attach_to_legs()
	
#func _on_torso_destroyed() -> void:
#	print("¡El torso ha recibido un impacto letal!")

func _on_torso_destroyed() -> void:
	if torso_destroyed:
		return

	torso_destroyed = true

	print("¡El torso ha recibido un impacto letal!")

	var manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
	
	if manager == null:
		push_error("No se encontró PlayerManager")
		return

	# Primera separación: extraer la cabeza.
	print("Separando la cabeza...")
	detach_main(manager.players, true)

	# Segunda separación: separar torso y piernas.
	print("Separando torso y piernas...")
	detach_main(manager.players, true)

	# La cabeza ya no debe permanecer activa.
	var head: Player = get_tree().get_first_node_in_group("player_head")
	if head:
		head.is_active = false

	# El torso será el personaje activo.
	var torso: Player = manager.player_torso
	torso.is_active = true

	manager.active_player = torso

	# Actualizar la cámara.
	manager.camera_arm.switch_target(torso, torso.camera_offset)

	print("¡Personaje completamente desarmado!")
	
#func reset_torso_damage_state() -> void:
#	torso_destroyed = false
#	torso_health_1.reset_health()
#	print("Estado del torso restaurado. Salud: ", torso_health_1.health)

func reset_torso_damage_state() -> void:
	torso_destroyed = false
	torso_health_1.reset_health()

	print("========== REINICIO DE SALUD ==========")
	print("TorsoHealth1: ", torso_health_1.health)
	print("TorsoHealth2: ", get_tree().get_first_node_in_group("player_torso").torso_health_2.health)
	print("=======================================")
