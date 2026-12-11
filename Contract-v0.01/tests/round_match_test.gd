extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var fight = load("res://stages/motel_fight.gd").new()
	root.add_child(fight)
	await process_frame
	fight.set_process(false)
	assert(fight.wins == [0,0] and fight.wins_required == 3)
	assert(fight.player.combat.meter == 1 and fight.bot.combat.meter == 1)
	fight.player.combat.meter = 0.42
	fight.bot.combat.meter = 2.3
	fight.start_round()
	fight.bot.health = 0
	fight._process(0.01)
	assert(fight.wins == [1,0] and fight.round_state == &"round_end")
	fight._process(0.01)
	assert(fight.wins == [1,0], "A knockout must award exactly one win")
	fight.pause_round()
	assert(paused)
	fight.resume_round()
	assert(not paused and fight.round_state == &"round_end")
	fight._process(2)
	assert(fight.round_state == &"countdown" and fight.wins == [1,0])
	assert(fight.player.health == 100 and fight.bot.health == 100)
	assert(fight.player.position == fight.PLAYER_SPAWN and fight.bot.position == fight.BOT_SPAWN)
	assert(fight.remaining_time == 120 and fight.player.transients.is_empty())
	assert(is_equal_approx(fight.player.combat.meter,0.42) and is_equal_approx(fight.bot.combat.meter,2.3), "Each fighter carries its own meter between rounds")
	fight.start_round()
	fight.player.health = 0
	fight._process(0.01)
	assert(fight.wins == [1,1])
	fight._process(2)
	fight.start_round()
	fight.remaining_time = 0
	fight._process(0.01)
	assert(fight.wins == [1,1] and fight.result_text == "DRAW")
	fight._process(2)
	for index in range(2):
		fight.start_round()
		fight.bot.health = 0
		fight._process(0.01)
		fight._process(2)
	assert(fight.wins == [3,1] and fight.round_state == &"result")
	assert(fight.result_text == "PLAYER 1 WINS THE MATCH")
	assert(fight.player.health == 100 and fight.bot.health == 100)
	fight.restart_match()
	assert(fight.wins == [0,0] and fight.round_state == &"countdown")
	assert(fight.player.combat.meter == 1 and fight.bot.combat.meter == 1, "Rematch is a new match")
	for index in range(3):
		fight.start_round()
		fight.player.health = 0
		fight._process(0.01)
		fight._process(2)
	assert(fight.wins == [0,3] and fight.result_text == "BOT WINS THE MATCH")
	fight.restart_match()
	fight.start_round()
	fight.player.health = 50
	fight.bot.health = 25
	fight.remaining_time = 0
	fight._process(0.01)
	assert(fight.wins == [1,0], "Timeout awards the healthier fighter a round")
	fight._process(2)
	fight.start_round()
	fight.player.health = 0
	fight.bot.health = 0
	fight._process(0.01)
	assert(fight.wins == [1,0], "Double KO must not fill either circle")
	fight.queue_free()
	await process_frame
	print("PASS: first-to-three, both winners, one award per KO, automatic reset, intermission pause, timeout/double-KO draws and rematch score reset")
	quit(0)
