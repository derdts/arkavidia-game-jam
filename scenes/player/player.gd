extends CharacterBody2D

@export var speed := 220.0
@export var acceleration := 1600.0
@export var jump_velocity := -420.0
@export var gravity := 1200.0

@onready var sprite: AnimatedSprite2D = $Sprite2D

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta	

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, dir * speed, acceleration * delta)
	
	move_and_slide()

func _process(delta: float) -> void:
	if abs(velocity.x) > 0: sprite.flip_h = velocity.x < 0
	if abs(velocity.y) >= 2:
		sprite.play("jump")
		return
	elif velocity.x != 0:
		sprite.play("run")
		return
	else:
		sprite.play("default")
