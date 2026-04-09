# KnowledgeDB.gd
# Autoload singleton providing access to the herb, nutrition, and wellbeing encyclopedia.
#
# DISCLAIMER: All content served by this database is for educational purposes only.
# It is NOT intended as medical advice, diagnosis, or treatment guidance.
# Always consult a qualified healthcare provider for personal health decisions.
extends Node

# Flat dictionary: entry id -> Dictionary of entry data.
var _entries: Dictionary = {}


func _ready() -> void:
	_load_category("herb", "res://data/herbs.json", "herbs")
	_load_category("nutrition", "res://data/nutrition.json", "nutrition")
	_load_category("wellbeing", "res://data/wellbeing.json", "wellbeing")


func _load_category(category: String, path: String, root_key: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("KnowledgeDB: could not open %s" % path)
		return
	var json_text := file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(json_text)
	if parsed == null or not parsed is Dictionary:
		push_warning("KnowledgeDB: failed to parse %s" % path)
		return

	var items: Array = parsed.get(root_key, [])
	for item in items:
		if item is Dictionary and item.has("id"):
			item["category"] = category
			_entries[item["id"]] = item


# Returns the entry dictionary for the given id, or an empty Dictionary if not found.
func get_entry(id: String) -> Dictionary:
	return _entries.get(id, {})


# Returns all entries belonging to the given category ("herb", "nutrition", "wellbeing").
func get_all_entries_by_category(category: String) -> Array:
	var result: Array = []
	for entry in _entries.values():
		if entry.get("category", "") == category:
			result.append(entry)
	return result


# Returns entries whose name or description contains the query string (case-insensitive).
func search_entries(query: String) -> Array:
	var result: Array = []
	var lower_query := query.to_lower()
	for entry in _entries.values():
		var name_match: bool = entry.get("name", "").to_lower().contains(lower_query)
		var desc_match: bool = entry.get("description", "").to_lower().contains(lower_query)
		if name_match or desc_match:
			result.append(entry)
	return result
