# RegionData.gd
# Resource defining a game region and its restoration state.
class_name RegionData
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var description: String = ""
@export var theme: String = ""  # e.g. "immunity", "breath", "nutrition"
@export var required_restoration: float = 1.0
@export var current_restoration: float = 0.0
