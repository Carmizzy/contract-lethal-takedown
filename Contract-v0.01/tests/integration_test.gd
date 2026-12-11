extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	assert(not auto_accept_quit)
	assert(root.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP)
	var start_event = InputEventJoypadButton.new()
	start_event.button_index = JOY_BUTTON_START
	start_event.pressed = true
	scene._input(start_event)
	scene._input(start_event)
	assert(scene.flow.state == scene.Flow.State.TRANSITION)
	await create_timer(4.1).timeout
	assert(scene.flow.state == scene.Flow.State.MAIN)
	scene._input(start_event)
	assert(scene.flow.state == scene.Flow.State.MAIN)
	for i in range(1,5):
		var pointer = InputEventMouseButton.new()
		pointer.button_index = MOUSE_BUTTON_LEFT
		pointer.pressed = true
		pointer.position = Vector2(288,112)+Vector2(340,145+i*30)*1.5
		scene._input(pointer)
		assert(scene.flow.selected_index == i)
		if i == 3:
			assert(scene.flow.state == scene.Flow.State.CONTROLS and scene.controls_ui.visible)
		else:
			assert(scene.flow.state == scene.Flow.State.COMING_SOON)
			assert(scene.terminal.placeholder == scene.Flow.OPTIONS[i])
		var back = InputEventJoypadButton.new()
		back.pressed = true
		back.button_index = JOY_BUTTON_B
		scene._input(back)
		assert(scene.flow.state == scene.Flow.State.MAIN)
		assert(scene.flow.selected_index == i)
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	await process_frame
	var escape = InputEventKey.new()
	escape.pressed = true
	escape.keycode = KEY_ESCAPE
	scene._input(escape)
	assert(scene.flow.state == scene.Flow.State.MAIN)
	print("PASS: pixel terminal transition, Xbox Start/B events, 2D terminal mouse actions, modal dismissal, ignored close notification/Escape, keep aspect")
	quit(0)
