extends Node2D

const Frames = preload("res://fighters/irwin/pixel_frames.gd")
var fighter: CharacterBody2D
var elapsed: float = 0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func animation_sample() -> Dictionary:
	var family = "idle"
	var index = int(elapsed*8)%8
	if fighter.health <= 0 or fighter.action_state in [&"knockdown",&"disabled"]:
		family = "knockdown"
	elif fighter.stun_remaining > 0:
		family = "hurt"
		# Damage restarts hitstun at 0.25s; hitstop holds its initial impact frame.
		index = clampi(int((1-fighter.stun_remaining/0.25)*8),0,7)
	elif fighter.grabbed_by != null:
		family = "hurt"
		index = 3
	elif fighter.throw_pose_remaining > 0 and (fighter.combat.phase == &"idle" or fighter.combat.move.get("effect","") == "grab"):
		family = "throw"
		index = mini(7,int((1-fighter.throw_pose_remaining/0.28)*8))
	elif not fighter.combat.move.is_empty() and fighter.combat.phase != &"idle":
		family = Frames.family_for(fighter.combat.move)
		var move = fighter.combat.move
		match fighter.combat.phase:
			&"startup": index = mini(2,int((1-fighter.combat.remaining/move.startup)*3))
			&"active": index = 3+mini(1,int((1-fighter.combat.remaining/move.active)*2))
			&"recovery": index = 5+mini(2,int((1-fighter.combat.remaining/move.recovery)*3))
	elif fighter.defense_flash_remaining > 0:
		family = "parry" if fighter.last_defense_result == &"parried" else ("armor" if fighter.last_defense_result == &"armored" else "guard")
	elif fighter.grab != null and fighter.grab.target != null:
		family = "grab"
		index = 4
	elif fighter.action_state == &"crouch": family = "crouch"
	elif not fighter.grounded or fighter.action_state in [&"jump",&"super_jump"]: family = "jump"
	elif fighter.action_state in [&"dash",&"super_dash",&"super_slide"]: family = "dash" if fighter.action_state != &"super_slide" else "sweep"
	elif fighter.action_state == &"walk":
		family = "walk"
		index = int(elapsed*12)%8
	return {"family":family,"frame":index,"texture":Frames.frame(family,index)}

func _draw() -> void:
	if fighter == null: return
	var sample = animation_sample()
	if fighter.grounded:
		draw_rect(Rect2(-40,-2,80,6),Color(0.02,0.05,0.08,0.65))
		draw_rect(Rect2(-48,0,96,2),Color(0.02,0.05,0.08,0.65))
	draw_set_transform(Vector2.ZERO,0,Vector2(fighter.facing,1))
	var destination = Rect2(-96,-188,192,192)
	if sample.family == "knockdown": destination = Rect2(-96,-142,192,192)
	var tint = Color("ffb79b") if fighter.stun_remaining > 0 else Color.WHITE
	draw_texture_rect(sample.texture,destination,false,tint)
	draw_set_transform(Vector2.ZERO)
	if fighter.hitstop_remaining > 0 and sample.family == "hurt":
		var point = Vector2(35*fighter.facing,-100)
		for offset in [Vector2(-12,0),Vector2(12,0),Vector2(0,-12),Vector2(0,12)]: draw_rect(Rect2(point+offset,Vector2(8,4)),Color("ecc175"))
	if fighter.defense_flash_remaining > 0:
		var color = Color("99ecf2") if fighter.last_defense_result == &"parried" else Color("6c94d9")
		for i in range(6): draw_rect(Rect2(Vector2((45+i%2*5)*fighter.facing,-125+i*12),Vector2(4,8)),color)
	if fighter.combat.armor_hits > 0:
		for i in range(8): draw_rect(Rect2(Vector2((-58 if i%2 == 0 else 58),-35-(i/2)*35),Vector2(4,10)),Color("59c7d8"))
