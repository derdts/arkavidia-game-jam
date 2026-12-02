extends Node2D

func _ready() -> void:
	FeatureManager.feature_removed.connect(_on_feature_removed)

func _on_feature_removed(feature_name: String) -> void:
	print("dicabut: ", feature_name)
