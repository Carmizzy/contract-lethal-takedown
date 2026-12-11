extends RefCounted

var fighter: CharacterBody2D
var target: Node2D
var remaining: float = 0
const RANGE = 95.0

func attempt(candidate: Node2D) -> bool:
	if target != null or not is_instance_valid(candidate) or candidate.is_queued_for_deletion() or candidate == fighter:
		return false
	if not candidate.has_method("can_be_grabbed") or not candidate.can_be_grabbed(fighter,not fighter.grounded):
		return false
	var distance = candidate.global_position-fighter.global_position
	if distance.length() > RANGE or distance.x*fighter.facing < 0:
		return false
	if fighter.health <= 0 or fighter.stun_remaining > 0 or fighter.grabbed_by != null:
		return false
	target = candidate
	target.combat.interrupt()
	target.grabbed_by = fighter
	target.action_state = &"grabbed"
	target.velocity = Vector2.ZERO
	remaining = 0.75
	return true

func tick(delta: float) -> void:
	if target == null:
		return
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		target = null
		return
	remaining -= delta
	target.global_position = fighter.global_position+Vector2(48*fighter.facing,-10)
	if remaining <= 0:
		release()

func throw_target(direction: Vector2i) -> void:
	if not is_instance_valid(target):
		target = null
		return
	var victim = target
	var knockback = Vector2((direction.x if direction.x != 0 else fighter.facing)*320,-130)
	if direction.y < 0:
		knockback.y = -520
	elif direction.y > 0:
		knockback = Vector2(90*fighter.facing,280)
	release()
	victim.receive_hit({"source":fighter,"damage":16,"knockback":knockback,"knockdown":true,"level":"unblockable"})
	fighter.throw_pose_remaining = 0.28
	fighter.action_state = &"air_toss" if direction.y < 0 else (&"ground_pound" if direction.y > 0 else &"shoulder_throw")

func escape() -> void:
	if is_instance_valid(fighter.grabbed_by):
		var attacker = fighter.grabbed_by
		if attacker.grab != null:
			attacker.grab.release()
		fighter.velocity.x = -attacker.facing*100
		attacker.velocity.x = attacker.facing*-80

func release() -> void:
	if is_instance_valid(target):
		target.grabbed_by = null
		if target.health > 0:
			target.action_state = &"idle"
	target = null
	remaining = 0
