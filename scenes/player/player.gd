extends CharacterBody2D
class_name Player

@export var speed := 220.0
@export var acceleration := 2000.0
@export var jump_velocity := -420.0
@export var gravity := 2000.0

@onready var sprite: AnimatedSprite2D = $Sprite2D

var spawnpoint: Vector2 = Vector2.ZERO
var respawntime: float = 0
var deathcount: int = 0

signal died

func _ready() -> void:
	spawnpoint = position

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta	

	if Input.is_action_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, dir * speed, acceleration * delta)
	
	move_and_slide()

func _process(delta: float) -> void:
	if respawntime > 0.0: respawntime = maxf(respawntime - delta, 0.0)
	sprite.visible = respawntime >= 0.5 or fmod(respawntime, 0.1) < 0.05
	if abs(velocity.x) > 0: sprite.flip_h = velocity.x < 0
	if not is_on_floor():
		sprite.play("jump")
		return
	elif velocity.x != 0:
		sprite.play("run")
		return
	else:
		sprite.play("default")

func die() -> void:
	if respawntime > 0: return
	respawntime = 1.0
	died.emit()
	await get_tree().create_timer(0.5).timeout
	position = spawnpoint
	velocity = Vector2.ZERO
	deathcount += 1
