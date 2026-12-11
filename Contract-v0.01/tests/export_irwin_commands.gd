extends SceneTree
func _initialize() -> void:
	var catalog = load("res://fighters/irwin/move_catalog.gd")
	var text = "# Irwin Steve — prototype command list\n\nDefault Xbox controls: X = knife/light; Y = reaching knife/medium; A = kick/medium; B = heavy kick; X+Y or RB = combined heavy; RT = grab; LT = armor. Keyboard combat equivalents: J/K/U/I/F/G. USB FightBox controls can be assigned under Options → Controls or F1; Grab and Armor accept digital buttons, including their simultaneous super input. Directions use facing-relative numpad notation: 4 back, 5 neutral, 6 forward, 2 down, 8 up.\n\nAll damage and timing values below are provisional and editable in move_catalog.gd. Timings are frames at 60 Hz. The live Motel stage is available for playtesting; ADV, final combo routes, and matchup balance remain provisional.\n\nMovement: 6/4 walk; 2 crouch; 8/7/9 jump; 66/44 dash; double tap with LT super-dash prototype shortcut; 2 > 8/7/9 super jump; 8 > 2 plus direction super slide. Combo Breaker pushes the attacker away. No double jump, team assists, or air dash is added by this step.\n\n| Input | Move | Damage | Guard | Startup / Active / Recovery | Cost |\n| --- | --- | --- | --- | --- | --- |\n"
	var buttons = [1,2,4,8,3]
	var labels = ["X","Y","A","B","X+Y"]
	var groups = [[Vector2i.ZERO,false,"5"],[Vector2i(1,0),false,"6"],[Vector2i(-1,0),false,"4"],[Vector2i(0,1),false,"2"],[Vector2i.ZERO,true,"j.5"],[Vector2i(1,0),true,"j.6"],[Vector2i(-1,0),true,"j.4"]]
	for group in groups:
		for i in range(5):
			text += row(group[2]+"+"+labels[i],catalog.resolve(buttons[i],group[0],group[1],1,&""))
	for i in range(5):
		text += row("236+"+labels[i],catalog.resolve(buttons[i],Vector2i(1,0),false,1,&"special"))
	for i in range(2):
		text += row("62+"+labels[i],catalog.resolve(buttons[i],Vector2i.ZERO,false,1,&"command"))
	text += row("236+A+B",catalog.resolve(12,Vector2i.ZERO,false,1,&"special"))
	text += row("RT+LT",catalog.resolve(48,Vector2i.ZERO,false,1,&""))
	text += "\nDefense: hold back to guard; down-back guards low and mid; back in air guards airborne. A fresh back input within 0.12 seconds automatically activates Combo Breaker if at least one meter is available, consumes one, stops the incoming attack, clears its active effects, and pushes the attacker away. Without sufficient meter this becomes an ordinary block. Separately, press LB (keyboard H) at an incoming hit to Parry: it restores 0.10, costs no meter, and requires a fresh press. LT Super Armor absorbs one hit, costs two meter, and expires after 1.5 seconds. RT+LT Outback Fury requires and spends three meter. Grabs are unblockable.\n\nMeter: maximum three units, one unit at the start of every match/rematch, carried independently between rounds. A damaging hit earns 0.10; each further hit before the victim recovers earns an additional 0.01 (0.11, 0.12, etc.). Blocks earn 0.025; successful Parries earn 0.10; taking damage earns 0.07. Blocked, Combo Breaker, armored, duplicate and self hits grant no attack-hit reward. All gains cap at three. The blue gauge has three equal unit sections with no numeric values.\n\nThrows: RT grabs an eligible target in front within 95 prototype units; RT while grabbed escapes; RT+4/6 Shoulder Throw; RT+2 Ground Pound; RT+8 Air Toss; airborne RT grabs eligible airborne targets.\n\nFluidity prototype: 45 ms simultaneous-button window, 400 ms motion history, 120 ms attack/jump buffering, 45 ms hitstop, hit/block-confirmed increasing-rank chains (light -> medium -> heavy -> special -> super), maximum five steps, and 10% damage scaling per chained step down to 50%. Whiff cancels are disabled. Original 96x96 pixel frames now animate live startup, contact and recovery, with movement, defense, hurt, throw and special-move pose families. Related attacks share families; the 44 moves do not each have a separately hand-drawn clip.\n"
	var file = FileAccess.open("res://fighters/irwin/COMMANDS.md",FileAccess.WRITE)
	file.store_string(text)
	file.close()
	print("PASS: exported Irwin command list from actual move data")
	quit(0)

func row(input: String, move: Dictionary) -> String:
	return "| %s | %s | %s | %s | %d / %d / %d | %s |\n" % [input,move.name,str(move.damage),move.level,move.startup_frames,move.active_frames,move.recovery_frames,"shared meter "+str(move.meter_cost)]


