extends Node2D

@onready var start_pos := $StartPos

func _ready() -> void:
	$StartPos.global_position = Vector2(global_position.x, global_position.y - 16.0)
