extends Node

const Catalog = preload("res://fighters/irwin/move_catalog.gd")
var fighter: CharacterBody2D
var target: CharacterBody2D
var enabled: bool = false
var cooldown: float = 0.6
var attack_index: int = 0
@export var defense_reaction_time: float = 0.18
var observed_attack_id: int = -1
var defense_remaining: float = 0

func _physics_process(delta: float) -> void:
	if not enabled or not is_instance_valid(target) or fighter.health <= 0 or target.health <= 0: return
	cooldown = maxf(0,cooldown-delta)
	var offset = target.global_position.x-fighter.global_position.x
	var toward = 1 if offset > 0 else -1
	var distance = abs(offset)
	# Observe startup, then react after a delay rather than reading the hit frame.
	if distance < 150 and target.combat.phase in [&"startup",&"active"]:
		if observed_attack_id != target.combat.activation_id:
			observed_attack_id = target.combat.activation_id
			defense_remaining = defense_reaction_time
		else:
			defense_remaining = maxf(0,defense_remaining-delta)
	else:
		observed_attack_id = -1
		defense_remaining = 0
	var command = {"direction":Vector2i(toward if distance > 85 else 0,0)}
	if fighter.grabbed_by != null:
		command.buttons = Catalog.RT
	elif distance < 150 and target.combat.phase == &"active" and defense_remaining == 0 and fighter.combat.phase == &"idle" and fighter.stun_remaining == 0:
		command.direction = Vector2i(-toward,1 if target.direction.y > 0 else 0)
	elif cooldown == 0 and fighter.combat.phase == &"idle" and fighter.stun_remaining == 0:
		if distance < 115:
			command.buttons = [Catalog.X,Catalog.Y,Catalog.A,Catalog.B][attack_index%4]
			attack_index += 1
			cooldown = 0.7
		elif distance > 300:
			command.buttons = Catalog.X
			command.sequence = &"special"
			cooldown = 1.6
	fighter.apply_command(command)

func reset() -> void:
	cooldown = 0.6
	attack_index = 0
	observed_attack_id = -1
	defense_remaining = 0
