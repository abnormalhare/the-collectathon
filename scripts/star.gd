extends Area2D
class_name Star

signal update_star_count()

var end_movement := Vector2.ZERO
var collected := false
var timer := 0.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if collected:
		if timer == 0.0:
			create_tween().tween_property(self, "global_position", end_movement, 0.3) \
				.set_trans(Tween.TRANS_CUBIC) \
				.set_ease(Tween.EASE_OUT)
		timer += delta
		if timer >= 1.0:
			queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		collected = true
		end_movement = Vector2(global_position.x, global_position.y - 30.0)
		Save.collect_star(name)
		update_star_count.emit()
