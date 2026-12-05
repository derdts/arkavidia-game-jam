extends Node2D

signal level_completed

@export var required_feature := "tutorial"

@onready var exit_area: Area2D = $Exit
@onready var exit_visual: ColorRect = $Exit/Visual
@onready var exit_label: Label = $Exit/Label

var _done := false


func _ready() -> void:
	exit_area.body_entered.connect(_on_exit_body_entered)
	FeatureManager.feature_removed.connect(_on_feature_removed)
	_refresh_exit()


func _on_feature_removed(_feature_name: String) -> void:
	_refresh_exit()


func _refresh_exit() -> void:
	var unlocked := not FeatureManager.is_active(required_feature)
	exit_visual.color = Color(0.2, 0.8, 0.3) if unlocked else Color(0.8, 0.2, 0.2)
	exit_label.text = "KELUAR" if unlocked else "TERKUNCI"


func _on_exit_body_entered(body: Node2D) -> void:
	if _done or not body.is_in_group("player"):
		return
	if FeatureManager.is_active(required_feature):
		exit_label.text = "Cabut fiturnya dulu!"
		await get_tree().create_timer(1.5).timeout
		if is_inside_tree():
			_refresh_exit()
		return
	_done = true
	level_completed.emit()
