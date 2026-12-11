extends SceneTree

func _initialize() -> void:
	var reducer = load("res://scripts/menu_input.gd").new()
	assert(reducer.stick_step(0.49,0.016) == 0)
	assert(reducer.stick_step(1.0,0.016) == 1)
	assert(reducer.stick_step(1.0,0.2) == 0)
	assert(reducer.stick_step(1.0,0.16) == 1)
	assert(reducer.stick_step(1.0,0.12) == 1)
	assert(reducer.stick_step(0,0.016) == 0)
	assert(reducer.stick_step(-1,0.016) == -1)
	var noise = load("res://scripts/menu_input.gd").new()
	var steps = 0
	for axis in [0.51,0.49,0.51,0.49,0.51,0.49]:
		steps += noise.stick_step(axis,0.016)
	if steps != 1:
		printerr("FAIL: boundary noise bypassed stick repeat delay: ",steps)
		quit(1)
		return
	reducer.reset()
	if reducer.stick_step(1.0,0.016) != 0:
		printerr("FAIL: held stick navigated immediately after modal dismissal")
		quit(1)
		return
	assert(reducer.stick_step(0,0.016) == 0)
	assert(reducer.stick_step(1.0,0.016) == 1)
	var flow = load("res://scripts/menu_flow.gd").new()
	flow.advance()
	flow.finish_transition()
	flow.navigate(2)
	flow.advance()
	assert(flow.state == flow.State.MAIN)
	flow.select_current()
	flow.advance()
	flow.navigate(1)
	assert(flow.state == flow.State.COMING_SOON and flow.selected_index == 2)
	flow.dismiss()
	assert(flow.state == flow.State.MAIN and flow.selected_index == 2)
	flow.free()
	print("PASS: stick hysteresis/deadzone/repeat/neutral rearm, Start ignored in menus, modal selection preserved")
	quit(0)
