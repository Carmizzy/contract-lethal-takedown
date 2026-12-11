extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var fighter = load("res://fighters/irwin/irwin.tscn").instantiate()
	root.add_child(fighter)
	fighter.set_physics_process(false)
	var driver = fighter.input_driver
	var hit = {"damage":8,"level":"mid","knockback":Vector2.ZERO}
	fighter.combat.meter = 0
	driver.sample(Vector2i.LEFT,0,0.01)
	assert(fighter.receive_hit(hit).result == &"blocked", "No-button block must never parry")
	fighter.reset_fighter()
	fighter.combat.meter = 0
	driver.sample(Vector2i.ZERO,0,0.01,true)
	assert(fighter.receive_hit(hit).result == &"parried", "Fresh LB input opens Parry")
	assert(fighter.health == 100 and is_equal_approx(fighter.combat.meter,0.1))
	driver.sample(Vector2i.LEFT,0,0.01,true)
	assert(fighter.receive_hit(hit).result != &"parried", "Holding LB cannot parry a second hit")
	fighter.reset_fighter()
	driver.sample(Vector2i.ZERO,0,0.01,true)
	fighter.clock += 0.13
	driver.sample(Vector2i.ZERO,0,0.13,true)
	assert(fighter.receive_hit(hit).result == &"hit", "Held LB cannot reopen the expired window")
	fighter.reset_fighter()
	driver.sample(Vector2i.ZERO,0,0.01,true)
	assert(fighter.receive_hit(hit).result == &"parried")
	driver.sample(Vector2i.ZERO,0,0.01,false)
	driver.sample(Vector2i.ZERO,0,0.01,true)
	assert(fighter.receive_hit(hit).result == &"parried", "Release then press rearms Parry")
	fighter.reset_fighter()
	driver.sample(Vector2i.ZERO,0,0.01,true)
	assert(fighter.receive_hit({"damage":8,"level":"unblockable"}).result == &"hit")
	fighter.reset_fighter()
	driver.sample(Vector2i.ZERO,0,0.01,true)
	fighter.reset_fighter()
	assert(fighter.receive_hit(hit).result == &"hit", "Round reset clears a pending Parry")
	fighter.queue_free()
	await process_frame
	print("PASS: explicit LB/H press, no passive Parry, held/expired window, one hit per press, release rearm, unblockable hits and round reset")
	quit(0)
