# IngredientData.gd
# Resource defining a single craftable or gatherable ingredient.
class_name IngredientData
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var description: String = ""
@export var category: String = ""  # e.g. "herb", "mineral", "food"
# Optional reference to a KnowledgeDB entry id for educational context.
@export var herb_reference: String = ""
