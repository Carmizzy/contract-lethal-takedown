extends RefCounted
var selected_character_id: StringName = &""
var selected_bot_character_id: StringName = &""
var selected_stage_id: StringName = &""

func clear_selections() -> void:
	selected_character_id = &""
	selected_bot_character_id = &""
	selected_stage_id = &""
