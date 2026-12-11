extends SceneTree

const Bindings = preload("res://scripts/controller_bindings.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	print("DEVICES: ",Input.get_connected_joypads())
	for device in Input.get_connected_joypads():
		var axes: Array = []
		for index in range(JOY_AXIS_MAX): axes.append(Input.get_joy_axis(device,index))
		print("DEVICE: ",Input.get_joy_name(device)," GUID: ",Input.get_joy_guid(device)," AXES: ",axes)
	print("PROFILE: ",Bindings.snapshot())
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
		print("ATTACK: ",action," MOVE: ",move_name," PLAYER_HP: ",fight.player.health," BOT_HP: ",fight.bot.health," BOT_METER: ",fight.bot.combat.meter," BOT_DIRECTION: ",fight.bot.direction)
	fight.queue_free()
	await process_frame
	print("PASS: playtest diagnosis probe completed")
	quit(0)
