extends Node2D

@onready var camera: Camera2D = $camera
@onready var player: Player = $Player
@onready var gameplayTile: TileMapLayer = $Gameplay

const ROOM_SIZE := Vector2(1280, 720)
const DOOR_LVL1 := Rect2i(-1, 11, 2, 4)

var target: Vector2 = Vector2.ZERO
var campos: Vector2 = Vector2.ZERO
var shakevalue: float = 0

func _ready() -> void:
	campos = camera.position
	player.died.connect(func():
		shakevalue = 16
		
		if player.deathcount == 3:
			var coords := range(DOOR_LVL1.get_area()).map(func(i: int) -> Vector2i:
				@warning_ignore("integer_division")
				return DOOR_LVL1.position + Vector2i(i % DOOR_LVL1.size.x, int(i / DOOR_LVL1.size.x))
			)

			for pos in coords:
				gameplayTile.erase_cell(pos)
		)
	RenderingServer.set_default_clear_color(Color.BLACK)

func _process(delta: float) -> void:
	if player.respawntime < 0.5:
		var room_coords := (player.position / ROOM_SIZE).floor()
		target = (room_coords * ROOM_SIZE) + (ROOM_SIZE * 0.5)
	
	# Prevents target.y from going above (less than) 720
	target.y = minf(target.y, 640.0)
	
	campos = campos.lerp(target, delta * 15.0)
	shakevalue = lerp(shakevalue, 0.0, delta * 15.0)
	camera.position = campos + Vector2(
		randf_range(-1, 1) * shakevalue,
		randf_range(-1, 1) * shakevalue
	)

func diezone(body: Node2D) -> void:
	if body != player: return
	body.die()
