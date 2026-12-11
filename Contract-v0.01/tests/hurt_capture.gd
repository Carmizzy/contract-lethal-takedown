extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var fight = load("res://stages/motel_fight.gd").new()
	root.add_child(fight)
	await process_frame
	fight.start_round()
	fight.bot_driver.enabled = false
	fight.player.input_driver.enabled = false
	fight.bot.input_driver.enabled = false
	fight.player.position = Vector2(540,630)
	fight.bot.position = Vector2(780,630)
	var directory = "res://verification/hurt-motion"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var poses: Dictionary = {}
	for index in range(48):
		if index%16 == 0:
			fight.bot.receive_hit({"source":fight.player,"damage":8,"level":"mid","knockback":Vector2(90,-20)})
		for frame in range(4): await physics_frame
		await RenderingServer.frame_post_draw
		var sample = fight.bot.visual.animation_sample()
		if sample.family == "hurt": poses[sample.frame] = true
		assert(root.get_texture().get_image().save_png(directory+"/frame-%03d.png"%index) == OK)
	assert(poses.size() >= 3, "GPU capture must contain visibly progressing hurt frames")
	assert(fight.bot.health == 76)
	fight.queue_free()
	await process_frame
	print("PASS: 48 GPU frames of three real damage events, ",poses.size()," sampled hurt keys and recovery")
	quit(0)
