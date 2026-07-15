extends Node2D

var curr_area: GameArea = null

const SCREEN_SIZE := 480.0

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
	curr_area.player = $Player
	add_child(curr_area)
	
	var pos: StartPos = null
	for obj in get_tree().get_nodes_in_group("StartPos"):
		if obj.name == area_start and "start_pos" in obj:
			pos = obj.start_pos
	if pos == null:
		assert(false, "StartPos %s @ %s does not exist!" % [area_start, area_name])
		return Error.ERR_BUG
	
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
	$Camera.position = next_camera_pos
