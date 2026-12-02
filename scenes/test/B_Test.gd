extends Node2D

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_P:
		FeatureManager.remove_feature("ads")
	if event is InputEventKey and event.pressed and event.keycode == KEY_O:
		FeatureManager.remove_feature("tutorial")
