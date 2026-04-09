# RestorationMeter.gd
# Wraps restoration logic for a single region, providing threshold-based
# status labels and delegating persistence to the GameWorld singleton.
extends Node

@export var region_id: String = ""

const THRESHOLD_DEPLETED   := 0.2
const THRESHOLD_STRUGGLING := 0.5
const THRESHOLD_RECOVERING := 0.8


func _ready() -> void:
	if region_id.is_empty():
		push_warning("RestorationMeter: region_id is not set on %s" % name)


func add_progress(amount: float) -> void:
	GameWorld.contribute_to_restoration(region_id, amount)


func get_progress() -> float:
	return GameWorld.get_restoration_progress(region_id)


func is_complete() -> bool:
	return get_progress() >= 1.0


# Returns a human-readable status label based on the current progress value.
func get_status() -> String:
	var progress := get_progress()
	if progress < THRESHOLD_DEPLETED:
		return "depleted"
	elif progress < THRESHOLD_STRUGGLING:
		return "struggling"
	elif progress < THRESHOLD_RECOVERING:
		return "recovering"
	else:
		return "restored"
