# FeatureManager.gd
extends Node

signal feature_removed(feature_name: String)

var features := {
	"jump_dlc": true,   # true = fitur menyebalkan masih aktif
	"ads": true,
	"energy": true,
	"grind": true,
}

func is_active(feature_name: String) -> bool:
	return features.get(feature_name, false)

func remove_feature(feature_name: String) -> void:
	if features.get(feature_name, false):
		features[feature_name] = false
		feature_removed.emit(feature_name)
