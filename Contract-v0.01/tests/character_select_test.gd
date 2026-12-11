extends SceneTree

func _initialize() -> void:
	var flow = load("res://scripts/menu_flow.gd").new()
	flow.advance()
	flow.finish_transition()
	flow.select_current()
	if not flow.has_method("confirm_character"):
		printerr("FAIL: Character Select flow is missing")
		flow.free()
		quit(1)
		return
	assert(flow.state == flow.State.CHARACTER_SELECT)
	flow.navigate_character(Vector2i(1,0))
	assert(flow.character_index == 1)
	flow.confirm_character()
	assert(flow.session.selected_character_id == &"")
	flow.dismiss()
	flow.navigate_character(Vector2i(-1,0))
	flow.confirm_character()
	assert(flow.session.selected_character_id == &"irwin_steve")
	assert(flow.state == flow.State.BOT_SELECT)
	flow.back()
	flow.back()
	assert(flow.state == flow.State.MAIN and flow.selected_index == 0)
	flow.free()
	print("PASS: selection, locked slots, Irwin session identity and back")
	quit(0)
