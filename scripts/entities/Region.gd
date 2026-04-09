# Region.gd
# Represents a game world region and synchronises its visual state with
# the community restoration progress tracked in GameWorld.
extends Node2D

signal player_entered(region_id: String)

@export var region_id: String = ""


func _ready() -> void:
	if region_id.is_empty():
		push_warning("Region: region_id is not set on %s" % name)
		return
	GameWorld.restoration_updated.connect(_on_restoration_updated)
	var initial_progress: float = GameWorld.get_restoration_progress(region_id)
	update_visuals(initial_progress)


# Called when any region's restoration changes; only react to our own.
func _on_restoration_updated(updated_region_id: String, progress: float) -> void:
	if updated_region_id == region_id:
		update_visuals(progress)


# Override or extend this in derived scenes to drive visual changes.
# progress is in the range 0.0 (fully depleted) to 1.0 (fully restored).
func update_visuals(progress: float) -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite:
		sprite.modulate = Color.WHITE.lerp(Color(0.2, 0.8, 0.3), progress)


# Call this when the player enters this region's area.
func notify_player_entered() -> void:
	GameWorld.set_active_region(region_id)
	player_entered.emit(region_id)
