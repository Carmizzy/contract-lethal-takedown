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
	scene._confirm()
	assert(scene.flow.state == scene.Flow.State.BOT_SELECT)
	scene._confirm()
	assert(scene.flow.state == scene.Flow.State.STAGE_SELECT and scene.stage_ui.visible)
	assert(scene.stage_ui.slot_at(Vector2(50,195)) == 0)
	assert(scene.stage_ui.slot_at(Vector2(50,365)) == 1)
	assert(scene.stage_ui.slot_at(Vector2(50,348)) == -1)
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(50,365)
	scene._input(click)
	assert(scene.flow.state == scene.Flow.State.STAGE_NOTICE and scene.stage_ui.notice.contains("LOCKED"))
	scene._input(click)
	assert(scene.flow.state == scene.Flow.State.STAGE_SELECT)
	click.position = Vector2(50,195)
	scene._input(click)
	assert(scene.flow.state == scene.Flow.State.FIGHT and is_instance_valid(scene.fight_ui))
	assert(not scene.stage_ui.visible and not scene.character_ui.visible)
	assert(scene.flow.session.selected_stage_id == &"motel")
	assert(scene.fight_ui.player.position.x < scene.fight_ui.bot.position.x)
	scene.fight_ui.pause_round()
	assert(paused)
	scene.fight_ui.hud.selected = 2
	scene.fight_ui.hud.activate()
	await process_frame
	assert(not paused and scene.flow.state == scene.Flow.State.STAGE_SELECT and scene.stage_ui.visible)
	assert(get_nodes_in_group("fighters").is_empty())
	scene.flow.back()
	assert(scene.flow.state == scene.Flow.State.BOT_SELECT)
	print("PASS: stage mouse slots/locked notice, chosen session, real fight launch and paused return cleanup")
	quit(0)
