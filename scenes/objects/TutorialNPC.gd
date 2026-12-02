extends CharacterBody2D

signal trapped

enum State { FOLLOW, TRAPPED, GONE }

@export var below_threshold := 48.0
@export var gravity := 1200.0
@export var move_speed := 110.0
@export var follow_distance := 90.0
@export var jump_velocity := -420.0
@export var talk_interval := 3.0
@export var removes_tutorial_when_trapped := true
@export var lines: Array[String] = [
	"Halo! Aku akan mengajarimu cara bergerak!",
	"Tekan tombol kiri atau kanan untuk berjalan!",
	"Tekan tombol lompat untuk melompat! Luar biasa!",
	"Tahukah kamu? Lantai itu ada di bawah.",
	"Bagus sekali! Kamu masih hidup!",
	"Ingat: jangan jatuh ke lubang!",
]

var _state := State.FOLLOW
var _player: CharacterBody2D
var _last_dir := 1.0
var _line_index := 0

@onready var bubble = $SpeechBubble
@onready var talk_timer: Timer = $TalkTimer

func _ready() -> void:
	if not FeatureManager.is_active("tutorial"):
		queue_free()
		return
	talk_timer.wait_time = talk_interval
	talk_timer.timeout.connect(_on_talk_timer_timeout)
	talk_timer.start()
	FeatureManager.feature_removed.connect(_on_feature_removed)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	var dir := 0.0
	if _state == State.FOLLOW:
		if _player == null:
			_player = get_tree().get_first_node_in_group("player")
			if _player != null:
				add_collision_exception_with(_player)
		if _player != null:
			var dx := _player.global_position.x - global_position.x
			var dy := _player.global_position.y - global_position.y
			var player_is_below := dy > below_threshold
			if absf(dx) > follow_distance or player_is_below:
				dir = signf(dx) if absf(dx) > 4.0 else _last_dir
		if dir != 0.0:
			_last_dir = dir
		if is_on_wall() and is_on_floor():
			velocity.y = jump_velocity
	velocity.x = dir * move_speed
	move_and_slide()

func _on_talk_timer_timeout() -> void:
	if _state != State.FOLLOW or lines.is_empty():
		return
	bubble.say(lines[_line_index])
	_line_index = (_line_index + 1) % lines.size()

func trap() -> void:
	if _state != State.FOLLOW:
		return
	_state = State.TRAPPED
	talk_timer.stop()
	bubble.say("Mmmf! Tutorial... macet...", 2.0)
	trapped.emit()
	if removes_tutorial_when_trapped:
		FeatureManager.remove_feature("tutorial")

func _on_feature_removed(feature_name: String) -> void:
	if feature_name != "tutorial" or _state != State.FOLLOW:
		return
	_state = State.GONE
	talk_timer.stop()
	bubble.say("Oke... aku diam...", 1.0)
	var t := create_tween()
	t.tween_interval(1.0)
	t.tween_property(self, "modulate:a", 0.0, 0.4)
	t.tween_callback(queue_free)
