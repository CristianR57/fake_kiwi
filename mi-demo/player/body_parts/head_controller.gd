extends Node
class_name HeadController

@onready var cabeza: Node3D = $"../mesh_pivot"
@onready var hurtbox: HurtboxComponent = $"../HeadHurtbox"
@onready var health: HealthComponent = $"../HealthComponent"

@export var explosion_scene: PackedScene

var destroyed := false


func _ready() -> void:
	health.health_depleted.connect(destruir_cabeza)


func destruir_cabeza() -> void:

	if destroyed:
		return

	destroyed = true

	# Desactivar la Hurtbox
	hurtbox.set_deferred("monitoring", false)

	# Primera explosion
	crear_explosion()

	# Animar la cabeza
	var tween := create_tween()

	tween.tween_property(
		cabeza,
		"scale",
		Vector3.ONE * 1.15,
		0.08
	)
	# Segunda explosion
	crear_explosion()
	
	tween.tween_property(
		cabeza,
		"scale",
		Vector3.ZERO,
		0.20
	)

	await tween.finished

	cabeza.visible = false

	# Tercera explosion
	# await get_tree().create_timer(0.57).timeout
	await crear_explosion()
	# print("La cabeza ha explotado. Buscando el menú de pausa...")
	
	# Buscar el menú de pausa y mostrarlo en modo derrota.
	var pause_menu = get_tree().get_first_node_in_group("pause_menu")
	
	if pause_menu:
		# print("¡Menú de pausa encontrado!")
		pause_menu.show_death_menu()
	else:
		print("ERROR: No se encontró el menú de pausa.")

func crear_explosion() -> Signal:

	if explosion_scene == null:
		push_warning("No se ha asignado Explosion.tscn")
		return Signal()

	var explosion = explosion_scene.instantiate()

	get_tree().current_scene.add_child(explosion)
	explosion.global_position = cabeza.global_position
	
	return explosion.finished
