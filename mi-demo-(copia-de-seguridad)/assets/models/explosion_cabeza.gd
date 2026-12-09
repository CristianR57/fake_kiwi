extends Node3D

@onready var cabeza: MeshInstance3D = $Cabeza
@onready var animacion: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	animacion.play("explotar")

	await animacion.animation_finished
	cabeza.hide()

	await get_tree().create_timer(1.5).timeout
	queue_free()
