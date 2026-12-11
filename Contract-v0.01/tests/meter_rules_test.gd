extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func near(actual: float, expected: float) -> void:
	assert(is_equal_approx(actual,expected), "Meter expected %s, got %s" % [expected,actual])

func run() -> void:
	var scene = load("res://fighters/irwin/irwin.tscn")
	var attacker = scene.instantiate()
	var defender = scene.instantiate()
	root.add_child(attacker)
	root.add_child(defender)
	for actor in [attacker,defender]: actor.set_physics_process(false)
	assert(attacker.combat.MAX_METER == 3 and attacker.combat.meter == 1)
	var catalog = load("res://fighters/irwin/move_catalog.gd")
	for item in [[catalog.resolve(32,Vector2i.ZERO,false,1,&""),2.0],[catalog.resolve(48,Vector2i.ZERO,false,1,&""),3.0]]:
		attacker.reset_fighter()
		attacker.combat.meter = item[1]-0.001
		assert(not attacker.combat.start_move(item[0]), "Cost must be available before activation")
		attacker.combat.meter = item[1]
		assert(attacker.combat.start_move(item[0]))
		near(attacker.combat.meter,0)
	attacker.reset_fighter()
	defender.reset_fighter()
	attacker.combat.meter = 0
	defender.combat.meter = 0
	for index in range(6):
		var before = attacker.combat.meter
		defender.receive_hit({"source":attacker,"damage":1,"knockback":Vector2.ZERO})
		near(attacker.combat.meter-before,0.1+index*0.01)
	near(attacker.combat.meter,0.75)
	near(defender.combat.meter,0.42)
	defender.simulate(1) # Recovery breaks the combo's increasing reward.
	defender.receive_hit({"source":attacker,"damage":1,"knockback":Vector2.ZERO})
	near(attacker.combat.meter,0.85)
	defender.reset_fighter()
	defender.combat.meter = 0
	defender.apply_command({"direction":Vector2i.LEFT})
	var hit = {"source":attacker,"damage":8,"level":"mid","knockback":Vector2.ZERO}
	var before = attacker.combat.meter
	assert(defender.receive_hit(hit).result == &"blocked", "Combo Breaker requires at least one meter")
	near(defender.combat.meter,0.025)
	defender.reset_fighter()
	defender.apply_command({"direction":Vector2i.LEFT})
	attacker.combat.start_move(catalog.resolve(1,Vector2i.ZERO,false,1,&""))
	attacker.combat.tick(0.1)
	assert(attacker.combat.phase == &"active")
	assert(defender.receive_hit(hit).result == &"combo_broken")
	near(defender.combat.meter,0)
	assert(attacker.combat.phase == &"idle" and attacker.combat.combo_hits == 0)
	near(attacker.combat.meter,before)
	defender.clock += 0.5
	assert(defender.receive_hit(hit).result == &"blocked")
	near(defender.combat.meter,0.025)
	defender.combat.armor_hits = 1
	assert(defender.receive_hit(hit).result == &"armored")
	near(defender.combat.meter,0.025)
	near(attacker.combat.meter,before)
	attacker.reset_fighter()
	defender.reset_fighter()
	attacker.combat.meter = 0
	defender.combat.meter = 0
	var move = catalog.resolve(1,Vector2i.ZERO,false,1,&"")
	attacker.hitbox.activate(move)
	attacker.hitbox.deliver(defender)
	attacker.hitbox.deliver(defender)
	near(attacker.combat.meter,0.1)
	near(defender.combat.meter,0.07)
	var projectile = load("res://fighters/irwin/projectile.gd").new()
	root.add_child(projectile)
	projectile.set_physics_process(false)
	projectile.configure(attacker,catalog.resolve(1,Vector2i.ZERO,false,1,&"special"),1)
	projectile.deliver(defender)
	projectile.deliver(defender)
	near(attacker.combat.meter,0.21)
	near(defender.combat.meter,0.14)
	attacker.combat.gain_meter(100)
	defender.combat.gain_meter(100)
	near(attacker.combat.meter,3)
	near(defender.combat.meter,3)
	attacker.reset_fighter()
	near(attacker.combat.meter,1)
	defender.reset_fighter()
	attacker.combat.meter = 0
	defender.combat.meter = 0
	assert(attacker.grab.attempt(defender))
	attacker.grab.throw_target(Vector2i.RIGHT)
	near(attacker.combat.meter,0.1)
	near(defender.combat.meter,0.07)
	projectile.queue_free()
	attacker.queue_free()
	defender.queue_free()
	await process_frame
	print("PASS: three-unit cap, one-unit start, Combo Breaker/armor/Fury costs, exact hit/combo/block/damage gains, combo recovery reset and melee/projectile duplicate guards")
	quit(0)
