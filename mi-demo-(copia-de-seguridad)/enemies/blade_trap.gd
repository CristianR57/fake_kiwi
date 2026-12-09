extends Node3D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready():
	await get_tree().create_timer(0.2).timeout
	animation_player.play("rotation")
