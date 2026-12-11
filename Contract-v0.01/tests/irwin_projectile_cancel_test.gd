extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var fighter_scene = load("res://fighters/irwin/irwin.tscn")
	var source = fighter_scene.instantiate()
	var target = fighter_scene.instantiate()
	root.add_child(source)
	root.add_child(target)
	source.set_physics_process(false)
	target.set_physics_process(false)
	var catalog = load("res://fighters/irwin/move_catalog.gd")
	source.combat.start_move(catalog.resolve(1,Vector2i.ZERO,false,1,&"special"))
	var old_move = source.combat.move.duplicate(true)
	source.combat.tick(1)
	source.combat.start_move(catalog.resolve(1,Vector2i.ZERO,false,1,&""))
	source.combat.tick(0.11)
	var projectile = load("res://fighters/irwin/projectile.gd").new()
	root.add_child(projectile)
	projectile.set_physics_process(false)
	projectile.configure(source,old_move,1)
	projectile.deliver(target)
	if source.combat.can_cancel_to(catalog.resolve(2,Vector2i.ZERO,false,1,&"")):
		printerr("FAIL: an old projectile confirmed an unrelated normal")
		quit(1)
		return
	assert(target.health < 100)
	projectile.queue_free()
	source.queue_free()
	target.queue_free()
	await process_frame
	print("PASS: old projectile damage cannot confirm/cancel a later attack")
	quit(0)
