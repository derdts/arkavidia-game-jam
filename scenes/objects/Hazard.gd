extends Area2D

func _ready() -> void:
	add_to_group("hazard")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	var best: Node2D = null
	for p in get_tree().get_nodes_in_group("spawn_point"):
		if p.global_position.x <= body.global_position.x:
			if best == null or p.global_position.x > best.global_position.x:
				best = p
	if best == null:
		best = get_tree().get_first_node_in_group("spawn_point")
	if best == null:
		get_tree().reload_current_scene()
		return
	body.set_deferred("global_position", best.global_position)
	body.set_deferred("velocity", Vector2.ZERO)
