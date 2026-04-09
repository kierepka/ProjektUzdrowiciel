# RecipeData.gd
# Resource defining a single crafting recipe.
class_name RecipeData
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var description: String = ""
# Each element is a Dictionary with keys "ingredient_id" (String) and "amount" (int).
@export var ingredients: Array = []
@export var result_item: String = ""
@export var result_amount: int = 1
@export var crafting_time: float = 1.0
