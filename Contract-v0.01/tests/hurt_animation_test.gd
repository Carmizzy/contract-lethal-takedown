extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var victim = load("res://fighters/irwin/irwin.tscn").instantiate()
	var attacker = load("res://fighters/irwin/irwin.tscn").instantiate()
	root.add_child(victim)
	root.add_child(attacker)
	victim.set_physics_process(false)
	attacker.set_physics_process(false)
	victim.visual.elapsed = 0
	var hit = {"source":attacker,"damage":8,"level":"mid"}
	assert(victim.receive_hit(hit).result == &"hit")
	var impact = victim.visual.animation_sample()
	victim.simulate(0.075)
	var recoil = victim.visual.animation_sample()
	if impact.texture.get_image().get_data() == recoil.texture.get_image().get_data():
		printerr("FAIL: taking damage must animate from impact into a different recoil pose")
		victim.queue_free()
		attacker.queue_free()
		await process_frame
		quit(1)
		return
	assert(impact.family == "hurt" and recoil.family == "hurt")
	victim.simulate(0.15)
	var recover = victim.visual.animation_sample()
	assert(recover.family == "hurt")
	assert(recover.texture.get_image().get_data() != recoil.texture.get_image().get_data(), "Hit recovery needs a visibly different pose")
	# A successive damaging hit restarts the impact, independent of the idle clock.
	victim.visual.elapsed = 9.5
	assert(victim.receive_hit(hit).result == &"hit")
	assert(victim.visual.animation_sample().texture.get_image().get_data() == impact.texture.get_image().get_data())
	victim.simulate(0.26)
	assert(victim.visual.animation_sample().family == "idle")
	victim.reset_fighter()
	victim.apply_command({"direction":Vector2i.LEFT})
	victim.last_back_press = -10
	assert(victim.receive_hit(hit).result == &"blocked")
	assert(victim.visual.animation_sample().family == "guard")
	victim.reset_fighter()
	victim.receive_hit({"source":attacker,"damage":8,"level":"mid","knockdown":true})
	assert(victim.visual.animation_sample().family == "knockdown")
	victim.reset_fighter()
	assert(victim.visual.animation_sample().family == "idle")
	victim.receive_hit({"source":attacker,"damage":100,"level":"mid"})
	assert(victim.visual.animation_sample().family == "knockdown")
	victim.queue_free()
	attacker.queue_free()
	await process_frame
	print("PASS: damage animates impact/recoil/recovery, successive hits restart, block/KO/reset retain appropriate poses")
	quit(0)
