extends Node

const Flow = preload("res://scripts/menu_flow.gd")
const Scenery = preload("res://scripts/retro_scenery.gd")
const Terminal = preload("res://scripts/terminal_ui.gd")
const StartUI = preload("res://scripts/start_ui.gd")
const MenuInput = preload("res://scripts/menu_input.gd")
const Typing = preload("res://scripts/typing_audio.gd")
const CharacterUI = preload("res://scripts/character_select_ui.gd")
const StageUI = preload("res://scripts/stage_select_ui.gd")
const MotelFight = preload("res://stages/motel_fight.gd")
const Bindings = preload("res://scripts/controller_bindings.gd")
const ControlsUI = preload("res://scripts/controls_ui.gd")
var controls_ui: Control
var controls_was_paused: bool = false
var character_ui: Control
var stage_ui: Control
var fight_ui: Node2D
var horizontal_repeater = MenuInput.new()
var flow = Flow.new()
var terminal: Control
var start_ui: Control
var backdrop: Node2D
var terminal_display: TextureRect
var transition_tween: Tween
const TERMINAL_RECT = Rect2(288,112,960,540)
var repeater = MenuInput.new()
var typing: AudioStreamPlayer
var capture_mode: String = ""
var frames: int = 0

func _ready() -> void:
	get_tree().auto_accept_quit = false
	add_child(flow)
	backdrop = Scenery.new()
	add_child(backdrop)
	var terminal_view = SubViewport.new()
	terminal_view.size = Vector2i(640,360)
	terminal_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(terminal_view)
	terminal = Terminal.new()
	terminal.size = Vector2(640,360)
	terminal_view.add_child(terminal)
	terminal_display = TextureRect.new()
	terminal_display.texture = terminal_view.get_texture()
	terminal_display.position = TERMINAL_RECT.position
	terminal_display.size = TERMINAL_RECT.size
	terminal_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	terminal_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	terminal_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(terminal_display)
	terminal_display.hide()
	start_ui = StartUI.new()
	start_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(start_ui)
	character_ui = CharacterUI.new()
	character_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(character_ui)
	character_ui.hide()
	character_ui.slot_hovered.connect(_hover_character)
	character_ui.slot_clicked.connect(_click_character)
	character_ui.back_clicked.connect(flow.back)
	flow.character_selection_changed.connect(character_ui.set_selection)
	stage_ui = StageUI.new()
	stage_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(stage_ui)
	stage_ui.hide()
	stage_ui.slot_hovered.connect(_hover_stage)
	stage_ui.slot_clicked.connect(_click_stage)
	stage_ui.back_clicked.connect(flow.back)
	flow.stage_selection_changed.connect(stage_ui.set_selection)
	controls_ui = ControlsUI.new()
	controls_ui.size = Vector2(1280,720)
	add_child(controls_ui)
	controls_ui.closed.connect(_close_controls)
	typing = AudioStreamPlayer.new()
	typing.stream = Typing.create_stream()
	add_child(typing)
	flow.state_changed.connect(_state_changed)
	flow.selection_changed.connect(terminal.set_selection)
	flow.exit_requested.connect(func(): get_tree().quit())
	terminal.row_hovered.connect(_hover_row)
	terminal.row_clicked.connect(_click_row)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--capture="):
			capture_mode = argument.trim_prefix("--capture=")
		if argument == "--smoke":
			capture_mode = "smoke"
	if capture_mode in ["main","character","character_notice","bot","stage","stage_notice","fight"]:
		flow.advance()
	print("READY: Contract menus v0.01")

func _state_changed(state: int) -> void:
	repeater.reset()
	horizontal_repeater.reset()
	character_ui.visible = state in [Flow.State.CHARACTER_SELECT,Flow.State.BOT_SELECT,Flow.State.CHARACTER_NOTICE]
	stage_ui.visible = state in [Flow.State.STAGE_SELECT,Flow.State.STAGE_NOTICE]
	backdrop.visible = state in [Flow.State.START,Flow.State.TRANSITION,Flow.State.MAIN,Flow.State.COMING_SOON]
	terminal_display.visible = state in [Flow.State.MAIN,Flow.State.COMING_SOON]
	if state != Flow.State.FIGHT and is_instance_valid(fight_ui):
		get_tree().paused = false
		fight_ui.process_mode = Node.PROCESS_MODE_DISABLED
		fight_ui.queue_free()
		fight_ui = null
	match state:
		Flow.State.CONTROLS:
			_open_controls()
		Flow.State.TRANSITION:
			start_ui.hide()
			transition_tween = create_tween()
			transition_tween.tween_interval(1.0)
			transition_tween.tween_property(backdrop,"terminal_blend",1.0,2.8)
			transition_tween.tween_callback(flow.finish_transition)
		Flow.State.MAIN:
			backdrop.terminal_blend = 1
			if transition_tween != null and transition_tween.is_running(): transition_tween.kill()
			terminal.hide_placeholder()
			if not typing.has_meta("played"):
				typing.set_meta("played",true)
				typing.play()
			if capture_mode in ["character","character_notice","bot","stage","stage_notice","fight"]:
				flow.select_current()
		Flow.State.CHARACTER_SELECT, Flow.State.BOT_SELECT:
			character_ui.hide_notice()
			character_ui.set_selector(state == Flow.State.BOT_SELECT)
			character_ui.set_selection(flow.character_index)
			if capture_mode == "character_notice":
				flow.character_index = 1
				flow.confirm_character()
			elif (state == Flow.State.CHARACTER_SELECT and capture_mode in ["bot","stage","stage_notice","fight"]) or (state == Flow.State.BOT_SELECT and capture_mode in ["stage","stage_notice","fight"]):
				flow.confirm_character()
		Flow.State.CHARACTER_NOTICE:
			character_ui.set_selector(flow.character_notice_return == Flow.State.BOT_SELECT)
			character_ui.show_notice(flow.character_notice)
		Flow.State.STAGE_SELECT:
			stage_ui.hide_notice()
			stage_ui.set_selection(flow.stage_index)
			if capture_mode == "stage_notice":
				flow.stage_index = 1
				flow.confirm_stage()
			elif capture_mode == "fight":
				flow.confirm_stage()
		Flow.State.STAGE_NOTICE:
			stage_ui.show_notice(flow.stage_notice)
		Flow.State.FIGHT:
			fight_ui = MotelFight.new()
			add_child(fight_ui)
			fight_ui.stage_requested.connect(flow.return_to_stage)
			fight_ui.main_requested.connect(flow.return_to_main)
			fight_ui.hud.controls_requested.connect(_open_controls)
		Flow.State.COMING_SOON:
			terminal.show_placeholder(Flow.OPTIONS[flow.selected_index])

func _process(delta: float) -> void:
	if not controls_ui.visible and flow.state in [Flow.State.MAIN,Flow.State.CHARACTER_SELECT,Flow.State.BOT_SELECT,Flow.State.STAGE_SELECT]:
		if Bindings.device() >= 0:
			var direction = repeater.stick_step(Bindings.analog_axis(false),delta)
			if direction != 0:
				_navigate(Vector2i(0,direction))
			if flow.is_character_selection() or flow.state == Flow.State.STAGE_SELECT:
				var horizontal = horizontal_repeater.stick_step(Bindings.analog_axis(true),delta)
				if horizontal != 0:
					_navigate(Vector2i(horizontal,0))
	frames += 1
	if capture_mode == "smoke" and frames == 3:
		assert(abs(typing.stream.get_length()-1.0) < 0.001)
		print("PASS: scene startup and one-second PCM stream")
		get_tree().quit()
	if capture_mode in ["start","main","character","character_notice","bot","stage","stage_notice","fight"] and frames > 30:
		if _capture_ready():
			capture_mode = "saving_"+capture_mode
			_save_capture(capture_mode.trim_prefix("saving_"))

func _capture_ready() -> bool:
	match capture_mode:
		"start": return true
		"main": return flow.state == Flow.State.MAIN
		"character": return flow.state == Flow.State.CHARACTER_SELECT
		"character_notice": return flow.state == Flow.State.CHARACTER_NOTICE
		"bot": return flow.state == Flow.State.BOT_SELECT
		"stage": return flow.state == Flow.State.STAGE_SELECT
		"stage_notice": return flow.state == Flow.State.STAGE_NOTICE
		"fight": return flow.state == Flow.State.FIGHT and is_instance_valid(fight_ui) and fight_ui.round_state == &"playing"
	return false

func _save_capture(mode: String) -> void:
	await RenderingServer.frame_post_draw
	var img = get_viewport().get_texture().get_image()
	var result = img.save_png("res://verification/"+mode+".png")
	print("CAPTURE: ",mode," result=",result)
	get_tree().quit()

func _open_controls() -> void:
	if controls_ui.visible: return
	if is_instance_valid(fight_ui):
		controls_was_paused = fight_ui.round_state == &"paused"
		if not controls_was_paused: fight_ui.pause_round()
		fight_ui.hud.set_process_input(false)
		fight_ui.hud.set_process(false)
	move_child(controls_ui,get_child_count()-1)
	controls_ui.begin()

func _close_controls() -> void:
	if is_instance_valid(fight_ui):
		fight_ui.hud.set_process_input(true)
		fight_ui.hud.set_process(true)
		if not controls_was_paused: fight_ui.resume_round()
	elif flow.state == Flow.State.CONTROLS:
		flow.back()
	repeater.reset()
	horizontal_repeater.reset()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.alt_pressed and event.keycode == KEY_F4:
		get_tree().quit()
		return
	if controls_ui.visible:
		controls_ui._input(event)
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1 and flow.state != Flow.State.TRANSITION:
		_open_controls()
		get_viewport().set_input_as_handled()
		return
	var actions = Bindings.event_actions(event)
	if flow.state == Flow.State.FIGHT:
		return
	if "pause" in actions: flow.advance()
	if "confirm" in actions: _confirm()
	elif "back" in actions: flow.back()
	elif "up" in actions: _navigate(Vector2i.UP)
	elif "down" in actions: _navigate(Vector2i.DOWN)
	elif "left" in actions: _navigate(Vector2i.LEFT)
	elif "right" in actions: _navigate(Vector2i.RIGHT)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if flow.state == Flow.State.START:
			flow.advance()
		elif flow.state in [Flow.State.COMING_SOON,Flow.State.CHARACTER_NOTICE,Flow.State.STAGE_NOTICE]:
			flow.dismiss()
		elif flow.is_character_selection():
			character_ui.pointer(event.position,true)
		elif flow.state == Flow.State.STAGE_SELECT:
			stage_ui.pointer(event.position,true)
		else:
			_pointer(event.position,true)
	elif event is InputEventMouseMotion:
		if flow.is_character_selection():
			character_ui.pointer(event.position,false)
		elif flow.state == Flow.State.STAGE_SELECT:
			stage_ui.pointer(event.position,false)
		elif flow.state == Flow.State.MAIN:
			_pointer(event.position,false)

func _confirm() -> void:
	if flow.state == Flow.State.START:
		flow.advance()
	elif flow.state == Flow.State.MAIN:
		flow.select_current()
	elif flow.is_character_selection():
		flow.confirm_character()
	elif flow.state == Flow.State.STAGE_SELECT:
		flow.confirm_stage()

func _navigate(direction: Vector2i) -> void:
	if flow.is_character_selection():
		flow.navigate_character(direction)
	elif flow.state == Flow.State.STAGE_SELECT:
		flow.navigate_stage(direction.y if direction.y != 0 else direction.x)
	else:
		flow.navigate(direction.y)

func _hover_character(index: int) -> void:
	if flow.is_character_selection():
		flow.character_index = index
		character_ui.set_selection(index)

func _click_character(index: int) -> void:
	_hover_character(index)
	flow.confirm_character()

func _hover_stage(index: int) -> void:
	if flow.state == Flow.State.STAGE_SELECT:
		flow.stage_index = index
		stage_ui.set_selection(index)

func _click_stage(index: int) -> void:
	_hover_stage(index)
	flow.confirm_stage()

func _pointer(position: Vector2, clicked: bool) -> void:
	if flow.state != Flow.State.MAIN:
		return
	if TERMINAL_RECT.has_point(position):
		terminal.pointer((position-TERMINAL_RECT.position)/TERMINAL_RECT.size*Vector2(640,360),clicked)

func _hover_row(index: int) -> void:
	if flow.state == Flow.State.MAIN:
		flow.selected_index = index
		terminal.set_selection(index)

func _click_row(index: int) -> void:
	_hover_row(index)
	flow.select_current()
