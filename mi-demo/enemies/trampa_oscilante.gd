extends Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var pivot: Node3D = $Pivot

#@export var damage_radius: float = 0.8
#@export var damage_height: float = 1.5
@export var start_delay: float = 0.2
@export var start_at_half: bool = false


func _ready() -> void:
	#_create_damage_area()
	await get_tree().create_timer(start_delay).timeout
	animation_player.play("oscilacion")
	
	if start_at_half:
		animation_player.seek(animation_player.current_animation_length / 2.0, true)


#func _create_damage_area() -> void:
#	var damage_area := Area3D.new()
#	damage_area.name = "DamageArea"
#	damage_area.collision_layer = 0
#	damage_area.collision_mask = 1
#	damage_area.monitoring = true
	
#	pivot.add_child(damage_area)
#	damage_area.position = Vector3(0, -5.25, 0)
	
#	var collision := CollisionShape3D.new()
#	var shape := CylinderShape3D.new()
	
#	shape.radius = damage_radius
#	shape.height = damage_height
	
#	collision.shape = shape
	
#	damage_area.add_child(collision)
	
#	damage_area.body_entered.connect(_on_damage_area_body_entered)


#func _on_damage_area_body_entered(body: Node3D) -> void:
#	if body.has_method("detach_random_limb"):
#		body.detach_random_limb()
