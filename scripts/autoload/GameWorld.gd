# GameWorld.gd
# Autoload singleton managing community restoration progress and active region state.
# Progress is persisted across sessions using a ConfigFile.
extends Node

signal restoration_updated(region_id: String, progress: float)
signal region_changed(region_id: String)

const SAVE_PATH := "user://game_world.cfg"

var _active_region: String = ""
var _restoration_progress: Dictionary = {}  # region_id -> float (0.0 – 1.0)

var _config: ConfigFile


func _ready() -> void:
	_config = ConfigFile.new()
	_load_progress()


# --- Restoration progress ---

func contribute_to_restoration(region_id: String, amount: float) -> void:
	var current: float = _restoration_progress.get(region_id, 0.0)
	var updated: float = clampf(current + amount, 0.0, 1.0)
	_restoration_progress[region_id] = updated
	_save_progress()
	restoration_updated.emit(region_id, updated)


func get_restoration_progress(region_id: String) -> float:
	return _restoration_progress.get(region_id, 0.0)


# --- Active region ---

func set_active_region(region_id: String) -> void:
	if _active_region != region_id:
		_active_region = region_id
		region_changed.emit(region_id)


func get_active_region() -> String:
	return _active_region


# --- Persistence ---

func _save_progress() -> void:
	for region_id in _restoration_progress:
		_config.set_value("restoration", region_id, _restoration_progress[region_id])
	_config.save(SAVE_PATH)


func _load_progress() -> void:
	var err := _config.load(SAVE_PATH)
	if err != OK:
		return
	if not _config.has_section("restoration"):
		return
	for region_id in _config.get_section_keys("restoration"):
		_restoration_progress[region_id] = _config.get_value("restoration", region_id, 0.0)
