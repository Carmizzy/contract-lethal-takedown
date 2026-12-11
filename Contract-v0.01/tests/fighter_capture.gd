extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var background = ColorRect.new()
	background.color = Color("071625")
	background.size = Vector2(1280,720)
	root.add_child(background)
	var font = SystemFont.new()
	font.font_names = PackedStringArray(["Consolas"])
	for i in range(3):
		var fighter = load("res://fighters/irwin/irwin.tscn").instantiate()
		root.add_child(fighter)
		fighter.set_physics_process(false)
		fighter.position = Vector2(230+i*410,580)
		if i == 2:
			fighter.position = Vector2(1260,490)
		fighter.scale = Vector2(2,2)
		fighter.action_state = [&"idle",&"crouch",&"knockdown"][i]
		var label = Label.new()
		label.position = Vector2(100+i*410,635)
		label.text = ["IRWIN / IDLE","CROUCH PREVIEW","KNOCKDOWN PREVIEW"][i]
		label.add_theme_font_override("font",font)
		label.add_theme_font_size_override("font_size",20)
		root.add_child(label)
	await create_timer(0.2).timeout
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://verification/irwin-poses.png") == OK)
	print("PASS: Irwin GPU stance/transformed pose capture")
	quit(0)
