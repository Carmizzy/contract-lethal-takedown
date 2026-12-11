extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.flow.advance()
	await create_timer(4.1).timeout
	assert(root.size == Vector2i(1000,800))
	assert(root.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP)
	var canvas_size = root.get_visible_rect().size
	assert(abs(canvas_size.x/canvas_size.y - 16.0/9.0) < 0.001)
	var mouse = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	mouse.position = Vector2(288,112)+Vector2(340,235)*1.5
	scene._input(mouse)
	assert(scene.flow.selected_index == 3 and scene.flow.state == scene.Flow.State.CONTROLS and scene.controls_ui.visible)
	await RenderingServer.frame_post_draw
	var result = root.get_texture().get_image().save_png("res://verification/resized.png")
	assert(result == OK)
	print("PASS: 1000x800 window, 16:9 canvas, pixel terminal mouse selected Controls; viewport=",canvas_size)
	quit(0)
