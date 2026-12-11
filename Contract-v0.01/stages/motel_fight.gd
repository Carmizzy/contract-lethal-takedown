extends Node2D

signal stage_requested
signal main_requested
const Fighter = preload("res://fighters/irwin/irwin.tscn")
const Scenery = preload("res://scripts/retro_scenery.gd")
const Bot = preload("res://stages/bot_driver.gd")
const HUD = preload("res://stages/fight_hud.gd")
const PLAYER_SPAWN = Vector2(350,630)
const BOT_SPAWN = Vector2(930,630)
var player: CharacterBody2D
var bot: CharacterBody2D
var bot_driver: Node
var hud: Control
var round_state: StringName = &"countdown"
var state_before_pause: StringName = &"playing"
var countdown: float = 2.4
var remaining_time: float = 120
var result_text: String = ""
var wins: Array[int] = [0,0]
var wins_required: int = 3
var round_end_remaining: float = 0
@export var player_title: String = "Rookie"
@export var bot_title: String = "Rookie"

func _ready() -> void:
	var background = Scenery.new()
	background.mode = "motel"
	add_child(background)
	add_boundary(Vector2(640,653),Vector2(1280,40))
	add_boundary(Vector2(50,350),Vector2(20,720))
	add_boundary(Vector2(1230,350),Vector2(20,720))
	player = Fighter.instantiate()
	player.position = PLAYER_SPAWN
	player.scale = Vector2(1.25,1.25)
	player.collision_mask = 3
	add_child(player)
	bot = Fighter.instantiate()
	bot.position = BOT_SPAWN
	bot.scale = Vector2(1.25,1.25)
	bot.modulate = Color(0.85,0.93,1.0)
	bot.collision_mask = 3
	add_child(bot)
	player.opponent = bot
	bot.opponent = player
	bot.facing = -1
	bot_driver = Bot.new()
	bot_driver.fighter = bot
	bot_driver.target = player
	add_child(bot_driver)
	hud = HUD.new()
	hud.fight = self
	hud.size = Vector2(1280,720)
	add_child(hud)
	restart_match()

func add_boundary(position_value: Vector2, size_value: Vector2) -> void:
	var body = StaticBody2D.new()
	body.position = position_value
	body.collision_layer = 1
	body.collision_mask = 2
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size_value
	body.add_child(shape)
	add_child(body)

func _process(delta: float) -> void:
	if round_state == &"countdown":
		countdown = maxf(0,countdown-delta)
		if countdown == 0: start_round()
	elif round_state == &"playing":
		remaining_time = maxf(0,remaining_time-delta)
		if player.health <= 0 or bot.health <= 0 or remaining_time == 0:
			finish_round()
	elif round_state == &"round_end":
		round_end_remaining = maxf(0,round_end_remaining-delta)
		if round_end_remaining == 0:
			var match_finished = wins[0] >= wins_required or wins[1] >= wins_required
			if match_finished:
				reset_actors()
				remaining_time = 120
				round_state = &"result"
				result_text = "PLAYER 1 WINS THE MATCH" if wins[0] >= wins_required else "BOT WINS THE MATCH"
				hud.selected = 0
			else:
				begin_round()

func start_round() -> void:
	round_state = &"playing"
	player.input_driver.enabled = true
	bot_driver.enabled = true

func pause_round() -> void:
	if round_state not in [&"playing",&"countdown",&"round_end"]: return
	state_before_pause = round_state
	round_state = &"paused"
	hud.selected = 0
	get_tree().paused = true

func resume_round() -> void:
	if round_state != &"paused": return
	round_state = state_before_pause
	get_tree().paused = false

func restart_match() -> void:
	get_tree().paused = false
	wins = [0,0]
	begin_round(false)

func begin_round(preserve_meter: bool = true) -> void:
	reset_actors(preserve_meter)
	for actor in [player,bot]: actor.set_physics_process(true)
	remaining_time = 120
	countdown = 2.4
	result_text = ""
	round_state = &"countdown"
	hud.selected = 0

func reset_actors(preserve_meter: bool = true) -> void:
	for actor in [player,bot]:
		actor.reset_fighter(preserve_meter)
		actor.set_physics_process(false)
		actor.input_driver.enabled = false
	player.position = PLAYER_SPAWN
	bot.position = BOT_SPAWN
	player.facing = 1
	bot.facing = -1
	bot_driver.enabled = false
	bot_driver.reset()

func finish_round() -> void:
	if round_state != &"playing": return
	round_state = &"round_end"
	round_end_remaining = 1.6
	if player.health == bot.health:
		result_text = "DRAW"
	elif player.health > bot.health:
		wins[0] += 1
		result_text = "PLAYER 1 WINS THE ROUND"
	else:
		wins[1] += 1
		result_text = "BOT WINS THE ROUND"
	for actor in [player,bot]:
		actor.input_driver.enabled = false
		actor.combat.interrupt()
		actor.grab.release()
		actor._cleanup_transients()
		actor.set_physics_process(false)
	bot_driver.enabled = false
	hud.selected = 0

func leave_stage() -> void:
	get_tree().paused = false
	stage_requested.emit()

func leave_main() -> void:
	get_tree().paused = false
	main_requested.emit()

func _exit_tree() -> void:
	get_tree().paused = false
