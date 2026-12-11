extends SceneTree

func _initialize() -> void:
	if not ResourceLoader.exists("res://fighters/irwin/move_catalog.gd"):
		printerr("FAIL: Irwin move catalog is missing")
		quit(1)
		return
	var catalog = load("res://fighters/irwin/move_catalog.gd")
	var expected = ["Stab","Reaching Stab","Front Kick","Heavy Kick","Dingo Strike","Step Stab","Lunging Elbow","Leaping Knee","Running Heavy Kick","Tazmania Pounce","Short Stab","Elbow Strike","Back Kick","Front Stomp","Retreating Fang","Crouch Stab","Sweep Kick","Slide Stab","Ground Pound","Leg Breaker","Jump Stab","Air Elbow","Air Knee","Spinning Air Kick","Dingo Dive","Air Lunge Stab","Flying Kick","Heel Drop","Twisting Knee","Dingo Charge","Air Back Stab","Air Back Kick","Spinning Air Knife","Dingo Reel","Aerial Retreat"]
	var groups = [[Vector2i.ZERO,false],[Vector2i(1,0),false],[Vector2i(-1,0),false],[Vector2i(0,1),false],[Vector2i.ZERO,true],[Vector2i(1,0),true],[Vector2i(-1,0),true]]
	var buttons = [1,2,4,8,3]
	var index = 0
	for group in groups:
		for button in buttons:
			var move = catalog.resolve(button,group[0],group[1],1,&"")
			assert(move.name == expected[index])
			var mirrored = catalog.resolve(button,Vector2i(-group[0].x,group[0].y),group[1],-1,&"")
			assert(mirrored.id == move.id)
			index += 1
	for i in range(5):
		assert(catalog.resolve(buttons[i],Vector2i(1,0),false,1,&"special").name == ["Boomerang Knife","Dingo Rush","Outback Tackle","Bone Hunter","Digeri-BBQ"][i])
	assert(catalog.resolve(1,Vector2i.ZERO,false,1,&"command").name == "Dingo Feint")
	assert(catalog.resolve(2,Vector2i.ZERO,false,1,&"command").name == "Bush Escape")
	assert(catalog.resolve(12,Vector2i.ZERO,false,1,&"special").name == "Digeri-Doom")
	assert(catalog.resolve(48,Vector2i.ZERO,false,1,&"").name == "Outback Fury")
	assert(catalog.resolve(0,Vector2i.ZERO,false,1,&"").is_empty())
	var buffer = load("res://fighters/irwin/command_buffer.gd").new()
	buffer.push(Vector2i(0,1),0,0.0)
	buffer.push(Vector2i(1,1),0,0.1)
	buffer.push(Vector2i(1,0),1,0.2)
	buffer.push(Vector2i(1,0),2,0.21)
	assert(buffer.consume(0.23,1).is_empty())
	var command = buffer.consume(0.27,1)
	assert(command.buttons == 3 and command.sequence == &"special")
	assert(buffer.consume(0.28,1).is_empty())
	buffer.push(Vector2i(-1,0),1,0.4)
	assert(buffer.consume(1.0,-1).is_empty())
	print("PASS: 44 named attacks, mirrored variants, simultaneous buttons, sequences, expiry and single consumption")
	quit(0)
