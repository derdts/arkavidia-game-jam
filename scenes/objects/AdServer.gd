extends Node2D

@export var popup_scene: PackedScene
@export var spawn_interval := 2.0
@export var max_ads := 6
@export var spawn_rect := Rect2(-300, -220, 600, 140)

@onready var spawn_timer: Timer = $SpawnTimer

func _ready() -> void:
	if not FeatureManager.is_active("ads"):
		queue_free()
		return
	spawn_timer.wait_time = spawn_interval
	spawn_timer.timeout.connect(_spawn_ad)
	spawn_timer.start()
	FeatureManager.feature_removed.connect(_on_feature_removed)

func _spawn_ad() -> void:
	if popup_scene == null:
		return
	if get_tree().get_nodes_in_group("popup_ad").size() >= max_ads:
		return
	var ad := popup_scene.instantiate()
	add_child(ad)
	ad.add_to_group("popup_ad")
	ad.position = Vector2(
		randf_range(spawn_rect.position.x, spawn_rect.end.x),
		randf_range(spawn_rect.position.y, spawn_rect.end.y)
	)

func _on_feature_removed(feature_name: String) -> void:
	if feature_name != "ads":
		return
	spawn_timer.stop()
	for ad in get_tree().get_nodes_in_group("popup_ad"):
		var t := ad.create_tween()
		t.tween_property(ad, "modulate:a", 0.0, 0.3)
		t.tween_callback(ad.queue_free)
