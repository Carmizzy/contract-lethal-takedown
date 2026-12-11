extends SceneTree

const Frames = preload("res://fighters/irwin/pixel_frames.gd")
const Retro = preload("res://scripts/retro_theme.gd")

func _initialize() -> void:
	call_deferred("run")

func capture(name_value: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var size_name = "full" if root.size.x == 1280 else "resized"
	assert(root.get_texture().get_image().save_png("res://verification/retro-"+name_value+"-"+size_name+".png") == OK)

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	await capture("start")
	scene.flow.advance()
	scene.flow.finish_transition()
	await capture("main")
	scene._confirm()
	await capture("character")
	scene._confirm()
	await capture("bot")
	scene._confirm()
	await capture("stage")
	scene._confirm()
	var fight = scene.fight_ui
	fight.set_process(false)
	fight.start_round()
	fight.bot_driver.enabled = false
	for actor in [fight.player,fight.bot]:
		actor.set_physics_process(false)
		actor.input_driver.enabled = false
	await capture("fight")
	fight.player.position = Vector2(570,630)
	fight.bot.position = Vector2(800,630)
	fight.player.apply_command({"buttons":fight.player.Catalog.X,"direction":Vector2i.ZERO})
	fight.player.combat.tick(0.12)
	await capture("knife")
	fight.player.reset_fighter()
	fight.player.apply_command({"buttons":fight.player.Catalog.A,"direction":Vector2i.ZERO})
	fight.player.combat.tick(0.12)
	await capture("kick")
	fight.player.reset_fighter()
	fight.pause_round()
	await capture("pause")
	scene._open_controls()
	await capture("controls")
	scene.controls_ui.cancel()
	fight.resume_round()
	fight.round_state = &"result"
	fight.wins[0] = 3
	fight.result_text = "PLAYER 1 WINS THE MATCH"
	await capture("result")
	scene.queue_free()
	await process_frame
	# Native pixel frame sheet, without game UI or presentation transformations.
	var sheet = Image.create(96*8,96*6,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("172a3b"))
	var families = ["idle","walk","knife","kick","guard","didgeridoo"]
	for row in range(families.size()):
		for column in range(8):
			sheet.blend_rect(Frames.frame(families[row],column).get_image(),Rect2i(0,0,96,96),Vector2i(column*96,row*96))
	assert(sheet.save_png("res://verification/retro-animation-sheet.png") == OK)
	print("PASS: GPU pixel title, terminal, player/bot/stage selection, fight, knife, kick, pause, Controls, result and native animation sheet")
	quit(0)
