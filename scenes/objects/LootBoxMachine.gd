extends StaticBody2D

signal item_rolled(item_name: String, is_useful: bool)

const ITEMS := [
	{"name": "Topi Lucu", "weight": 30, "useful": false},
	{"name": "Emote Joget", "weight": 30, "useful": false},
	{"name": "Stiker Langka", "weight": 25, "useful": false},
	{"name": "Sepatu Pegas", "weight": 1, "useful": true},
]

@export var spin_duration := 1.2
@export var rigged := false

var _player_in_range := false
var _spinning := false
var _spin_count := 0

@onready var display: Label = $Display
@onready var prompt: Label = $Prompt
@onready var interact_area: Area2D = $InteractArea
@onready var tick_timer: Timer = $TickTimer

func _ready() -> void:
	prompt.visible = false
	display.text = "?"
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)
	tick_timer.timeout.connect(_on_tick)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		prompt.visible = not _spinning

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _player_in_range and not _spinning:
		_spin()

func _spin() -> void:
	_spinning = true
	_spin_count += 1
	prompt.visible = false
	tick_timer.start()
	await get_tree().create_timer(spin_duration).timeout
	tick_timer.stop()
	var result := _pick_item()
	display.text = result["name"]
	item_rolled.emit(result["name"], result["useful"])
	_spinning = false
	prompt.text = "Hmm, ada cara lain..." if _spin_count >= 3 else "Tekan E untuk memutar"
	prompt.visible = _player_in_range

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
