class_name HealthComponent
extends Node

signal health_depleted

@export var health: float = 100.0
@export var max_health: float = 100.0


func take_damage(damage: float) -> void:
	if health <= 0:
		return

	health = maxf(health - damage, 0.0)
	print("Salud restante: ", health)
	if health <= 0:
		health_depleted.emit()


func reset_health() -> void:
	health = max_health
