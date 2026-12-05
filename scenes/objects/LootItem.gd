extends Area2D

signal collected(item_name: String)

@export var item_name := "Sepatu Pegas"
@export var jump_multiplier := 1.35

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	body.jump_velocity *= jump_multiplier
	collected.emit(item_name)
	queue_free()
