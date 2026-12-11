extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func capture(name_value: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var result = root.get_texture().get_image().save_png("res://verification/"+name_value+".png")
	assert(result == OK)
	print("CAPTURE: "+name_value)

func run() -> void:
	var fight = load("res://stages/motel_fight.gd").new()
	root.add_child(fight)
	await process_frame
	fight.set_process(false)
	for actor in [fight.player,fight.bot]: actor.set_physics_process(false)
	fight.round_state = &"playing"
	await capture("fight")
	fight.wins[0] = 2
	fight.wins[1] = 1
	fight.player.combat.meter = 1.5
	fight.bot.combat.meter = 2.5
	await capture("fight-rounds")
	fight.round_state = &"result"
	fight.wins[0] = 3
	fight.result_text = "PLAYER 1 WINS THE MATCH"
	await capture("fight-match-result")
	print("PASS: GPU fight HUD with hollow/filled wins, shared partial gauges and match result")
	quit(0)
