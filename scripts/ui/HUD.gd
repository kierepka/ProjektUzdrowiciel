# HUD.gd
# Controls the in-game HUD overlay, displaying restoration progress and
# the player's current daily intention.
extends CanvasLayer


func _ready() -> void:
	GameWorld.restoration_updated.connect(_on_restoration_updated)
	_refresh_restoration_label()


func set_intention_label(intention: String) -> void:
	var label := get_node_or_null("IntentionLabel") as Label
	if label:
		label.text = "Intention: " + intention


func _on_restoration_updated(region_id: String, progress: float) -> void:
	if region_id == GameWorld.get_active_region():
		_refresh_restoration_label()


func _refresh_restoration_label() -> void:
	var active := GameWorld.get_active_region()
	if active.is_empty():
		return
	var progress := GameWorld.get_restoration_progress(active)
	var label := get_node_or_null("RestorationLabel") as Label
	if label:
		label.text = "Restoration: %d%%" % int(progress * 100.0)
	var bar := get_node_or_null("RestorationBar") as ProgressBar
	if bar:
		bar.value = progress * 100.0
