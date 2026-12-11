extends Node

enum State { START, TRANSITION, MAIN, COMING_SOON, CHARACTER_SELECT, CHARACTER_NOTICE, BOT_SELECT, STAGE_SELECT, STAGE_NOTICE, FIGHT, CONTROLS }
signal state_changed(state: int)
signal selection_changed(index: int)
signal exit_requested
signal character_selection_changed(index: int)
signal character_confirmed(id: StringName)
signal stage_selection_changed(index: int)
var session = preload("res://scripts/game_session.gd").new()
var character_index: int = 0
var character_notice: String = ""
var character_notice_return: State = State.CHARACTER_SELECT
var stage_index: int = 0
var stage_notice: String = ""
var state: State = State.START
var selected_index: int = 0
const OPTIONS = ["Single-player", "Multiplayer", "Characters", "Options", "Credits", "Exit"]

func advance() -> void:
	if state == State.START:
		_set_state(State.TRANSITION)

func finish_transition() -> void:
	if state == State.TRANSITION:
		_set_state(State.MAIN)

func navigate(direction: int) -> void:
	if state == State.MAIN:
		selected_index = posmod(selected_index + direction, OPTIONS.size())
		selection_changed.emit(selected_index)

func select_current() -> void:
	if state != State.MAIN:
		return
	if selected_index == 5:
		exit_requested.emit()
	elif selected_index == 3:
		_set_state(State.CONTROLS)
	elif selected_index == 0:
		session.clear_selections()
		character_index = 0
		stage_index = 0
		_set_state(State.CHARACTER_SELECT)
	else:
		_set_state(State.COMING_SOON)

func dismiss() -> void:
	if state == State.COMING_SOON:
		_set_state(State.MAIN)
	elif state == State.CHARACTER_NOTICE:
		_set_state(character_notice_return)
	elif state == State.STAGE_NOTICE:
		_set_state(State.STAGE_SELECT)

func is_character_selection() -> bool:
	return state in [State.CHARACTER_SELECT,State.BOT_SELECT]

func navigate_character(direction: Vector2i) -> void:
	if not is_character_selection():
		return
	var x = posmod(character_index % 2 + direction.x, 2)
	var y = posmod(character_index / 2 + direction.y, 2)
	character_index = y * 2 + x
	character_selection_changed.emit(character_index)

func confirm_character() -> void:
	if not is_character_selection():
		return
	if character_index == 0:
		if state == State.CHARACTER_SELECT:
			session.selected_character_id = &"irwin_steve"
			session.selected_bot_character_id = &""
			session.selected_stage_id = &""
			character_index = 0
			character_confirmed.emit(&"irwin_steve")
			_set_state(State.BOT_SELECT)
		else:
			session.selected_bot_character_id = &"irwin_steve"
			session.selected_stage_id = &""
			stage_index = 0
			_set_state(State.STAGE_SELECT)
	else:
		character_notice_return = state
		character_notice = "CHARACTER LOCKED\nCOMING SOON"
		_set_state(State.CHARACTER_NOTICE)

func navigate_stage(direction: int) -> void:
	if state == State.STAGE_SELECT:
		stage_index = posmod(stage_index+direction,2)
		stage_selection_changed.emit(stage_index)

func confirm_stage() -> void:
	if state != State.STAGE_SELECT:
		return
	if stage_index == 0:
		session.selected_stage_id = &"motel"
		_set_state(State.FIGHT)
	else:
		stage_notice = "STAGE LOCKED\nCOMING SOON"
		_set_state(State.STAGE_NOTICE)

func return_to_stage() -> void:
	if state == State.FIGHT:
		session.selected_stage_id = &""
		_set_state(State.STAGE_SELECT)

func return_to_main() -> void:
	session.clear_selections()
	selected_index = 0
	_set_state(State.MAIN)
	selection_changed.emit(0)

func back() -> void:
	if state == State.CONTROLS:
		_set_state(State.MAIN)
	elif state in [State.CHARACTER_NOTICE,State.STAGE_NOTICE]:
		dismiss()
	elif state == State.STAGE_SELECT:
		session.selected_stage_id = &""
		character_index = 0
		_set_state(State.BOT_SELECT)
	elif state == State.BOT_SELECT:
		session.selected_bot_character_id = &""
		session.selected_stage_id = &""
		character_index = 0
		_set_state(State.CHARACTER_SELECT)
	elif state == State.CHARACTER_SELECT:
		return_to_main()
	else:
		dismiss()

func _set_state(value: State) -> void:
	state = value
	state_changed.emit(state)
