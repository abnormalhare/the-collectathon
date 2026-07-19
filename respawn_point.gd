extends Node2D
class_name RespawnPoint

signal set_respawn_point(pos: Vector2)

@onready var start_pos := $StartPos

func _ready() -> void:
	$StartPos.global_position = Vector2($StartPos.global_position.x, $StartPos.global_position.y - 16.0)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		set_respawn_point.emit($StartPos.global_position)
