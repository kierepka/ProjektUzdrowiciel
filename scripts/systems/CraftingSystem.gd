# CraftingSystem.gd
# Manages crafting recipes loaded from data/recipes.json.
# Checks player inventory before crafting and removes ingredients upon success.
extends Node

var _recipes: Dictionary = {}  # recipe_id -> Dictionary


func _ready() -> void:
	_load_recipes()


func _load_recipes() -> void:
	var file := FileAccess.open("res://data/recipes.json", FileAccess.READ)
	if file == null:
		push_warning("CraftingSystem: could not open data/recipes.json")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	if parsed == null or not parsed is Dictionary:
		push_warning("CraftingSystem: failed to parse data/recipes.json")
		return

	for recipe in parsed.get("recipes", []):
		if recipe is Dictionary and recipe.has("id"):
			_recipes[recipe["id"]] = recipe


# Returns true when the player has all required ingredients for a recipe.
func can_craft(recipe_id: String, player: Node) -> bool:
	if not _recipes.has(recipe_id):
		return false
	var recipe: Dictionary = _recipes[recipe_id]
	for ingredient in recipe.get("ingredients", []):
		var ing_id: String = ingredient.get("ingredient_id", "")
		var amount: int = ingredient.get("amount", 1)
		if not player.has_item(ing_id, amount):
			return false
	return true


# Removes ingredients from the player's inventory and returns a result Dictionary.
# Returns an empty Dictionary if crafting fails.
func craft(recipe_id: String, player: Node) -> Dictionary:
	if not can_craft(recipe_id, player):
		return {}
	var recipe: Dictionary = _recipes[recipe_id]
	for ingredient in recipe.get("ingredients", []):
		player.remove_item(ingredient.get("ingredient_id", ""), ingredient.get("amount", 1))
	var result_item: String = recipe.get("result_item", "")
	var result_amount: int = recipe.get("result_amount", 1)
	player.add_item(result_item, result_amount)
	return {
		"result_item": result_item,
		"result_amount": result_amount,
		"recipe": recipe
	}


func get_all_recipes() -> Array:
	return _recipes.values()


# Returns only the recipes the player currently has ingredients for.
func get_recipes_available_for(player: Node) -> Array:
	var available: Array = []
	for recipe_id in _recipes:
		if can_craft(recipe_id, player):
			available.append(_recipes[recipe_id])
	return available
