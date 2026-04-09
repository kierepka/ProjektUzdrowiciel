# Player.gd
# Handles player movement, inventory management, and daily intentions.
extends CharacterBody2D

signal inventory_changed
signal intention_changed(new_intention: String)

@export var speed: float = 200.0

var inventory: Dictionary = {}        # item_id (String) -> count (int)
var current_intention: String = ""


func _physics_process(_delta: float) -> void:
	var direction := _get_input_direction()
	velocity = direction * speed
	move_and_slide()


func _get_input_direction() -> Vector2:
	return Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	).normalized()


# --- Inventory ---

func add_item(item_id: String, amount: int) -> void:
	inventory[item_id] = inventory.get(item_id, 0) + amount
	inventory_changed.emit()


func remove_item(item_id: String, amount: int) -> bool:
	if not has_item(item_id, amount):
		return false
	inventory[item_id] -= amount
	if inventory[item_id] <= 0:
		inventory.erase(item_id)
	inventory_changed.emit()
	return true


func has_item(item_id: String, amount: int) -> bool:
	return inventory.get(item_id, 0) >= amount


# --- Intention ---

func set_intention(intention: String) -> void:
	current_intention = intention
	intention_changed.emit(intention)
