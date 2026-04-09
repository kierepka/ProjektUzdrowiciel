# CraftingUI.gd
# Crafting station interface — displays available recipes and triggers crafting.
extends Control

var _crafting_system: Node = null
var _player: Node = null


func initialize(crafting_system: Node, player: Node) -> void:
	_crafting_system = crafting_system
	_player = player
	_refresh_recipe_list()


func _refresh_recipe_list() -> void:
	var list := get_node_or_null("ScrollContainer/RecipeList") as VBoxContainer
	if list == null or _crafting_system == null:
		return
	for child in list.get_children():
		child.queue_free()

	var recipes: Array = _crafting_system.get_all_recipes()
	for recipe in recipes:
		var btn := Button.new()
		var can := _crafting_system.can_craft(recipe.get("id", ""), _player)
		btn.text = recipe.get("name", "?") + ("" if can else "  [missing ingredients]")
		btn.disabled = not can
		btn.pressed.connect(_on_recipe_selected.bind(recipe))
		list.add_child(btn)


func _on_recipe_selected(recipe: Dictionary) -> void:
	var desc_label := get_node_or_null("DetailPanel/DescriptionLabel") as Label
	if desc_label:
		desc_label.text = recipe.get("description", "")

	var craft_btn := get_node_or_null("CraftButton") as Button
	if craft_btn:
		# Reconnect to the selected recipe.
		if craft_btn.pressed.is_connected(_on_craft_pressed):
			craft_btn.pressed.disconnect(_on_craft_pressed)
		craft_btn.pressed.connect(_on_craft_pressed.bind(recipe.get("id", "")))


func _on_craft_pressed(recipe_id: String) -> void:
	if _crafting_system == null or _player == null:
		return
	var result: Dictionary = _crafting_system.craft(recipe_id, _player)
	if result.is_empty():
		_show_feedback("Could not craft — check your ingredients.")
	else:
		_show_feedback("Crafted: " + result.get("result_item", "?"))
	_refresh_recipe_list()


func _show_feedback(message: String) -> void:
	var label := get_node_or_null("FeedbackLabel") as Label
	if label:
		label.text = message
