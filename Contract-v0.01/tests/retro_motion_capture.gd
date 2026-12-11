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
	fight.start_round()
	fight.bot_driver.enabled = false
	fight.player.position = Vector2(540,630)
	fight.bot.position = Vector2(800,630)
	var directory = "res://verification/retro-motion"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var moves = ["light","kick","heavy","medium"]
	var visible_poses: Dictionary = {}
	for index in range(64):
		var section = int(index/16)
		if index%16 == 0: Input.action_press("contract_key_"+moves[section])
		if index%16 == 4: Input.action_release("contract_key_"+moves[section])
		for frame in range(4): await physics_frame
		await RenderingServer.frame_post_draw
		var sample = fight.player.visual.animation_sample()
		visible_poses[sample.family+":"+str(sample.frame)] = true
		assert(root.get_texture().get_image().save_png(directory+"/frame-%03d.png"%index) == OK)
	assert(visible_poses.size() > 10, "Actual sampled button input must animate in the live stage")
	fight.queue_free()
	await process_frame
	print("PASS: 64 GPU motion frames from live input polling, showing ",visible_poses.size()," distinct animation poses")
	quit(0)
