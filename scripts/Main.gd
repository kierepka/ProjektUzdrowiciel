# Main.gd
# Root scene controller managing transitions between the three top-level screens:
# IntentionScreen -> RegionSelection -> World
extends Node

const INTENTION_SCREEN_SCENE := "res://scenes/UI/IntentionScreen.tscn"
const REGION_SELECTION_SCENE := "res://scenes/UI/RegionSelection.tscn"
const WORLD_SCENE             := "res://scenes/World.tscn"

var _intention_system: IntentionSystem
var _current_screen: Node = null


func _ready() -> void:
	_intention_system = IntentionSystem.new()
	add_child(_intention_system)

	if _intention_system.has_set_intention_today():
		show_region_selection()
	else:
		show_intention_screen()


func show_intention_screen() -> void:
	_switch_to_scene(INTENTION_SCREEN_SCENE, func(screen: Node) -> void:
		if screen.has_signal("intention_confirmed"):
			screen.intention_confirmed.connect(_on_intention_confirmed)
	)


func show_region_selection() -> void:
	_switch_to_scene(REGION_SELECTION_SCENE, func(screen: Node) -> void:
		if screen.has_signal("region_selected"):
			screen.region_selected.connect(_on_region_selected)
	)


func show_world(region_id: String) -> void:
	GameWorld.set_active_region(region_id)
	_switch_to_scene(WORLD_SCENE)


func _on_intention_confirmed(_intention: String) -> void:
	show_region_selection()


func _on_region_selected(region_id: String) -> void:
	show_world(region_id)


func _switch_to_scene(path: String, on_loaded: Callable = Callable()) -> void:
	if _current_screen != null:
		_current_screen.queue_free()
		_current_screen = null

	var packed: PackedScene = load(path)
	if packed == null:
		push_error("Main: could not load scene: " + path)
		return
	_current_screen = packed.instantiate()
	add_child(_current_screen)
	if on_loaded.is_valid():
		on_loaded.call(_current_screen)
