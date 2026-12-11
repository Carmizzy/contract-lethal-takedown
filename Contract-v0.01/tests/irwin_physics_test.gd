extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var world = Node2D.new()
	root.add_child(world)
	var floor_body = StaticBody2D.new()
	floor_body.position = Vector2(640,600)
	var floor_shape = CollisionShape2D.new()
	floor_shape.shape = RectangleShape2D.new()
	floor_shape.shape.size = Vector2(1280,20)
	floor_body.add_child(floor_shape)
	world.add_child(floor_body)
	var fighter_scene = load("res://fighters/irwin/irwin.tscn")
	var attacker = fighter_scene.instantiate()
	var target = fighter_scene.instantiate()
	attacker.position = Vector2(300,400)
	target.position = Vector2(355,400)
	world.add_child(attacker)
	world.add_child(target)
	for i in range(70):
		await physics_frame
	assert(attacker.is_on_floor() and target.is_on_floor())
	attacker.apply_command({"buttons":1,"direction":Vector2i.ZERO})
	for i in range(35):
		await physics_frame
	assert(target.health == 92)
	assert(attacker.combat.phase == &"idle")
	attacker.apply_command({"direction":Vector2i(0,-1)})
	for i in range(8):
		await physics_frame
	assert(not attacker.is_on_floor() and attacker.position.y < 580)
	attacker.apply_command({"direction":Vector2i.ZERO})
	for i in range(65):
		await physics_frame
	assert(attacker.is_on_floor())
	attacker.reset_fighter()
	target.reset_fighter()
	target.position = attacker.position+Vector2(50,0)
	await physics_frame
	assert(attacker.grab.attempt(target))
	target.apply_command({"buttons":16})
	assert(target.grabbed_by == null and attacker.grab.target == null)
	world.queue_free()
	await process_frame
	print("PASS: real floor collision, one Area2D melee hit, jump/landing and RT grab escape")
	quit(0)
