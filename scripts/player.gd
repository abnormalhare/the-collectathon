extends CharacterBody2D
class_name Player

enum PlayerState {
	IDLE,
	RUN,
	JUMP,
}

var state := PlayerState.IDLE

var pressed_left := false
var pressed_right := false
var held_left := false
var held_right := false

const gravity := 50.0
const terminal_velocity := 1000.0

const turn_x_accel := 30.0
const init_x_accel := 40.0
const x_accel := 20.0
const max_x_speed := 240.0

const jump_vel := -500.0
const jump_decrease_factor := 1.3

const ground_friction := 15.0
const air_friction := 6.0

var left := false
var right := false
var jump := false
var turning := false

var held_dir := 0
var holding := false

func transition(pos: Vector2):
	position = pos

func get_actions():
	left = Input.is_action_pressed("move_left")
	right = Input.is_action_pressed("move_right")
	jump = Input.is_action_pressed("jump")
	held_dir = int(right) - int(left)

func motion_dir() -> float:
	return velocity.normalized().x

func is_moving() -> bool:
	return int(left) ^ int(right) == 1

func can_jump() -> bool:
	return (Input.is_action_just_pressed("jump") or jump and state != PlayerState.JUMP) and is_on_floor() and not holding

func get_max_x_accel() -> float:
	if held_dir != motion_dir():
		turning = true
		return turn_x_accel
	elif timer <= 0.1:
		return init_x_accel
	else:
		turning = false
		return x_accel

func process_x_movement():
	var max_x_accel := get_max_x_accel()
	var curr_x_speed = max_x_speed * (Input.get_action_strength("move_right") - Input.get_action_strength("move_left"))
	var curr_x_accel = min(max_x_accel, abs(velocity.x - curr_x_speed))
	velocity.x += curr_x_accel * held_dir

var timer := 0.0
func _physics_process(delta: float) -> void:
	get_actions()
	var temp_state := state
	match state:
		PlayerState.IDLE: state_idle(delta)
		PlayerState.RUN:  state_run(delta)
		PlayerState.JUMP: state_jump(delta)
	
	timer += delta
	if temp_state != state:
		timer = 0.0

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

func state_idle(_delta: float):
	turning = false
	if not jump:
		holding = false
	
	if is_moving():
		state = PlayerState.RUN
		return
	
	if can_jump():
		state = PlayerState.JUMP
		return
	
	do_friction()
	do_gravity()
	move_and_slide()
	
func state_run(_delta: float):
	if not jump:
		holding = false

	if not is_moving():
		state = PlayerState.IDLE
		return
	
	if can_jump():
		state = PlayerState.JUMP
		return
	
	process_x_movement()
	do_gravity()
	move_and_slide()

func state_jump(_delta: float):
	holding = true

	if not jump or timer != 0 and is_on_floor() or timer > 0.4 or is_on_ceiling():
		if is_moving():
			state = PlayerState.RUN
		else:
			state = PlayerState.IDLE

	if timer < 0.1:
		velocity.y = jump_vel
	else:
		velocity.y = jump_vel - timer * jump_vel * jump_decrease_factor
	
	process_x_movement()
	do_gravity()
	move_and_slide()
