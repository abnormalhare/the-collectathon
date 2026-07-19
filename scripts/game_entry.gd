extends Node2D

var curr_area: GameWorld = null
var world_color := Vector4()
var end_colors := false
var camera_can_move := true

const SCREEN_SIZE := 480.0

var end_color_timer := 0.0
const end_color_timer_loop := 4.5
const end_color_timer_cycle := end_color_timer_loop / 3
func do_end_color(delta: float):
	print("test")
	end_color_timer += delta
	if end_color_timer >= end_color_timer_loop:
		end_color_timer -= end_color_timer_loop
	
	var red := 0.0
	var green := 0.0
	var blue := 0.0
	
	if   end_color_timer < end_color_timer_cycle * 1:
		var cycle = end_color_timer
		red = 1.0
		green = cycle / end_color_timer_cycle
		blue = 1.0 - (cycle / end_color_timer_cycle)
	elif end_color_timer < end_color_timer_cycle * 2:
		var cycle = end_color_timer - end_color_timer_cycle * 1
		red = 1.0 - (cycle / end_color_timer_cycle)
		green = 1.0
		blue = cycle / end_color_timer_cycle
	elif end_color_timer < end_color_timer_cycle * 3:
		var cycle = end_color_timer - end_color_timer_cycle * 2
		red = cycle / end_color_timer_cycle
		green = 1.0 - (cycle / end_color_timer_cycle)
		blue = 1.0
	_set_world_color(Vector4(red, green, blue, 1))

func _set_world_color(color: Vector4):
	world_color = color
	curr_area.tiles.material.set_shader_parameter("tint_color", world_color)
	RenderingServer.set_default_clear_color(Color(world_color.x, world_color.y, world_color.z, world_color.w) * 0.5)

func set_world_color(delta: float, color: Vector4):
	if color.w == 2.0:
		end_colors = true
		do_end_color(delta)
	else:
		_set_world_color(color)

func load_area(area_name: String, area_start: String) -> Vector2:
	if not area_name or not area_start: 
		assert(false, "Please put a name and start position")
		return Vector2()
	
	var area: PackedScene = load("res://scenes/worlds/%s.tscn" % area_name)
	if area == null:
		assert(false, "Can't load %s" % area_name)
		return Vector2()
	
	if curr_area != null:
		curr_area.queue_free()
		remove_child(curr_area)
	
	curr_area = area.instantiate()
	curr_area.set_respawn_point.connect(set_respawn_point)
	add_child(curr_area)
	
	var pos: StartPos = null
	var color: Vector4
	for obj in get_tree().get_nodes_in_group("StartPos"):
		if obj.name == area_start:
			if "start_pos" in obj:
				pos = obj.start_pos
			else:
				assert(false, "StartPos %s @ %s does not exist!" % [area_start, area_name])
				return Vector2()
			if "color" in obj:
				color = obj.color
			break

	if color != null:
		set_world_color(0, color)
	else:
		var player_chunk_pos := get_player_chunk_pos()
		set_world_color(0, curr_area.colors.get(player_chunk_pos, world_color))
	
	return pos.global_position

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var pos := load_area("world1", "Start")
	if Save.respawn_location != Vector2.ZERO:
		$Player.transition(Save.respawn_location)
	else:
		$Player.transition(pos)

func get_player_chunk_pos() -> Vector2i:
	var player_pos: Vector2 = $Player.position
	var x_dir = 0 if $Player.position.x >= 0 else -1
	var y_dir = 0 if $Player.position.y >= 0 else -1
	
	var player_chunk_pos: Vector2i = player_pos / SCREEN_SIZE
	player_chunk_pos.x += x_dir
	player_chunk_pos.y += y_dir
	
	return player_chunk_pos

func should_move_camera(pos: Vector2) -> bool:
	if not camera_can_move: return false
	return pos != $Camera.position

func _process(delta: float) -> void:
	var player_chunk_pos := get_player_chunk_pos()
	var next_camera_pos := Vector2(player_chunk_pos.x * SCREEN_SIZE + SCREEN_SIZE / 2, player_chunk_pos.y * SCREEN_SIZE + SCREEN_SIZE / 2)
	if should_move_camera(next_camera_pos) or end_colors:
		var next_color = curr_area.colors.get(player_chunk_pos, world_color)
		set_world_color(delta, next_color)
		
	if should_move_camera(next_camera_pos):
		$Camera.position = next_camera_pos
		print(player_chunk_pos)


func _on_player_stop_camera() -> void:
	camera_can_move = false

func set_respawn_point(pos: Vector2) -> void:
	Save.respawn_location = pos
