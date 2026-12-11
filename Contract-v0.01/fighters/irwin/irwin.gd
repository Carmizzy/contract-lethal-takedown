extends CharacterBody2D

const Catalog = preload("res://fighters/irwin/move_catalog.gd")
const Combat = preload("res://fighters/irwin/combat_controller.gd")
const Visual = preload("res://fighters/irwin/fighter_visual.gd")
@export var walk_speed: float = 190
@export var acceleration: float = 1400
@export var gravity: float = 1250
@export var jump_speed: float = 490
@export var dash_speed: float = 460
@export var dash_duration: float = 0.2
@export var combo_breaker_push_speed: float = 420
@export var combo_breaker_push_duration: float = 0.28
var health: float = 100
var facing: int = 1
var direction = Vector2i.ZERO
var grounded: bool = true
var clock: float = 0
var last_back_press: float = -10
var last_parry_press: float = -10
var action_state: StringName = &"idle"
var movement_remaining: float = 0
var stun_remaining: float = 0
var grabbed_by: Node2D
var combat = Combat.new()
var visual: Node2D
var hitbox: Area2D
var grab: RefCounted
var transients: Array[Node] = []
var input_driver: Node
var jump_buffer_until: float = -1
var hitstop_remaining: float = 0
var opponent: Node2D
var last_damage_source_id: int = 0
var defense_flash_remaining: float = 0
var last_defense_result: StringName = &""
var throw_pose_remaining: float = 0

func _ready() -> void:
	combat.fighter = self
	combat.attack_active.connect(_activate_attack)
	combat.attack_finished.connect(_attack_finished)
	visual = Visual.new()
	visual.fighter = self
	add_child(visual)
	if ResourceLoader.exists("res://fighters/irwin/hitbox.gd"):
		hitbox = load("res://fighters/irwin/hitbox.gd").new()
		hitbox.fighter = self
		add_child(hitbox)
	if ResourceLoader.exists("res://fighters/irwin/grab_controller.gd"):
		grab = load("res://fighters/irwin/grab_controller.gd").new()
		grab.fighter = self
	if ResourceLoader.exists("res://fighters/irwin/fighter_input.gd"):
		input_driver = load("res://fighters/irwin/fighter_input.gd").new()
		input_driver.fighter = self
		add_child(input_driver)

func apply_command(command: Dictionary) -> void:
	if health <= 0:
		return
	if grabbed_by != null:
		if int(command.get("buttons",0)) & Catalog.RT and grab != null:
			grab.escape()
		return
	var previous = direction
	direction = command.get("direction",direction)
	if direction.x*facing < 0 and previous.x*facing >= 0:
		last_back_press = clock
	if stun_remaining > 0:
		return
	if command.get("parry",false) and combat.phase == &"idle":
		last_parry_press = clock
	if direction.y < 0 and previous.y >= 0 and command.get("movement",&"") != &"super_jump":
		jump_buffer_until = clock + 0.12
		if grounded and combat.phase == &"idle":
			_jump()
	if grab != null and grab.target != null and command.get("buttons",0) & Catalog.RT:
		grab.throw_target(direction)
		return
	var movement: StringName = command.get("movement",&"")
	if movement != &"" and combat.phase == &"idle":
		_start_movement(movement)
	if int(command.get("buttons",0)) != 0:
		var definition = Catalog.resolve(command.buttons,direction,not grounded,facing,command.get("sequence",&""))
		combat.start_move(definition)

func _start_movement(movement: StringName) -> void:
	if not grounded and movement != &"super_slide":
		return
	var horizontal = direction.x if direction.x != 0 else facing
	match movement:
		&"dash", &"super_dash", &"super_slide":
			action_state = movement
			movement_remaining = dash_duration*(1.5 if movement != &"dash" else 1.0)
			velocity.x = horizontal*dash_speed*(1.35 if movement == &"super_dash" else 1.0)
			if movement == &"super_slide" and not grounded:
				velocity.y = maxf(160,velocity.y)
		&"super_jump":
			action_state = movement
			velocity = Vector2(horizontal*walk_speed*1.5,-jump_speed*1.4)
			grounded = false

func simulate(delta: float) -> void:
	clock += delta
	defense_flash_remaining = maxf(0,defense_flash_remaining-delta)
	throw_pose_remaining = maxf(0,throw_pose_remaining-delta)
	combat.tick(delta)
	if grab != null:
		grab.tick(delta)
	if health <= 0:
		action_state = &"disabled"
		velocity.x = move_toward(velocity.x,0,acceleration*delta)
	elif grabbed_by != null:
		velocity = Vector2.ZERO
		action_state = &"grabbed"
	elif stun_remaining > 0:
		stun_remaining = maxf(0,stun_remaining-delta)
		if stun_remaining == 0:
			action_state = &"idle"
	elif movement_remaining > 0:
		movement_remaining = maxf(0,movement_remaining-delta)
		if movement_remaining == 0:
			action_state = &"idle"
	elif combat.phase == &"idle":
		velocity.x = move_toward(velocity.x,direction.x*walk_speed,acceleration*delta)
		if grounded:
			action_state = &"crouch" if direction.y > 0 else (&"walk" if direction.x != 0 else &"idle")
			if direction.y > 0:
				velocity.x = 0
			if jump_buffer_until >= clock:
				_jump()
		else:
			action_state = &"jump"
	if not grounded and grabbed_by == null:
		velocity.y += gravity*delta

func _physics_process(delta: float) -> void:
	if hitstop_remaining > 0:
		hitstop_remaining = maxf(0,hitstop_remaining-delta)
		return
	if is_instance_valid(opponent) and combat.phase == &"idle" and grabbed_by == null:
		var difference = opponent.global_position.x-global_position.x
		if abs(difference) > 1:
			facing = 1 if difference > 0 else -1
	grounded = is_on_floor()
	simulate(delta)
	if grabbed_by == null:
		move_and_slide()
	grounded = is_on_floor()

func receive_hit(hit: Dictionary) -> Dictionary:
	if health <= 0:
		return {"result":&"disabled"}
	var source = hit.get("source")
	if source == self:
		return {"result":&"self"}
	var guard_result = combat.try_guard(hit)
	if not guard_result.is_empty():
		defense_flash_remaining = 0.2
		last_defense_result = guard_result.result
		if is_instance_valid(source) and source.get("combat") != null:
			if guard_result.result == &"combo_broken":
				source.receive_combo_breaker(self)
			elif guard_result.result == &"parried":
				source.combat.interrupt()
			else:
				source.combat.break_hit_combo()
		return guard_result
	if is_instance_valid(source) and source.get("combat") != null:
		var continues_combo = stun_remaining > 0 and last_damage_source_id == source.get_instance_id()
		source.combat.reward_hit(self,continues_combo)
		last_damage_source_id = source.get_instance_id()
	else:
		last_damage_source_id = 0
	if grab != null:
		grab.release()
	if is_instance_valid(grabbed_by) and grabbed_by.grab != null:
		grabbed_by.grab.release()
	grabbed_by = null
	combat.interrupt()
	_cleanup_transients()
	hitstop_remaining = 0.045
	health = maxf(0,health-float(hit.get("damage",0)))
	velocity = hit.get("knockback",Vector2(120,-70))
	stun_remaining = 1.0 if hit.get("knockdown",false) else 0.25
	action_state = &"disabled" if health == 0 else (&"knockdown" if hit.get("knockdown",false) else &"hitstun")
	combat.gain_meter(0.07)
	return {"result":&"hit","health":health}

func receive_combo_breaker(activator: Node2D) -> void:
	combat.interrupt()
	_cleanup_transients()
	if grab != null: grab.release()
	var away = signf(global_position.x-activator.global_position.x)
	if away == 0: away = activator.facing
	velocity.x = away*combo_breaker_push_speed
	movement_remaining = 0
	hitstop_remaining = 0
	stun_remaining = maxf(stun_remaining,combo_breaker_push_duration)
	action_state = &"combo_broken"

func can_be_grabbed(attacker: Node2D, airborne: bool) -> bool:
	return health > 0 and grabbed_by == null and attacker != self and (not airborne or not grounded)

func reset_fighter(preserve_meter: bool = false) -> void:
	if grab != null:
		grab.release()
	if is_instance_valid(grabbed_by) and grabbed_by.grab != null:
		grabbed_by.grab.release()
	grabbed_by = null
	combat.interrupt()
	_cleanup_transients()
	if not preserve_meter: combat.meter = combat.START_METER
	last_damage_source_id = 0
	defense_flash_remaining = 0
	last_defense_result = &""
	throw_pose_remaining = 0
	health = 100
	velocity = Vector2.ZERO
	direction = Vector2i.ZERO
	grounded = true
	stun_remaining = 0
	movement_remaining = 0
	last_back_press = -10
	last_parry_press = -10
	jump_buffer_until = -1
	hitstop_remaining = 0
	action_state = &"idle"
	if input_driver != null:
		input_driver.clear()

func deactivate_hitbox() -> void:
	if hitbox != null:
		hitbox.deactivate()

func _activate_attack(move: Dictionary) -> void:
	if move.movement != "none":
		velocity.x = facing*dash_speed*(-1 if move.movement == "retreat" else 1)
	if move.effect in ["grab","tackle"]:
		if grab != null:
			for candidate in get_tree().get_nodes_in_group("fighters"):
				if candidate != self and grab.attempt(candidate):
					break
	elif move.effect in ["returning_knife","knives","flame","soundwave","fury"]:
		_spawn_effect(move)
	elif move.effect != "armor" and hitbox != null:
		hitbox.activate(move)

func _spawn_effect(move: Dictionary) -> void:
	if not ResourceLoader.exists("res://fighters/irwin/projectile.gd"):
		return
	var count = 5 if move.effect in ["knives","fury"] else 1
	transients = transients.filter(func(node): return is_instance_valid(node) and not node.is_queued_for_deletion())
	for i in range(count):
		var projectile = load("res://fighters/irwin/projectile.gd").new()
		get_parent().add_child(projectile)
		projectile.global_position = global_position+Vector2(45*facing,-85+i*5)
		projectile.configure(self,move,facing)
		projectile.velocity.y = (i-(count-1)*0.5)*35
		transients.append(projectile)

func _attack_finished() -> void:
	if stun_remaining == 0 and health > 0 and grabbed_by == null:
		action_state = &"idle"

func _jump() -> void:
	velocity.y = -jump_speed
	grounded = false
	jump_buffer_until = -1
	action_state = &"jump"

func _cleanup_transients() -> void:
	for transient in transients:
		if is_instance_valid(transient):
			transient.queue_free()
	transients.clear()

func _exit_tree() -> void:
	if grab != null:
		grab.release()
	_cleanup_transients()
