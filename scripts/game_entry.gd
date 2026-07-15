extends Node2D

var curr_area: GameWorld = null
var world_color := Vector4()

const SCREEN_SIZE := 480.0

func set_world_color(color: Vector4):
	world_color = color
	curr_area.tiles.material.set_shader_parameter("tint_color", world_color)
	RenderingServer.set_default_clear_color(Color(world_color.x, world_color.y, world_color.z, world_color.w) * 0.5)

func load_area(area_name: String, area_start: String) -> Error:
	if not area_name or not area_start: 
		assert(false, "Please put a name and start position")
		return Error.ERR_CANT_RESOLVE
	
	var area: PackedScene = load("res://scenes/worlds/%s.tscn" % area_name)
	if area == null:
		assert(false, "Can't load %s" % area_name)
		return Error.ERR_CANT_OPEN
	
	if curr_area != null:
		curr_area.queue_free()
		remove_child(curr_area)
	
	curr_area = area.instantiate()
	add_child(curr_area)
	
	var pos: StartPos = null
	var color: Vector4
	for obj in get_tree().get_nodes_in_group("StartPos"):
		if obj.name == area_start:
			if "start_pos" in obj:
				pos = obj.start_pos
			else:
				assert(false, "StartPos %s @ %s does not exist!" % [area_start, area_name])
				return Error.ERR_BUG
			if "color" in obj:
				color = obj.color
			break
	if color != null:
		set_world_color(color)
	
	$Player.transition(pos.global_position)
	return Error.OK

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_area("std_world", "Start")

func get_player_chunk_pos() -> Vector2i:
	var player_pos: Vector2 = $Player.position
	var x_dir = 0 if $Player.position.x >= 0 else -1
	var y_dir = 0 if $Player.position.y >= 0 else -1
	
	var player_chunk_pos: Vector2i = player_pos / SCREEN_SIZE
	player_chunk_pos.x += x_dir
	player_chunk_pos.y += y_dir
	
	return player_chunk_pos

func _process(_delta: float) -> void:
	var player_chunk_pos := get_player_chunk_pos()
	var next_camera_pos := Vector2(player_chunk_pos.x * SCREEN_SIZE + SCREEN_SIZE / 2, player_chunk_pos.y * SCREEN_SIZE + SCREEN_SIZE / 2)
	if next_camera_pos != $Camera.position:
		print(player_chunk_pos)
		$Camera.position = next_camera_pos
		var next_color = curr_area.colors.get(player_chunk_pos, world_color)
		set_world_color(next_color)
