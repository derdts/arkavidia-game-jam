extends Node2D

@onready var label: Label = $Label

var _tween: Tween

func _ready() -> void:
	visible = false

func say(text: String, duration := 2.5) -> void:
	label.text = text
	visible = true
	modulate.a = 1.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(duration)
	_tween.tween_property(self, "modulate:a", 0.0, 0.3)
	_tween.tween_callback(func(): visible = false)

func shut_up() -> void:
	if _tween:
		_tween.kill()
	visible = false
