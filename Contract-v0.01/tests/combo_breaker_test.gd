extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var fight = load("res://stages/motel_fight.gd").new()
	root.add_child(fight)
	await process_frame
	fight.set_process(false)
	fight.bot_driver.enabled = false
	for orientation in [1,-1]:
		for actor in [fight.player,fight.bot]:
			actor.reset_fighter()
			actor.input_driver.enabled = false
		fight.player.position = Vector2(600 if orientation == 1 else 680,630)
		fight.bot.position = Vector2(680 if orientation == 1 else 600,630)
		for frame in range(15): await physics_frame
		var attacker = fight.player
		var defender = fight.bot
		defender.apply_command({"direction":Vector2i(orientation,0)})
		attacker.combat.start_move(attacker.Catalog.resolve(1,Vector2i.ZERO,false,orientation,&""))
		attacker.combat.tick(0.1)
		attacker._spawn_effect(attacker.Catalog.resolve(1,Vector2i.ZERO,false,orientation,&"special"))
		assert(not attacker.transients.is_empty())
		var origin = attacker.position.x
		var health_before = attacker.health
		var meter_before = attacker.combat.meter
		var result = defender.receive_hit({"source":attacker,"damage":8,"level":"mid"})
		assert(result.result == &"combo_broken")
		assert(attacker.combat.phase == &"idle" and attacker.combat.queued_move.is_empty())
		assert(attacker.transients.is_empty(), "Break must clear outstanding attack effects")
		assert(attacker.velocity.x*orientation < 0, "Push must point away from the defender")
		assert(defender.health == 100 and defender.combat.meter == 0)
		attacker.apply_command({"direction":Vector2i(orientation,0)})
		for frame in range(8): await physics_frame
		assert((attacker.position.x-origin)*orientation < -20, "Real physics must preserve the push despite held movement")
		assert(attacker.health == health_before and attacker.combat.meter == meter_before, "Push must not award damage/meter")
	# Break at the left stage wall: movement must remain bounded.
	for actor in [fight.player,fight.bot]: actor.reset_fighter()
	fight.player.position = Vector2(100,630)
	fight.bot.position = Vector2(180,630)
	for frame in range(10): await physics_frame
	fight.bot.apply_command({"direction":Vector2i.RIGHT})
	fight.bot.receive_hit({"source":fight.player,"damage":8,"level":"mid"})
	for frame in range(20): await physics_frame
	assert(fight.player.position.x >= 87, "Combo Breaker must respect the stage wall")
	fight.queue_free()
	await process_frame
	print("PASS: Combo Breaker name/cost, interrupted attack, both push directions, real movement, no damage/refill and wall containment")
	quit(0)
