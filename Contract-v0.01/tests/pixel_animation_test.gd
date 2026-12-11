extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var fighter = load("res://fighters/irwin/irwin.tscn").instantiate()
	root.add_child(fighter)
	fighter.set_physics_process(false)
	if not fighter.visual.has_method("animation_sample"):
		printerr("FAIL: attacks have no pixel pose animation; renderer only draws the stance")
		fighter.queue_free()
		await process_frame
		quit(1)
		return
	fighter.visual.elapsed = 0
	var rest = fighter.visual.animation_sample()
	var idle_pixels = rest.texture.get_image().get_data()
	fighter.apply_command({"buttons":fighter.Catalog.X,"direction":Vector2i.ZERO})
	fighter.combat.tick(0.05)
	var windup = fighter.visual.animation_sample()
	fighter.combat.tick(0.065)
	var strike = fighter.visual.animation_sample()
	assert(windup.frame != strike.frame)
	assert(strike.texture.get_image().get_data() != idle_pixels, "Live knife contact must visibly change the fighter")
	fighter.combat.tick(0.15)
	var recovery = fighter.visual.animation_sample()
	assert(recovery.frame != strike.frame)
	fighter.combat.tick(0.3)
	assert(fighter.visual.animation_sample().family == "idle")
	fighter.reset_fighter()
	fighter.apply_command({"buttons":fighter.Catalog.A,"direction":Vector2i.ZERO})
	fighter.combat.tick(0.12)
	var kick = fighter.visual.animation_sample()
	assert(kick.family != strike.family and kick.texture.get_image().get_data() != strike.texture.get_image().get_data(), "Kick must not reuse the knife pose")
	fighter.reset_fighter()
	fighter.apply_command({"buttons":fighter.Catalog.X,"direction":Vector2i.DOWN})
	fighter.combat.tick(0.12)
	var crouched = fighter.visual.animation_sample()
	assert(crouched.texture.get_image().get_data() != strike.texture.get_image().get_data(), "Crouching knife attack must keep its lowered posture")
	fighter.reset_fighter()
	fighter.grounded = false
	fighter.apply_command({"buttons":fighter.Catalog.X,"direction":Vector2i.ZERO})
	fighter.combat.tick(0.12)
	assert(fighter.visual.animation_sample().texture.get_image().get_data() != strike.texture.get_image().get_data(), "Air attack must tuck its legs")
	var enemy = load("res://fighters/irwin/irwin.tscn").instantiate()
	root.add_child(enemy)
	enemy.set_physics_process(false)
	fighter.reset_fighter()
	fighter.facing = 1
	fighter.apply_command({"direction":Vector2i.LEFT})
	fighter.last_back_press = -10
	fighter.receive_hit({"source":enemy,"damage":8,"level":"mid"})
	assert(fighter.visual.animation_sample().family == "guard", "A successful block has its own raised-arm pose")
	fighter.reset_fighter()
	fighter.receive_hit({"source":enemy,"damage":8,"level":"mid"})
	assert(fighter.visual.animation_sample().family == "hurt")
	for move_name in ["Boomerang Knife","Digeri-BBQ","Outback Fury","Heavy Kick"]:
		fighter.reset_fighter()
		fighter.combat.meter = 3
		fighter.combat.start_move(fighter.Catalog.definition(move_name,"special",0))
		fighter.combat.tick(0.16)
		var sample = fighter.visual.animation_sample()
		assert(sample.texture.get_image().get_data() != idle_pixels)
	fighter.reset_fighter()
	enemy.reset_fighter()
	enemy.position = Vector2(45,0)
	assert(fighter.grab.attempt(enemy))
	fighter.grab.throw_target(Vector2i.RIGHT)
	if fighter.visual.animation_sample().family != "throw":
		printerr("FAIL: a successful throw needs a release pose rather than returning to idle")
		fighter.queue_free()
		enemy.queue_free()
		await process_frame
		quit(1)
		return
	fighter.queue_free()
	enemy.queue_free()
	await process_frame
	print("PASS: real attacks change pixel poses through windup/contact/recovery; distinct kick, guard, hurt and special poses")
	quit(0)
