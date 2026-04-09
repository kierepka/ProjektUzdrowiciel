# RegionSelectionUI.gd
# Displays a list of available regions and emits a signal when the player
# chooses one to enter.
extends Control

signal region_selected(region_id: String)


func _ready() -> void:
	_populate_regions()


func _populate_regions() -> void:
	var list := get_node_or_null("ScrollContainer/RegionList") as VBoxContainer
	if list == null:
		return

	var file := FileAccess.open("res://data/regions.json", FileAccess.READ)
	if file == null:
		push_warning("RegionSelectionUI: could not open data/regions.json")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	if parsed == null or not parsed is Dictionary:
		return

	var regions: Array = parsed.get("regions", [])
	for region in regions:
		if not region is Dictionary:
			continue
		var region_id: String = region.get("id", "")
		var progress: float = GameWorld.get_restoration_progress(region_id)

		var btn := Button.new()
		btn.text = "%s  — %d%% restored" % [region.get("name", region_id), int(progress * 100.0)]
		btn.pressed.connect(_on_region_selected.bind(region_id))
		list.add_child(btn)


func _on_region_selected(region_id: String) -> void:
	region_selected.emit(region_id)
