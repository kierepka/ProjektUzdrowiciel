# NPC.gd
# Simple NPC that cycles through dialogue lines when interacted with.
extends CharacterBody2D

signal dialogue_started(npc_name: String)
signal dialogue_ended(npc_name: String)

@export var npc_name: String = "Villager"
@export var dialogue_lines: Array = [
	"Hello, traveller. This region needs our care.",
	"Every small act of restoration brings us closer to health.",
	"Thank you for being here."
]

var current_dialogue_index: int = 0
var _is_in_dialogue: bool = false


# Call this from the player's interaction code (e.g. pressing an action key
# while overlapping the NPC's interaction area).
func interact() -> void:
	if not _is_in_dialogue:
		_is_in_dialogue = true
		current_dialogue_index = 0
		dialogue_started.emit(npc_name)

	if dialogue_lines.is_empty():
		_end_dialogue()
		return

	# End when all lines have been shown.
	if current_dialogue_index >= dialogue_lines.size():
		_end_dialogue()
		return

	# Advance after the caller has read the current line via get_current_line().
	current_dialogue_index += 1


func get_current_line() -> String:
	if dialogue_lines.is_empty() or current_dialogue_index >= dialogue_lines.size():
		return ""
	return dialogue_lines[current_dialogue_index]


func _end_dialogue() -> void:
	_is_in_dialogue = false
	current_dialogue_index = 0
	dialogue_ended.emit(npc_name)
