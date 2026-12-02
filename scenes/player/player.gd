extends CharacterBody2D

@export_group("Gerak horizontal")
@export var speed := 260.0
@export var ground_accel := 4000.0
@export var ground_decel := 5000.0
@export var air_accel := 3200.0
@export var air_decel := 3200.0

@export_group("Lompat")
@export var jump_velocity := -480.0
@export var jump_cut := 0.5
@export var gravity_up := 1200.0
@export var gravity_down := 1900.0
@export var max_fall_speed := 700.0
@export var coyote_time := 0.1
@export var jump_buffer_time := 0.12

var _coyote := 0.0
var _buffer := 0.0

func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()

	if on_floor:
		_coyote = coyote_time
	else:
		_coyote = maxf(_coyote - delta, 0.0)

	if Input.is_action_just_pressed("jump"):
		_buffer = jump_buffer_time
	else:
		_buffer = maxf(_buffer - delta, 0.0)

	if not on_floor:
		var g := gravity_up if velocity.y < 0.0 else gravity_down
		velocity.y = minf(velocity.y + g * delta, max_fall_speed)

	if _buffer > 0.0 and _coyote > 0.0:
		velocity.y = jump_velocity
		_buffer = 0.0
		_coyote = 0.0

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut

	var dir := Input.get_axis("move_left", "move_right")
	var rate: float
	if dir != 0.0:
		rate = ground_accel if on_floor else air_accel
	else:
		rate = ground_decel if on_floor else air_decel
	velocity.x = move_toward(velocity.x, dir * speed, rate * delta)

	move_and_slide()
