extends Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer


@export var damage_radius: float = 1.9
@export var damage_height: float = 0.8


func _ready() -> void:
	#_create_damage_area()
	await get_tree().create_timer(0.2).timeout
	animation_player.play("rotation")


#func _create_damage_area() -> void:
#	var damage_area := Area3D.new()
#	damage_area.name = "DamageArea"
#	damage_area.collision_layer = 0
#	damage_area.collision_mask = 1
#	damage_area.monitoring = true
#	add_child(damage_area)
#
#	var collision := CollisionShape3D.new()
#	var shape := CylinderShape3D.new()
#	shape.radius = damage_radius
#	shape.height = damage_height
#	collision.shape = shape
#	collision.position.y = damage_height * 0.5
#	damage_area.add_child(collision)
#	damage_area.body_entered.connect(_on_damage_area_body_entered)


#func _on_damage_area_body_entered(body: Node3D) -> void:
#	if body.has_method("detach_random_limb"):
#		body.detach_random_limb()
