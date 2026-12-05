extends StaticBody2D

signal item_rolled(item_name: String, is_useful: bool)
signal wheel_jammed

const ITEMS := [
	{"name": "Topi Lucu", "weight": 30, "useful": false},
	{"name": "Emote Joget", "weight": 30, "useful": false},
	{"name": "Stiker Langka", "weight": 25, "useful": false},
	{"name": "Sepatu Pegas", "weight": 1, "useful": true},
]

@export var spin_duration := 1.2
@export var rigged := false
@export var loot_item_scene: PackedScene
@export var loot_offset := Vector2(100, 32)
@export var wheel_speed := 6.0

var _player_in_range := false
var _player_at_wheel := false
var _spinning := false
var _wheel_jammed := false
var _disabled := false
var _spin_count := 0

@onready var display: Label = $Display
@onready var prompt: Label = $Prompt
@onready var interact_area: Area2D = $InteractArea
@onready var tick_timer: Timer = $TickTimer
@onready var wheel: Node2D = $Wheel
@onready var wheel_prompt: Label = $WheelPrompt
@onready var wheel_area: Area2D = $WheelArea

func _ready() -> void:
	prompt.visible = false
	wheel_prompt.visible = false
	display.text = "?"
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)
	wheel_area.body_entered.connect(_on_wheel_body_entered)
	wheel_area.body_exited.connect(_on_wheel_body_exited)
	tick_timer.timeout.connect(_on_tick)
	FeatureManager.feature_removed.connect(_on_feature_removed)
	if not FeatureManager.is_active("lootbox"):
		_set_disabled()

func _process(delta: float) -> void:
	if not _wheel_jammed and not _disabled:
		wheel.rotation += wheel_speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		prompt.visible = not _spinning and not _disabled

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		prompt.visible = false

func _on_wheel_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_at_wheel = true
		wheel_prompt.visible = not _wheel_jammed and not _disabled

func _on_wheel_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_at_wheel = false
		wheel_prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if _disabled or not event.is_action_pressed("interact"):
		return
	if _player_at_wheel and not _wheel_jammed:
		_jam_wheel()
	elif _player_in_range and not _spinning:
		_spin()

func _jam_wheel() -> void:
	_wheel_jammed = true
	rigged = true
	wheel_prompt.visible = false
	var t := create_tween()
	t.tween_property(wheel, "scale", Vector2(1.25, 1.25), 0.08)
	t.tween_property(wheel, "scale", Vector2.ONE, 0.12)
	display.text = "RODA MACET!"
	prompt.text = "Putar lagi, sekarang pasti dapat!"
	wheel_jammed.emit()

func _spin() -> void:
	_spinning = true
	_spin_count += 1
	prompt.visible = false
	tick_timer.start()
	await get_tree().create_timer(spin_duration).timeout
	if not is_inside_tree():
		return
	tick_timer.stop()
	var result := _pick_item()
	display.text = result["name"]
	item_rolled.emit(result["name"], result["useful"])
	if result["useful"]:
		_spawn_loot()
		prompt.text = "Dapat! Ambil itemnya!"
	elif _wheel_jammed:
		prompt.text = "Tekan E untuk memutar"
	elif _spin_count >= 3:
		prompt.text = "Hmm, ada yang aneh dengan roda di kanan..."
	else:
		prompt.text = "Tekan E untuk memutar"
	_spinning = false
	prompt.visible = _player_in_range and not _disabled

func _spawn_loot() -> void:
	if loot_item_scene == null:
		return
	var item := loot_item_scene.instantiate()
	get_parent().add_child(item)
	item.global_position = global_position + loot_offset

func _on_tick() -> void:
	display.text = ITEMS.pick_random()["name"]

func _pick_item() -> Dictionary:
	if rigged:
		return ITEMS.filter(func(i): return i["useful"])[0]
	var total := 0
	for i in ITEMS:
		total += i["weight"]
	var roll := randi_range(1, total)
	var acc := 0
	for i in ITEMS:
		acc += i["weight"]
		if roll <= acc:
			return i
	return ITEMS[0]

func _on_feature_removed(feature_name: String) -> void:
	if feature_name == "lootbox":
		_set_disabled()

func _set_disabled() -> void:
	_disabled = true
	prompt.visible = false
	wheel_prompt.visible = false
	display.text = "DIHAPUS"
	modulate = Color(1, 1, 1, 0.55)
