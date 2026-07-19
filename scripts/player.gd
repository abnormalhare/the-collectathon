extends CharacterBody2D
class_name Player

signal stop_camera()

enum PlayerState {
	IDLE,
	RUN,
	FALL,
	JUMP,
	WALL_JUMP,
	DIE,
}

var state := PlayerState.IDLE

var pressed_left := false
var pressed_right := false
var held_left := false
var held_right := false

const gravity := 50.0
const terminal_velocity := 1000.0

const init_x_accel := 40.0
const x_accel := 20.0
const turn_x_accel := 30.0
const max_x_speed := 240.0
const max_x_wall_jump_speed := max_x_speed * 1.5

const wall_jump_vel_x := 300.0
const wall_jump_vel_y := -300.0
const jump_vel := -500.0
const jump_decrease_factor := 1.3
const max_jump_time := 0.4
const max_wall_jump_bounce_time := 0.2

const ground_friction := 8.0
const air_friction := 10.0

var left := false
var right := false
var jump := false
var turning := false

var held_dir := 0
var wall_jump_dir := 0
var already_jumped := false
var already_wall_jumped := false

# GameWorld.kill_player() ->
func kill():
	set_state(PlayerState.DIE)

func transition(pos: Vector2):
	position = pos

func get_actions():
	left = Input.is_action_pressed("move_left")
	right = Input.is_action_pressed("move_right")
	jump = Input.is_action_pressed("jump")
	held_dir = int(right) - int(left)

func motion_dir() -> float:
	if velocity.x == 0: return 0
	return velocity.x / abs(velocity.x)

func is_moving() -> bool:
	return int(left) ^ int(right) == 1

func can_functionally_jump(jump_state: PlayerState):
	return (Input.is_action_just_pressed("jump") or jump and state != jump_state) and not already_jumped

func can_jump() -> bool:
	return can_functionally_jump(PlayerState.JUMP) and is_on_floor()

func can_wall_jump() -> bool:
	return can_functionally_jump(PlayerState.WALL_JUMP) and is_on_wall() and not already_wall_jumped

func get_max_x_accel() -> float:
	if held_dir != motion_dir():
		turning = true
		return turn_x_accel
	elif timer <= 0.1:
		return init_x_accel
	else:
		turning = false
		return x_accel

func process_x_movement(max_speed: float):
	var max_x_accel := get_max_x_accel()
	var curr_x_speed = max_speed * (Input.get_action_strength("move_right") - Input.get_action_strength("move_left"))
	var curr_x_accel = min(max_x_accel, abs(velocity.x - curr_x_speed))
	velocity.x += curr_x_accel * held_dir
	if abs(velocity.x) > max_speed:
		velocity.x = max_speed * held_dir

func get_friction() -> float:
	return ground_friction if is_on_floor() else air_friction

func do_friction():
	var friction = get_friction() * motion_dir()
	if abs(friction) > abs(velocity.x):
		velocity.x = 0
	else:
		velocity.x -= friction

func do_gravity():
	velocity.y = min(velocity.y + gravity, terminal_velocity)

func set_anim_dir():
	if motion_dir() != 0:
		$AnimatedSprite2D.flip_h = motion_dir() == -1

func set_state(new_state: PlayerState):
	state = new_state
	timer = 0.0

var timer := 0.0
func _physics_process(delta: float) -> void:
	get_actions()
	var temp_state := state
	match state:
		PlayerState.IDLE: state_idle()
		PlayerState.RUN:  state_run()
		PlayerState.JUMP: state_jump()
		PlayerState.FALL: state_fall()
		PlayerState.WALL_JUMP: state_wall_jump()
		PlayerState.DIE: state_die()
	
	timer += delta
	if temp_state != state:
		timer = 0.0

func state_idle():
	turning = false
	if not jump:
		already_jumped = false
	already_wall_jumped = false
	
	set_anim_dir()
	
	if is_moving():
		state = PlayerState.RUN
		return
	
	if can_jump():
		state = PlayerState.JUMP
		return
	
	do_friction()
	do_gravity()
	move_and_slide()
	
func state_run():
	if not jump:
		already_jumped = false
	already_wall_jumped = false
	
	set_anim_dir()
	
	if not is_on_floor():
		state = PlayerState.FALL
		return

	if not is_moving():
		state = PlayerState.IDLE
		return
	
	if can_jump():
		state = PlayerState.JUMP
		return
	
	process_x_movement(max_x_speed)
	do_gravity()
	do_friction()
	move_and_slide()

func state_fall():
	if not jump:
		already_jumped = false

	set_anim_dir()
	
	if Input.is_action_just_pressed("jump"):
		if can_wall_jump():
			state = PlayerState.WALL_JUMP
			return
		if can_jump():
			state = PlayerState.JUMP
			return
	
	if is_on_floor():
		if is_moving():
			state = PlayerState.RUN
		else:
			state = PlayerState.IDLE
		return
	
	process_x_movement(max_x_speed)
	do_gravity()
	move_and_slide()

func state_jump():
	already_jumped = true
	
	set_anim_dir()

	if not jump or timer != 0 and is_on_floor() or timer > max_jump_time or is_on_ceiling():
		state = PlayerState.FALL
		return

	if timer < 0.1:
		velocity.y = jump_vel
	else:
		velocity.y = jump_vel - timer * jump_vel * jump_decrease_factor

	process_x_movement(max_x_speed)
	do_gravity()
	do_friction()
	move_and_slide()

func state_wall_jump():
	already_jumped = true
	already_wall_jumped = true
	
	set_anim_dir()
	
	if not jump or timer != 0 and is_on_floor() or timer > max_jump_time or is_on_ceiling():
		state = PlayerState.FALL
		return
	
	if timer < 0.1:
		velocity.x = wall_jump_vel_x * wall_jump_dir
		velocity.y = wall_jump_vel_y
	else:
		velocity.y = jump_vel - timer * jump_vel * jump_decrease_factor
	
	process_x_movement(max_x_wall_jump_speed)
	do_gravity()
	do_friction()
	move_and_slide()

const death_accel := 50.0
const death_vel := -250.0
func state_die():
	if timer > 2.0:
		get_tree().reload_current_scene()
	
	if timer == 0.0:
		stop_camera.emit()
		collision_mask &= ~2
		$Hurtbox.collision_mask &= ~4
		velocity.x = 0
		velocity.y = death_vel
	else:
		velocity.y += death_accel
	
	move_and_slide()

func _on_wall_jump_right_body_entered(body: Node2D) -> void:
	if body.is_class("TileMapLayer"):
		wall_jump_dir = -1


func _on_wall_jump_left_body_entered(body: Node2D) -> void:
	if body.is_class("TileMapLayer"):
		wall_jump_dir = 1


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_class("TileMapLayer"):
		set_state(PlayerState.DIE)
