extends CharacterBody2D

@export var gravity := 1200.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = 0
	move_and_slide()
