@tool
extends StaticBody2D

@export var size := Vector2(128, 32):
	set(value):
		size = value
		_apply()
@export var color := Color(0.25, 0.28, 0.4):
	set(value):
		color = value
		_apply()

func _ready() -> void:
	_apply()

func _apply() -> void:
	if not is_node_ready():
		return
	var shape := RectangleShape2D.new()
	shape.size = size
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = size / 2.0
	$Visual.size = size
	$Visual.color = color
