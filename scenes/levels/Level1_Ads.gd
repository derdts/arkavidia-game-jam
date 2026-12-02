extends Node2D

signal level_completed

@onready var exit_area: Area2D = $Exit

func _ready() -> void:
	if not FeatureManager.is_active("ads"):
		$Ads.queue_free()
	FeatureManager.feature_removed.connect(_on_feature_removed)
	exit_area.body_entered.connect(_on_exit_body_entered)

func _on_feature_removed(feature_name: String) -> void:
	if feature_name != "ads":
		return
	for ad in $Ads.get_children():
		var t := ad.create_tween()
		t.tween_property(ad, "modulate:a", 0.0, 0.3)
		t.tween_callback(ad.queue_free)

func _on_exit_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if FeatureManager.is_active("ads"):
		print("Cabut AD SERVER dulu!")
		return
	level_completed.emit()
