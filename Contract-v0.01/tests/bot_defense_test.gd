extends SceneTree

const Bindings = preload("res://scripts/controller_bindings.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	Bindings.loaded = true
	Bindings.keyboard = Bindings.defaults_keys()
	Bindings.profiles = {}
	Bindings.register_keys()
	var fight = load("res://stages/motel_fight.gd").new()
	root.add_child(fight)
	await process_frame
	fight.set_process(false)
	for action in ["light","medium","kick","heavy"]:
		fight.restart_match()
		fight.start_round()
		fight.bot_driver.cooldown = 10
		fight.player.position = Vector2(600,630)
		fight.bot.position = Vector2(680,630)
		for frame in range(10): await physics_frame
		Input.action_press("contract_key_"+action)
		var move_name = ""
		for frame in range(40):
			await physics_frame
			if not fight.player.combat.move.is_empty(): move_name = fight.player.combat.move.name
		Input.action_release("contract_key_"+action)
		if move_name.is_empty() or fight.bot.health == 100:
			printerr("FAIL: ",action," must resolve an attack and hit the live bot before its defense reaction; move=",move_name," health=",fight.bot.health)
			fight.queue_free()
			await process_frame
			quit(1)
			return
	# Defense is still possible against a slower, visible attack.
	fight.player.input_driver.enabled = false
	fight.bot_driver.enabled = false
	for actor in [fight.player,fight.bot]:
		actor.reset_fighter()
		actor.set_physics_process(false)
	fight.player.position = Vector2(600,630)
	fight.bot.position = Vector2(680,630)
	fight.bot.facing = -1
	fight.bot_driver.reset()
	fight.bot_driver.cooldown = 10
	fight.bot_driver.enabled = true
	var slow = fight.player.Catalog.resolve(1,Vector2i.ZERO,false,1,&"")
	slow.startup = 0.3
	fight.player.combat.start_move(slow)
	fight.bot_driver._physics_process(0.01)
	assert(fight.bot.direction.x == 0, "No instant defense on the first visible startup")
	fight.player.combat.tick(0.31)
	fight.bot_driver._physics_process(0.3)
	assert(fight.bot.direction.x == 1, "Bot can guard after its reaction delay")
	fight.queue_free()
	await process_frame
	print("PASS: all four player attacks damage an enabled bot; delayed defense still guards slower attacks")
	quit(0)
