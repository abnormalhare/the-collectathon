extends Node2D
class_name DeathPlane

signal kill_player()

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		kill_player.emit()
		$Area2D.collision_mask &= ~1
