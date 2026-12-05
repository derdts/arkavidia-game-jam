extends Node

const LEVELS := [
	"res://scenes/ui/TitleScreen.tscn",
	"res://scenes/levels/Level1_Ads.tscn",
	"res://scenes/levels/Level2_Tutorial.tscn",
	"res://scenes/levels/Level3_Lootbox.tscn",
	"res://scenes/levels/Boss.tscn",
	"res://scenes/ui/Ending.tscn",
]

const LEVEL_FEATURE := {
	"res://scenes/levels/Level1_Ads.tscn": "ads",
	"res://scenes/levels/Level2_Tutorial.tscn": "tutorial",
	"res://scenes/levels/Level3_Lootbox.tscn": "lootbox",
}

var _index := 0

func _ready() -> void:
	while get_tree().current_scene == null:
		await get_tree().process_frame
	_hook_current_scene()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		restart_level()

func start_game() -> void:
	FeatureManager.reset_all()
	_go_to(1)

func next_level() -> void:
	_go_to(_index + 1)

func restart_level() -> void:
	var scene := get_tree().current_scene
	if scene == null or _index == 0:
		return
	var feature: String = LEVEL_FEATURE.get(scene.scene_file_path, "")
	if feature != "":
		FeatureManager.restore(feature)
	_swap(get_tree().reload_current_scene)

func _go_to(i: int) -> void:
	while i < LEVELS.size() and not ResourceLoader.exists(LEVELS[i]):
		i += 1
	if i >= LEVELS.size():
		if ResourceLoader.exists(LEVELS[0]):
			i = 0
		else:
			print("GameFlow: tidak ada level berikutnya")
			return
	_swap(get_tree().change_scene_to_file.bind(LEVELS[i]))

func _swap(action: Callable) -> void:
	var old := get_tree().current_scene
	var old_id := old.get_instance_id() if old != null else 0
	action.call_deferred()
	while true:
		await get_tree().process_frame
		var now := get_tree().current_scene
		if now != null and now.get_instance_id() != old_id:
			break
	_hook_current_scene()

func _hook_current_scene() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	_index = maxi(LEVELS.find(scene.scene_file_path), 0)
	if scene.has_signal("level_completed"):
		scene.connect("level_completed", next_level, CONNECT_ONE_SHOT)
	if scene.has_signal("start_requested"):
		scene.connect("start_requested", start_game, CONNECT_ONE_SHOT)
