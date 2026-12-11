extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.flow.advance()
	scene.flow.finish_transition()
	scene.flow.select_current()
	assert(root.size == Vector2i(1000,800))
	assert(root.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP)
	assert(root.get_visible_rect().size == Vector2(1280,720))
	var click = InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = scene.character_ui.CENTERS[3]
	scene._input(click)
	assert(scene.flow.character_index == 3 and scene.flow.state == scene.Flow.State.CHARACTER_NOTICE)
	scene.flow.dismiss()
	click.position = Vector2(1120,675)
	scene._input(click)
	assert(scene.flow.state == scene.Flow.State.MAIN)
	scene.flow.select_current()
	scene._confirm()
	scene._confirm()
	assert(scene.flow.state == scene.Flow.State.STAGE_SELECT)
	click.position = Vector2(50,365)
	scene._input(click)
	assert(scene.flow.state == scene.Flow.State.STAGE_NOTICE)
	scene.flow.dismiss()
	click.position = Vector2(1120,675)
	scene._input(click)
	assert(scene.flow.state == scene.Flow.State.BOT_SELECT)
	print("PASS: 1000x800 Character/Stage Select logical canvas, locked rectangle clicks and Back targets")
	quit(0)
