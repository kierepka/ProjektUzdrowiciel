# IntentionScreenUI.gd
# Displays daily intention selection at the start of each play session.
extends Control

signal intention_confirmed(intention: String)

var _intention_system: IntentionSystem = null
var _selected_intention: String = ""


func _ready() -> void:
	_intention_system = IntentionSystem.new()
	add_child(_intention_system)
	_populate_prompts()

	var confirm_btn := get_node_or_null("VBoxContainer/ConfirmButton") as Button
	if confirm_btn:
		confirm_btn.pressed.connect(_on_confirm_pressed)

	var custom_box := get_node_or_null("VBoxContainer/CustomIntentionBox") as LineEdit
	if custom_box:
		custom_box.text_submitted.connect(_on_custom_intention_submitted)


func _populate_prompts() -> void:
	var list := get_node_or_null("VBoxContainer/ScrollContainer/PromptList") as VBoxContainer
	if list == null:
		return
	var prompts: Array = _intention_system.get_intention_prompts()
	for prompt in prompts:
		var btn := Button.new()
		btn.text = prompt
		btn.pressed.connect(_on_prompt_selected.bind(prompt))
		list.add_child(btn)


func _on_prompt_selected(prompt: String) -> void:
	_selected_intention = prompt
	var preview := get_node_or_null("PreviewLabel") as Label
	if preview:
		preview.text = prompt


func _on_confirm_pressed() -> void:
	if _selected_intention.is_empty():
		return
	_intention_system.set_daily_intention(_selected_intention)
	intention_confirmed.emit(_selected_intention)


func _on_custom_intention_submitted(text: String) -> void:
	if not text.strip_edges().is_empty():
		_selected_intention = text.strip_edges()
		var preview := get_node_or_null("PreviewLabel") as Label
		if preview:
			preview.text = _selected_intention
