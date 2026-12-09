extends Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var puerta_pivot: Node3D = $PuertaPivot

func _on_detector_puerta_body_entered(body: Node3D) -> void:
	if body is Player:
		var player_manager: PlayerManager = get_tree().get_first_node_in_group("player_manager")
		
		if animation_player.is_playing():
			return
		
		if player_manager.active_player != get_tree().get_first_node_in_group("player_head"):
			return
		
		if puerta_pivot.rotation_degrees.y < 45:
			animation_player.play("AbrirPuerta")
		else:
			animation_player.play_backwards("AbrirPuerta")
