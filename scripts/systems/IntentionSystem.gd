# IntentionSystem.gd
# Manages the player's daily intention — a short phrase they choose at the start
# of each session to focus their in-game actions and real-world mindset.
# The intention and its date are persisted via ConfigFile.
extends Node

signal intention_set(intention: String)

const SAVE_PATH := "user://intention.cfg"

var _config: ConfigFile


func _ready() -> void:
	_config = ConfigFile.new()
	_config.load(SAVE_PATH)  # Silently fails if file does not yet exist.


func set_daily_intention(intention: String) -> void:
	_config.set_value("intention", "text", intention)
	_config.set_value("intention", "date", _today_string())
	_config.save(SAVE_PATH)
	intention_set.emit(intention)


func get_daily_intention() -> String:
	return _config.get_value("intention", "text", "")


func has_set_intention_today() -> bool:
	var saved_date: String = _config.get_value("intention", "date", "")
	return saved_date == _today_string()


func get_intention_prompts() -> Array:
	return [
		"Today I will move my body with care.",
		"I will drink enough water and rest when tired.",
		"I choose to bring calm attention to what I eat today.",
		"I will take three slow breaths before reacting to stress.",
		"I will spend time in nature today, however briefly.",
		"I will prioritise sleep and honour my body's need to restore.",
		"I will notice one small thing that supports my wellbeing today.",
		"I bring curiosity and patience to my health today.",
		"I will prepare one nourishing meal with intention.",
		"I will ask for help or connection when I need it today."
	]


func _today_string() -> String:
	var t := Time.get_datetime_dict_from_system()
	return "%04d-%02d-%02d" % [t.get("year", 0), t.get("month", 0), t.get("day", 0)]
