extends RefCounted

var history: Array[Dictionary] = []
var last_direction = Vector2i.ZERO
var pending_buttons: int = 0
var pending_time: float = -1
var pending_direction = Vector2i.ZERO
const SIMULTANEOUS_WINDOW = 0.045
const HISTORY_WINDOW = 0.4

func push(direction: Vector2i, buttons: int, time: float) -> void:
	if direction != last_direction:
		history.append({"direction":direction,"time":time})
		last_direction = direction
	while history.size() > 20:
		history.pop_front()
	if buttons != 0:
		if pending_time < 0 or time-pending_time > SIMULTANEOUS_WINDOW:
			pending_buttons = buttons
			pending_time = time
		else:
			pending_buttons |= buttons
		pending_direction = direction

func consume(now: float, facing: int) -> Dictionary:
	if pending_time < 0 or now-pending_time < SIMULTANEOUS_WINDOW:
		return {}
	if now-pending_time > HISTORY_WINDOW:
		pending_buttons = 0
		pending_time = -1
		return {}
	var sequence: StringName = &""
	var recent: Array[Vector2i] = []
	for entry in history:
		if now-entry.time <= HISTORY_WINDOW:
			var relative = Vector2i(entry.direction.x*facing,entry.direction.y)
			if relative != Vector2i.ZERO:
				recent.append(relative)
	if recent.size() >= 2:
		var previous = recent[recent.size()-2]
		var current = recent.back()
		if previous.y > 0 and current.x > 0 and current.y == 0:
			sequence = &"special"
		elif previous.x > 0 and previous.y == 0 and current.y > 0:
			sequence = &"command"
	var result = {"buttons":pending_buttons,"direction":pending_direction,"sequence":sequence}
	pending_buttons = 0
	pending_time = -1
	history.clear()
	return result

func clear() -> void:
	history.clear()
	last_direction = Vector2i.ZERO
	pending_buttons = 0
	pending_time = -1
