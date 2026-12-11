extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	await process_frame
	if "--alt-f4" in OS.get_cmdline_user_args():
		var event = InputEventKey.new()
		event.pressed = true
		event.keycode = KEY_F4
		event.alt_pressed = true
		root.tree_exiting.connect(func(): print("PASS: ignored window close then synthetic Alt+F4 quit"))
		scene._input(event)
	else:
		scene.flow.advance()
		scene.flow.finish_transition()
		scene.flow.selected_index = 5
		var event = InputEventJoypadButton.new()
		event.button_index = JOY_BUTTON_A
		event.pressed = true
		root.tree_exiting.connect(func(): print("PASS: ignored window close then Xbox A on Exit quit"))
		scene._input(event)
