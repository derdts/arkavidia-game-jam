# FeatureManager.gd
extends Node

signal feature_removed(feature_name: String)

var features := {
	"ads": true,
	"tutorial": true,
	"lootbox": true,
}

func is_active(feature_name: String) -> bool:
	return features.get(feature_name, false)

func remove_feature(feature_name: String) -> void:
	if features.get(feature_name, false):
		features[feature_name] = false
		feature_removed.emit(feature_name)

func reset_all() -> void:
	for key in features.keys():
		features[key] = true

func restore(feature_name: String) -> void:
	if features.has(feature_name):
		features[feature_name] = true
