extends RefCounted

signal attack_active(definition: Dictionary)
signal attack_finished
var fighter: CharacterBody2D
var phase: StringName = &"idle"
var remaining: float = 0
var move: Dictionary = {}
const MAX_METER: float = 3
const START_METER: float = 1
var meter: float = START_METER
var combo_hits: int = 0
var combo_target_id: int = 0
var armor_hits: int = 0
var armor_remaining: float = 0
var contact: bool = false
var chain_count: int = 0
var queued_move: Dictionary = {}
var queue_remaining: float = 0
var activation_id: int = 0

func start_move(definition: Dictionary) -> bool:
	if definition.is_empty() or fighter.health <= 0 or fighter.stun_remaining > 0 or fighter.grabbed_by != null:
		return false
	if meter+0.000001 < definition.meter_cost:
		return false
	if phase != &"idle":
		if can_cancel_to(definition):
			fighter.deactivate_hitbox()
		else:
			queued_move = definition.duplicate(true)
			queue_remaining = 0.12
			return false
	else:
		chain_count = 0
	chain_count += 1
	contact = false
	queued_move = {}
	queue_remaining = 0
	meter = maxf(0,meter-definition.meter_cost)
	move = definition.duplicate(true)
	activation_id += 1
	move.activation_id = activation_id
	move.damage *= maxf(0.5,1.0-(chain_count-1)*0.1)
	phase = &"startup"
	remaining = move.startup
	fighter.action_state = move.animation
	return true

func tick(delta: float) -> void:
	armor_remaining = maxf(0,armor_remaining-delta)
	if armor_remaining == 0:
		armor_hits = 0
	var queue_at_start = queue_remaining
	queue_remaining = maxf(0,queue_remaining-delta)
	if queue_remaining == 0 and queue_at_start > 0 and remaining > delta:
		queued_move = {}
	var time_left = delta
	while phase != &"idle" and time_left > 0:
		if time_left < remaining:
			remaining -= time_left
			break
		time_left -= remaining
		match phase:
			&"startup":
				phase = &"active"
				remaining = move.active
				if move.effect == "armor":
					armor_hits = 1
					armor_remaining = 1.5
				attack_active.emit(move)
			&"active":
				phase = &"recovery"
				remaining = move.recovery
				fighter.deactivate_hitbox()
			&"recovery":
				phase = &"idle"
				move = {}
				remaining = 0
				attack_finished.emit()
				if not queued_move.is_empty() and queue_at_start >= delta-time_left:
					var buffered = queued_move.duplicate(true)
					queued_move = {}
					start_move(buffered)
				else:
					queued_move = {}

func interrupt() -> void:
	activation_id += 1
	phase = &"idle"
	move = {}
	remaining = 0
	armor_hits = 0
	armor_remaining = 0
	queued_move = {}
	queue_remaining = 0
	contact = false
	chain_count = 0
	break_hit_combo()
	fighter.deactivate_hitbox()
	attack_finished.emit()

func try_guard(hit: Dictionary) -> Dictionary:
	if hit.get("level","") == "unblockable":
		return {}
	if armor_hits > 0:
		armor_hits = 0
		armor_remaining = 0
		return {"result":&"armored"}
	var back_held = fighter.direction.x*fighter.facing < 0
	if phase != &"idle" or fighter.stun_remaining > 0 or fighter.grabbed_by != null:
		return {}
	if fighter.clock-fighter.last_parry_press <= 0.12:
		fighter.last_parry_press = -10
		gain_meter(0.1)
		return {"result":&"parried"}
	if not back_held:
		return {}
	var level = hit.get("level","high")
	var crouching = fighter.direction.y > 0
	if fighter.grounded and ((level == "low" and not crouching) or (level in ["high","air"] and crouching)):
		return {}
	if fighter.clock-fighter.last_back_press <= 0.12 and meter+0.000001 >= 1:
		meter = maxf(0,meter-1)
		fighter.last_back_press = -10
		return {"result":&"combo_broken"}
	gain_meter(0.025)
	return {"result":&"blocked"}

func gain_meter(amount: float) -> void:
	meter = clampf(meter+amount,0,MAX_METER)

func break_hit_combo() -> void:
	combo_hits = 0
	combo_target_id = 0

func reward_hit(target: Node2D, continues_combo: bool) -> void:
	if not continues_combo or combo_target_id != target.get_instance_id():
		combo_hits = 0
	combo_target_id = target.get_instance_id()
	gain_meter(0.1+combo_hits*0.01)
	combo_hits += 1

func can_cancel_to(definition: Dictionary) -> bool:
	return not move.is_empty() and contact and phase in [&"active",&"recovery"] and chain_count < 5 and definition.rank > move.rank

func notify_contact(result: Dictionary, originating_activation: int = -1) -> void:
	if originating_activation != -1 and originating_activation != activation_id:
		return
	if phase not in [&"active",&"recovery"]:
		return
	if result.get("result") in [&"hit",&"blocked",&"armored"]:
		contact = true
		fighter.hitstop_remaining = 0.045
		if not queued_move.is_empty() and queue_remaining > 0 and can_cancel_to(queued_move):
			var buffered = queued_move.duplicate(true)
			start_move(buffered)
