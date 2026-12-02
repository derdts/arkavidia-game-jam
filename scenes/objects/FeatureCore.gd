extends StaticBody2D

signal destroyed(feature_name: String)

@export var feature_name := "ads"
@export var hits_required := 1
@export var label_text := "CORE"
@export var body_color := Color(0.85, 0.2, 0.2)
@export var bounce_velocity := -380.0

var _hits := 0
var _is_destroyed := false

@onready var body_rect: ColorRect = $Body
@onready var label: Label = $Label
@onready var stomp_zone: Area2D = $StompZone

func _ready() -> void:
	if not FeatureManager.is_active(feature_name):
		queue_free()
		return
	body_rect.color = body_color
	label.text = label_text
	stomp_zone.body_entered.connect(_on_stomp_zone_body_entered)

func _on_stomp_zone_body_entered(body: Node2D) -> void:
	if _is_destroyed or not body.is_in_group("player"):
		return
	if body.global_position.y < global_position.y:
		(body as CharacterBody2D).velocity.y = bounce_velocity
		take_hit()

func take_hit() -> void:
	if _is_destroyed:
		return
	_hits += 1
	var flash := create_tween()
	flash.tween_property(self, "modulate", Color(2, 2, 2), 0.05)
	flash.tween_property(self, "modulate", Color.WHITE, 0.1)
	if _hits >= hits_required:
		_destroy()

func _destroy() -> void:
	_is_destroyed = true
	FeatureManager.remove_feature(feature_name)
	destroyed.emit(feature_name)
	$CollisionShape2D.set_deferred("disabled", true)
	stomp_zone.set_deferred("monitoring", false)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.3, 1.3), 0.08)
	t.tween_property(self, "modulate:a", 0.0, 0.25)
	t.tween_callback(queue_free)
