# EncyclopediaUI.gd
# Browser UI for the knowledge encyclopedia.
# DISCLAIMER: All content displayed is for educational purposes only and is
# NOT a substitute for professional medical advice.
extends Control

var _current_category: String = "herb"
var _entries: Array = []


func _ready() -> void:
	_load_category("herb")

	var herbs_btn := get_node_or_null("TabBar/HerbsBtn") as Button
	if herbs_btn:
		herbs_btn.pressed.connect(func() -> void: show_category("herb"))

	var nutrition_btn := get_node_or_null("TabBar/NutritionBtn") as Button
	if nutrition_btn:
		nutrition_btn.pressed.connect(func() -> void: show_category("nutrition"))

	var wellbeing_btn := get_node_or_null("TabBar/WellbeingBtn") as Button
	if wellbeing_btn:
		wellbeing_btn.pressed.connect(func() -> void: show_category("wellbeing"))

	var search_box := get_node_or_null("SearchBox") as LineEdit
	if search_box:
		search_box.text_changed.connect(func(text: String) -> void:
			if text.is_empty():
				_load_category(_current_category)
			else:
				search(text)
		)


func show_category(category: String) -> void:
	_current_category = category
	_load_category(category)


func _load_category(category: String) -> void:
	_entries = KnowledgeDB.get_all_entries_by_category(category)
	_populate_list()


func search(query: String) -> void:
	_entries = KnowledgeDB.search_entries(query)
	_populate_list()


func _populate_list() -> void:
	var list := get_node_or_null("ScrollContainer/EntryList") as VBoxContainer
	if list == null:
		return
	for child in list.get_children():
		child.queue_free()
	for entry in _entries:
		var btn := Button.new()
		btn.text = entry.get("name", entry.get("id", "?"))
		btn.pressed.connect(_on_entry_selected.bind(entry))
		list.add_child(btn)


func _on_entry_selected(entry: Dictionary) -> void:
	var title_label := get_node_or_null("DetailPanel/TitleLabel") as Label
	var desc_label  := get_node_or_null("DetailPanel/DescriptionLabel") as Label
	var note_label  := get_node_or_null("DetailPanel/NoteLabel") as Label
	if title_label:
		title_label.text = entry.get("name", "")
	if desc_label:
		desc_label.text = entry.get("description", "")
	if note_label:
		note_label.text = entry.get("educational_note", "")
