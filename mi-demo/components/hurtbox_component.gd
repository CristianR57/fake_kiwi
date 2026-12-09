class_name HurtboxComponent
extends Area3D

@export var health_component: HealthComponent

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area3D) -> void:
	var hitbox := area as HitboxComponent

	if hitbox and health_component:
		print("¡Se ha recibido un impacto!")
		health_component.take_damage(hitbox.damage)
		hitbox.damage_dealt.emit()
