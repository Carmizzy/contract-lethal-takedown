extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.flow.advance()
	scene.flow.finish_transition()
	scene.flow.selected_index = 3
	scene._confirm()
	await process_frame
	await RenderingServer.frame_post_draw
	assert(scene.controls_ui.visible)
	var size_name = "full" if root.size.x == 1280 else "resized"
	root.get_texture().get_image().save_png("res://verification/controls-"+size_name+".png")
	scene.controls_ui.selected = 9
	scene.controls_ui.start_listening()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://verification/controls-binding-"+size_name+".png")
	print("PASS: actual Controls screen and binding prompt GPU capture "+size_name)
	quit(0)
