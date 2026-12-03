extends Node2D

@onready var camera: Camera2D = $camera
@onready var player: CharacterBody2D = $Player

const ROOM_SIZE := Vector2(1280, 720)
var target: Vector2 = Vector2.ZERO

func _process(delta: float) -> void:
	var room_coords := (player.position / ROOM_SIZE).floor()
	target = (room_coords * ROOM_SIZE) + (ROOM_SIZE * 0.5)
	
	# Prevents target.y from going above (less than) 720
	target.y = minf(target.y, 720.0)
	
	camera.position = camera.position.lerp(target, delta * 15.0)
