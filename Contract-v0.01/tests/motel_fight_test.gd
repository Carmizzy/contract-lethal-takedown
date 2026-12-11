extends SceneTree

func _initialize() -> void:
	if not ResourceLoader.exists("res://stages/motel_fight.gd"):
		printerr("FAIL: playable Motel stage is missing")
		quit(1)
		return
	call_deferred("run")

func run() -> void:
	var fight = load("res://stages/motel_fight.gd").new()
	root.add_child(fight)
	await process_frame
	fight.start_round()
	fight.player.input_driver.enabled = false
	for frame in range(340):
		await physics_frame
	assert(fight.player.is_on_floor() and fight.bot.is_on_floor())
	assert(fight.player.health < 100, "Bot must approach and actually damage the player")
	var escape = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	fight.hud._input(escape)
	var position_before = fight.bot.position
	var time_before = fight.remaining_time
	await create_timer(0.15,true).timeout
	assert(paused and fight.bot.position == position_before and fight.remaining_time == time_before)
	fight.hud._input(escape)
	assert(not paused)
	fight.bot_driver.enabled = false
	# Isolate the player's melee check from the bot's preceding hitstun/attack.
	fight.player.reset_fighter()
	fight.bot.reset_fighter()
	fight.player.facing = 1
	fight.bot.facing = -1
	fight.player.position = Vector2(600,630)
	fight.bot.position = Vector2(680,630)
	fight.bot.apply_command({"direction":Vector2i.ZERO})
	fight.player.apply_command({"direction":Vector2i.ZERO,"buttons":1})
	for frame in range(60): await physics_frame
	assert(fight.bot.health < 100, "Player attacks must damage the bot in the real stage")
	fight.player.position = Vector2(90,630)
	fight.bot.position = Vector2(1190,630)
	fight.player.apply_command({"direction":Vector2i.LEFT})
	fight.bot.apply_command({"direction":Vector2i.RIGHT})
	for frame in range(20): await physics_frame
	assert(fight.player.position.x >= 87 and fight.bot.position.x <= 1193)
	fight.bot.health = 0
	fight.wins[0] = 2
	await process_frame
	await process_frame # SceneTree emits process_frame before the stage's _process.
	assert(fight.round_state == &"round_end" and fight.wins[0] == 3)
	fight._process(2)
	assert(fight.round_state == &"result" and fight.result_text.contains("PLAYER 1"))
	var stage_back = [false]
	fight.stage_requested.connect(func(): stage_back[0] = true)
	var back = InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_B
	back.pressed = true
	fight.hud._input(back)
	assert(stage_back[0])
	fight.restart_match()
	assert(fight.player.health == 100 and fight.bot.health == 100)
	assert(fight.player.position.x < fight.bot.position.x and fight.remaining_time == 120)
	assert(fight.player.transients.is_empty() and fight.bot.transients.is_empty())
	fight.start_round()
	fight.remaining_time = 0
	await process_frame
	await process_frame
	assert(fight.round_state == &"round_end" and fight.result_text.contains("DRAW") and fight.wins == [0,0])
	fight.queue_free()
	await process_frame
	assert(not paused)
	print("PASS: Motel floor/boundaries, player/bot damage, Escape pause/resume, KO/B-back, rematch cleanup, timeout and safe teardown")
	quit(0)
