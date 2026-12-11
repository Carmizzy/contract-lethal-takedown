extends SceneTree

func _initialize() -> void:
	if not ResourceLoader.exists("res://fighters/irwin/irwin.tscn"):
		printerr("FAIL: reusable Irwin fighter is missing")
		quit(1)
		return
	call_deferred("run")

func run() -> void:
	var fighter = load("res://fighters/irwin/irwin.tscn").instantiate()
	root.add_child(fighter)
	fighter.set_physics_process(false)
	fighter.grounded = true
	fighter.apply_command({"direction":Vector2i(1,0)})
	fighter.simulate(0.1)
	assert(fighter.velocity.x > 0)
	fighter.apply_command({"direction":Vector2i(0,1)})
	fighter.simulate(0.1)
	assert(fighter.action_state == &"crouch")
	fighter.apply_command({"direction":Vector2i(0,-1)})
	assert(fighter.velocity.y < 0)
	fighter.grounded = false
	fighter.apply_command({"buttons":1,"direction":Vector2i.ZERO})
	assert(fighter.combat.move.name == "Jump Stab")
	assert(not fighter.combat.start_move(load("res://fighters/irwin/move_catalog.gd").resolve(2,Vector2i.ZERO,true,1,&"")))
	fighter.combat.tick(1)
	assert(fighter.combat.phase == &"idle")
	fighter.reset_fighter()
	fighter.apply_command({"movement":&"dash","direction":Vector2i(-1,0)})
	assert(fighter.action_state == &"dash" and fighter.velocity.x < 0)
	fighter.reset_fighter()
	fighter.apply_command({"movement":&"super_jump","direction":Vector2i(1,-1)})
	assert(fighter.action_state == &"super_jump" and fighter.velocity.y < -fighter.jump_speed)
	fighter.reset_fighter()
	fighter.apply_command({"movement":&"super_slide","direction":Vector2i(1,1)})
	assert(fighter.action_state == &"super_slide")
	fighter.reset_fighter()
	fighter.combat.meter = 0
	assert(not fighter.combat.start_move(load("res://fighters/irwin/move_catalog.gd").resolve(12,Vector2i.ZERO,false,1,&"special")))
	fighter.combat.meter = 3
	fighter.apply_command({"direction":Vector2i(-1,0)})
	var guarded = fighter.receive_hit({"damage":20,"level":"high","knockback":Vector2.ZERO})
	assert(guarded.result == &"combo_broken" and fighter.health == 100 and fighter.combat.meter == 2)
	fighter.clock += 0.5
	guarded = fighter.receive_hit({"damage":20,"level":"high","knockback":Vector2.ZERO})
	assert(guarded.result == &"blocked" and fighter.health == 100)
	fighter.apply_command({"direction":Vector2i.ZERO})
	fighter.combat.armor_hits = 1
	fighter.combat.armor_remaining = 1
	assert(fighter.receive_hit({"damage":10}).result == &"armored")
	assert(fighter.combat.armor_hits == 0)
	fighter.receive_hit({"damage":10,"knockdown":true})
	assert(fighter.health == 90 and fighter.action_state == &"knockdown")
	fighter.simulate(2)
	assert(fighter.action_state != &"knockdown")
	fighter.receive_hit({"damage":200})
	assert(fighter.health == 0 and fighter.action_state == &"disabled")
	fighter.apply_command({"buttons":1})
	assert(fighter.combat.phase == &"idle")
	fighter.reset_fighter()
	assert(fighter.health == 100 and fighter.combat.phase == &"idle")
	var catalog = load("res://fighters/irwin/move_catalog.gd")
	fighter.combat.meter = 3
	assert(fighter.combat.start_move(catalog.resolve(32,Vector2i.ZERO,false,1,&"")))
	assert(fighter.combat.meter == 1, "Armor spends the same resource as supers")
	fighter.combat.tick(1)
	assert(not fighter.combat.start_move(catalog.resolve(48,Vector2i.ZERO,false,1,&"")))
	fighter.combat.meter = 0
	assert(not fighter.combat.start_move(catalog.resolve(32,Vector2i.ZERO,false,1,&"")))
	fighter.combat.meter = 3
	assert(fighter.combat.start_move(catalog.resolve(48,Vector2i.ZERO,false,1,&"")))
	assert(fighter.combat.meter == 0, "Outback Fury consumes the shared gauge")
	# Isolate hit gain from the preceding armor effect and Fury projectiles.
	fighter.reset_fighter()
	fighter.combat.meter = 0
	fighter.receive_hit({"damage":1})
	assert(is_equal_approx(fighter.combat.meter,0.07))
	fighter.combat.gain_meter(100)
	assert(fighter.combat.meter == fighter.combat.MAX_METER)
	fighter.queue_free()
	await process_frame
	print("PASS: movement, air variants, attack lockout/recovery, defense/resource costs, armor, knockdown and reset")
	quit(0)
