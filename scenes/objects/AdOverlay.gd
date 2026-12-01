extends CanvasLayer

func _ready() -> void:
	if not FeatureManager.is_active("ads"):
		queue_free()
		return
	FeatureManager.feature_removed.connect(_on_feature_removed)

func _on_feature_removed(feature_name: String) -> void:
	if feature_name == "ads":
		var tween := create_tween()
		tween.tween_property($Root, "modulate:a", 0.0, 0.4)
		tween.tween_callback(queue_free)
