extends SceneTree

const Bindings = preload("res://scripts/controller_bindings.gd")
func _initialize() -> void:
	call_deferred("run")

func key(code: int, pressed_value: bool = true) -> InputEventKey:
	var event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed_value
	return event

func joy(index: int) -> InputEventJoypadButton:
	var event = InputEventJoypadButton.new()
	event.button_index = index
	event.pressed = true
	event.device = 0
	return event

func run() -> void:
	Bindings.loaded = true
	Bindings.keyboard = Bindings.defaults_keys()
	Bindings.profiles = {}
	assert(Bindings.clean_direction(true,true,false,false) == Vector2i.ZERO)
	assert(Bindings.clean_direction(false,false,true,true) == Vector2i.ZERO)
	assert(Bindings.clean_direction(true,false,true,false) == Vector2i(-1,-1))
	assert("confirm" in Bindings.event_actions(joy(JOY_BUTTON_A)))
	assert(Bindings.learn("heavy",joy(JOY_BUTTON_A)))
	assert("back" in Bindings.event_actions(joy(JOY_BUTTON_A)) and "confirm" not in Bindings.event_actions(joy(JOY_BUTTON_A)), "Swapping face buttons must not confirm and back simultaneously")
	assert(Bindings.learn("kick",joy(JOY_BUTTON_B)))
	assert("confirm" in Bindings.event_actions(joy(JOY_BUTTON_B)) and "back" not in Bindings.event_actions(joy(JOY_BUTTON_B)))
	Bindings.profiles = {}
	assert(Bindings.learn("grab",joy(JOY_BUTTON_START)))
	assert("grab" in Bindings.event_actions(joy(JOY_BUTTON_START)))
	assert("pause" not in Bindings.event_actions(joy(JOY_BUTTON_START)), "Remapped attack must not accidentally pause the fight")
	assert(Bindings.learn("pause",joy(20)))
	assert("pause" in Bindings.event_actions(joy(20)))
	assert(Bindings.learn("kick",joy(18)))
	assert("confirm" in Bindings.event_actions(joy(18)))
	assert(Bindings.learn("heavy",joy(19)))
	assert("back" in Bindings.event_actions(joy(19)))
	var motion = InputEventJoypadMotion.new()
	motion.axis = JOY_AXIS_TRIGGER_LEFT
	motion.axis_value = 1
	assert(Bindings.learn("parry",motion))
	assert("parry" in Bindings.event_actions(motion))
	assert("parry" not in Bindings.event_actions(motion), "Held axis must not retrigger")
	motion.axis_value = 0
	Bindings.event_actions(motion)
	motion.axis_value = 1
	assert("parry" in Bindings.event_actions(motion))
	assert(Bindings.learn("light",key(KEY_Q)))
	assert(Bindings.learn("grab",key(KEY_R)))
	assert(Bindings.learn("armor",key(KEY_T)))
	var path_value = "res://verification/test-controller-bindings.json"
	assert(Bindings.save_file(path_value) == OK)
	Bindings.keyboard = Bindings.defaults_keys()
	Bindings.profiles = {}
	assert(Bindings.load_file(path_value))
	assert("light" in Bindings.event_actions(key(KEY_Q)))
	assert("grab" in Bindings.event_actions(joy(JOY_BUTTON_START)))
	# Headless runs use action states; raw key-to-action mapping is checked above.
	var actor = load("res://fighters/irwin/irwin.tscn").instantiate()
	root.add_child(actor)
	actor.set_physics_process(false)
	actor.input_driver.enabled = true
	Input.action_press("contract_key_light")
	actor.input_driver._physics_process(0.06)
	actor.input_driver._physics_process(0.06)
	assert(actor.combat.move.name == "Stab")
	Input.action_release("contract_key_light")
	actor.reset_fighter()
	actor.combat.meter = 3
	Input.action_press("contract_key_grab")
	Input.action_press("contract_key_armor")
	actor.input_driver._physics_process(0.06)
	actor.input_driver._physics_process(0.06)
	assert(actor.combat.move.name == "Outback Fury" and actor.combat.meter == 0, "Remapped digital buttons must combine as LT+RT")
	Input.action_release("contract_key_grab")
	Input.action_release("contract_key_armor")
	actor.queue_free()
	var file = FileAccess.open(path_value,FileAccess.WRITE)
	file.store_string('{"version":1,"keyboard":{"light":["bad"]},"profiles":{}}')
	file.close()
	var previous = Bindings.snapshot()
	assert(not Bindings.load_file(path_value) and Bindings.snapshot() == previous)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path_value))
	Bindings.keyboard = Bindings.defaults_keys()
	Bindings.profiles = {}
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.flow.advance()
	scene.flow.finish_transition()
	scene.flow.selected_index = 3
	scene._confirm()
	assert(scene.controls_ui.visible and scene.flow.state == scene.Flow.State.CONTROLS)
	scene.controls_ui.selected = 4
	scene.controls_ui.start_listening()
	scene.controls_ui._input(key(KEY_ENTER,false))
	scene.controls_ui._input(key(KEY_Z))
	assert("light" in Bindings.event_actions(key(KEY_Z)))
	scene.controls_ui.cancel()
	assert(scene.flow.state == scene.Flow.State.MAIN and "light" not in Bindings.event_actions(key(KEY_Z)), "Back discards unsaved changes")
	scene._open_controls()
	scene.controls_ui.save_path = path_value
	scene.controls_ui.selected = 4
	scene.controls_ui.start_listening()
	scene.controls_ui._input(key(KEY_ENTER,false))
	scene.controls_ui._input(key(KEY_Z))
	scene.controls_ui._input(joy(JOY_BUTTON_START))
	assert(not scene.controls_ui.visible and FileAccess.file_exists(path_value), "Controller pause button saves setup")
	Bindings.reset_defaults()
	assert(Bindings.load_file(path_value) and "light" in Bindings.event_actions(key(KEY_Z)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path_value))
	scene.flow.selected_index = 0
	scene._confirm()
	scene._confirm()
	scene._confirm()
	scene._confirm()
	scene.fight_ui.start_round()
	scene._open_controls()
	assert(paused and scene.controls_ui.visible)
	scene.controls_ui.cancel()
	assert(not paused and scene.fight_ui.round_state == &"playing")
	scene.fight_ui.pause_round()
	scene.fight_ui.hud.selected = 4
	scene.fight_ui.hud.activate()
	assert(paused and scene.controls_ui.visible)
	scene.controls_ui.cancel()
	assert(paused and scene.fight_ui.round_state == &"paused", "Setup must preserve an existing pause")
	scene.fight_ui.leave_stage()
	scene.queue_free()
	await process_frame
	print("PASS: USB button/axis remap, keyboard remap, neutral opposite inputs, digital LT+RT, persisted/invalid profiles, Controls discard and pause restoration")
	quit(0)

