extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.flow.advance()
	scene.flow.finish_transition()
	scene._confirm()
	assert(scene.flow.state == scene.Flow.State.CHARACTER_SELECT and scene.character_ui.visible)
	var right = InputEventJoypadButton.new()
	right.button_index = JOY_BUTTON_DPAD_RIGHT
	right.pressed = true
	scene._input(right)
	assert(scene.flow.character_index == 1)
	scene._confirm()
	assert(scene.flow.state == scene.Flow.State.CHARACTER_NOTICE)
	assert(scene.flow.session.selected_character_id == &"")
	var back = InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_B
	back.pressed = true
	scene._input(back)
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = scene.character_ui.CENTERS[0]
	scene._input(click)
	assert(scene.flow.session.selected_character_id == &"irwin_steve")
	assert(scene.flow.state == scene.Flow.State.BOT_SELECT and scene.character_ui.selecting_bot)
	scene._input(click)
	assert(scene.flow.session.selected_bot_character_id == &"irwin_steve")
	assert(scene.flow.state == scene.Flow.State.STAGE_SELECT and scene.stage_ui.visible)
	scene._input(back)
	scene._input(back)
	scene._input(back)
	assert(scene.flow.state == scene.Flow.State.MAIN and not scene.character_ui.visible)
	print("PASS: Single-player selection UI, locked confirm, mouse Irwin selection, session and Xbox back")
	quit(0)
