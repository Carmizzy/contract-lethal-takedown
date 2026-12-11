extends SceneTree

func _initialize() -> void:
	var script = load("res://scripts/menu_flow.gd")
	if script == null:
		quit(1)
		return
	var flow = script.new()
	assert(flow.state == flow.State.START)
	flow.advance()
	flow.advance()
	assert(flow.state == flow.State.TRANSITION)
	flow.finish_transition()
	assert(flow.state == flow.State.MAIN)
	flow.navigate(-1)
	assert(flow.selected_index == 5)
	flow.navigate(1)
	assert(flow.selected_index == 0)
	for i in range(1,5):
		flow.selected_index = i
		flow.select_current()
		assert(flow.state == (flow.State.CONTROLS if i == 3 else flow.State.COMING_SOON))
		flow.navigate(1)
		flow.back()
		assert(flow.state == flow.State.MAIN and flow.selected_index == i)
	var emitted = [false]
	flow.exit_requested.connect(func(): emitted[0] = true)
	flow.selected_index = 5
	flow.select_current()
	assert(emitted[0])
	flow.free()
	print("PASS: menu states, transition guard, wraparound, three placeholders, Controls and Exit")
	quit(0)
