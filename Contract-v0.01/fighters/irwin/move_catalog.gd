extends RefCounted

const X = 1
const Y = 2
const A = 4
const B = 8
const RT = 16
const LT = 32
const BUTTONS = [X,Y,A,B,X|Y]
const GROUPS = {
	"neutral":["Stab","Reaching Stab","Front Kick","Heavy Kick","Dingo Strike"],
	"forward":["Step Stab","Lunging Elbow","Leaping Knee","Running Heavy Kick","Tazmania Pounce"],
	"back":["Short Stab","Elbow Strike","Back Kick","Front Stomp","Retreating Fang"],
	"down":["Crouch Stab","Sweep Kick","Slide Stab","Ground Pound","Leg Breaker"],
	"air":["Jump Stab","Air Elbow","Air Knee","Spinning Air Kick","Dingo Dive"],
	"air_forward":["Air Lunge Stab","Flying Kick","Heel Drop","Twisting Knee","Dingo Charge"],
	"air_back":["Air Back Stab","Air Back Kick","Spinning Air Knife","Dingo Reel","Aerial Retreat"]
}
const SPECIALS = ["Boomerang Knife","Dingo Rush","Outback Tackle","Bone Hunter","Digeri-BBQ"]

static func resolve(buttons: int, direction: Vector2i, airborne: bool, facing: int, sequence: StringName) -> Dictionary:
	if buttons == RT|LT:
		return definition("Outback Fury","build_up",4)
	if sequence == &"special" and buttons == A|B:
		return definition("Digeri-Doom","killer",4)
	if buttons == RT:
		return definition("Grab","grab",0)
	if buttons == LT:
		return definition("Super Armor","armor",0)
	var index = BUTTONS.find(buttons)
	if index < 0:
		return {}
	if sequence == &"special":
		return definition(SPECIALS[index],"special",index)
	if sequence == &"command" and index < 2:
		return definition(["Dingo Feint","Bush Escape"][index],"command",index)
	var horizontal = direction.x*facing
	var group = "air" if airborne else "neutral"
	if airborne:
		if horizontal != 0:
			group = "air_forward" if horizontal > 0 else "air_back"
	elif direction.y > 0:
		group = "down"
	elif horizontal != 0:
		group = "forward" if horizontal > 0 else "back"
	return definition(GROUPS[group][index],group,index)

static func definition(move_name: String, group: String, index: int) -> Dictionary:
	# All numeric values below are editable prototype balance values.
	var special = group in ["special","killer","build_up"]
	var effect = "melee"
	if move_name == "Boomerang Knife": effect = "returning_knife"
	elif move_name == "Bone Hunter": effect = "knives"
	elif move_name == "Digeri-BBQ": effect = "flame"
	elif move_name == "Digeri-Doom": effect = "soundwave"
	elif move_name == "Outback Fury": effect = "fury"
	elif move_name == "Outback Tackle": effect = "tackle"
	elif move_name == "Grab": effect = "grab"
	elif move_name == "Super Armor": effect = "armor"
	var movement = "none"
	if group == "forward" or move_name in ["Dingo Rush","Outback Tackle","Dingo Charge","Dingo Dive"]: movement = "lunge"
	if move_name in ["Bush Escape","Dingo Reel","Aerial Retreat"]: movement = "retreat"
	var startup_frames = 9 if special else 6
	var active_frames = 11 if special else 7
	var recovery_frames = 21 if special else 13
	return {
		"id":StringName(move_name.to_lower().replace(" ","_").replace("-","_")),
		"name":move_name,"group":group,
		"animation":StringName(move_name.to_lower().replace(" ","_")),
		"effect":effect,"movement":movement,
		"startup_frames":startup_frames,"active_frames":active_frames,"recovery_frames":recovery_frames,
		"startup":startup_frames/60.0,"active":active_frames/60.0,"recovery":recovery_frames/60.0,
		"damage":(18 if special else 8)+index*2,
		"rank":(5 if group in ["killer","build_up"] else (4 if special else [1,2,2,3,3][index])),
		"knockback":Vector2(190+index*25,-80-index*10),
		"meter_cost":3 if group in ["killer","build_up"] else (2 if effect == "armor" else 0),
		"hitbox_size":Vector2(82+index*8,52),"hitbox_offset":Vector2(52+index*4,-64),
		"knockdown":move_name in ["Sweep Kick","Leg Breaker","Ground Pound","Digeri-Doom","Outback Fury"],
		"level":"low" if group == "down" else ("air" if group.begins_with("air") else "mid")
	}
