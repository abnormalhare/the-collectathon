extends Marker2D
class_name StartPos

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.get_parent().add_to_group("StartPos")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
