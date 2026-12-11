extends RefCounted

const ACTIONS = ["up","down","left","right","light","medium","kick","heavy","pair","grab","armor","parry","pause","confirm","back"]
const LABELS = ["Move up / jump","Move down / crouch","Move left","Move right","Knife / light (X)","Knife / medium (Y)","Kick (A)","Heavy kick (B)","Combined heavy (X+Y)","Grab / escape (RT)","Super Armor (LT)","Parry (LB)","Pause / Start","Confirm menu","Back menu"]
const SAVE_PATH = "user://controller-bindings.json"
static var loaded: bool = false
static var keyboard: Dictionary = {}
static var profiles: Dictionary = {}
static var active_device: int = -1
static var axis_edges: Dictionary = {}

static func defaults_keys() -> Dictionary:
	return {"up":[KEY_W,KEY_UP],"down":[KEY_S,KEY_DOWN],"left":[KEY_A,KEY_LEFT],"right":[KEY_D,KEY_RIGHT],"light":[KEY_J],"medium":[KEY_K],"kick":[KEY_U],"heavy":[KEY_I],"pair":[],"grab":[KEY_F],"armor":[KEY_G],"parry":[KEY_H],"pause":[KEY_ESCAPE],"confirm":[KEY_ENTER,KEY_SPACE],"back":[KEY_ESCAPE]}

static func button(index: int) -> Dictionary:
	return {"kind":"button","index":index}

static func axis(index: int, direction: int) -> Dictionary:
	return {"kind":"axis","index":index,"sign":direction}

static func defaults_pad() -> Dictionary:
	return {"up":[button(JOY_BUTTON_DPAD_UP),axis(JOY_AXIS_LEFT_Y,-1)],"down":[button(JOY_BUTTON_DPAD_DOWN),axis(JOY_AXIS_LEFT_Y,1)],"left":[button(JOY_BUTTON_DPAD_LEFT),axis(JOY_AXIS_LEFT_X,-1)],"right":[button(JOY_BUTTON_DPAD_RIGHT),axis(JOY_AXIS_LEFT_X,1)],"light":[button(JOY_BUTTON_X)],"medium":[button(JOY_BUTTON_Y)],"kick":[button(JOY_BUTTON_A)],"heavy":[button(JOY_BUTTON_B)],"pair":[button(JOY_BUTTON_RIGHT_SHOULDER)],"grab":[axis(JOY_AXIS_TRIGGER_RIGHT,1)],"armor":[axis(JOY_AXIS_TRIGGER_LEFT,1)],"parry":[button(JOY_BUTTON_LEFT_SHOULDER)],"pause":[button(JOY_BUTTON_START)],"confirm":[button(JOY_BUTTON_A)],"back":[button(JOY_BUTTON_B)]}

static func ensure_loaded() -> void:
	if loaded: return
	loaded = true
	keyboard = defaults_keys()
	load_file(SAVE_PATH)
	register_keys()

static func register_keys() -> void:
	for action in ACTIONS:
		var name_value = "contract_key_"+action
		if not InputMap.has_action(name_value): InputMap.add_action(name_value)
		Input.action_release(name_value)
		InputMap.action_erase_events(name_value)
		for code in keyboard.get(action,[]):
			var event = InputEventKey.new()
			event.physical_keycode = int(code)
			InputMap.action_add_event(name_value,event)

static func device_key(device: int) -> String:
	if device < 0: return "default"
	if device not in Input.get_connected_joypads(): return "device:"+str(device)
	var guid = Input.get_joy_guid(device)
	return guid if not guid.is_empty() else "device:"+str(device)

static func device() -> int:
	var devices = Input.get_connected_joypads()
	if active_device in devices: return active_device
	return devices[0] if not devices.is_empty() else -1

static func pad_map(device_value: int) -> Dictionary:
	ensure_loaded()
	return profiles.get(device_key(device_value),defaults_pad())

static func held(action: String) -> bool:
	ensure_loaded()
	if InputMap.has_action("contract_key_"+action) and Input.is_action_pressed("contract_key_"+action): return true
	for key in keyboard.get(action,[]):
		if Input.is_physical_key_pressed(int(key)): return true
	var controller = device()
	if controller < 0: return false
	for binding in pad_map(controller).get(action,[]):
		if binding.kind == "button" and Input.is_joy_button_pressed(controller,int(binding.index)): return true
		if binding.kind == "axis" and Input.get_joy_axis(controller,int(binding.index))*int(binding.sign) > 0.5: return true
	return false

static func clean_direction(left: bool, right: bool, up: bool, down: bool) -> Vector2i:
	return Vector2i(int(right)-int(left),int(down)-int(up))

static func direction() -> Vector2i:
	return clean_direction(held("left"),held("right"),held("up"),held("down"))

static func analog_axis(horizontal: bool) -> float:
	var controller = device()
	if controller < 0: return 0
	var values = [0.0,0.0]
	var actions = ["left","right"] if horizontal else ["up","down"]
	for index in range(2):
		for binding in pad_map(controller).get(actions[index],[]):
			if binding.kind == "axis":
				values[index] = maxf(values[index],Input.get_joy_axis(controller,int(binding.index))*int(binding.sign))
	if values[0] > 0.5 and values[1] > 0.5: return 0
	return values[1]-values[0]

static func matches(binding: Dictionary, event: InputEvent) -> bool:
	if binding.kind == "button":
		return event is InputEventJoypadButton and event.button_index == int(binding.index) and event.pressed
	return event is InputEventJoypadMotion and event.axis == int(binding.index) and event.axis_value*int(binding.sign) > 0.5

static func event_actions(event: InputEvent) -> Array:
	ensure_loaded()
	var result: Array = []
	if event is InputEventKey:
		if not event.pressed or event.echo: return result
		var key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		for action in ACTIONS:
			if key in keyboard.get(action,[]): result.append(action)
		# Fixed recovery keys remain available after custom remapping.
		if event.keycode == KEY_ENTER and "confirm" not in result: result.append("confirm")
		if event.keycode == KEY_ESCAPE:
			if "back" not in result: result.append("back")
			if "pause" not in result: result.append("pause")
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if event is InputEventJoypadButton and not event.pressed: return result
		if event is InputEventJoypadMotion:
			var edge_key = str(event.device)+":"+str(event.axis)
			var sign_value = int(sign(event.axis_value)) if abs(event.axis_value) > 0.5 else 0
			var previous = axis_edges.get(edge_key,0)
			axis_edges[edge_key] = sign_value
			if sign_value == 0 or sign_value == previous: return result
		active_device = event.device
		for action in ACTIONS:
			if event is InputEventJoypadMotion and action in ["up","down","left","right"]: continue
			for binding in pad_map(event.device).get(action,[]):
				if matches(binding,event):
					result.append(action)
					break
	# FightBox attack buttons can also confirm/back in menus.
	if "kick" in result and "confirm" not in result: result.append("confirm")
	if "heavy" in result and "back" not in result: result.append("back")
	return result

static func learn(action: String, event: InputEvent) -> bool:
	ensure_loaded()
	if action not in ACTIONS: return false
	if event is InputEventKey and event.pressed and not event.echo:
		var key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if key in [KEY_ESCAPE,KEY_F1] or key == 0: return false
		remove_duplicate(keyboard,action,key)
		keyboard[action] = [key]
		register_keys()
		return true
	var binding: Dictionary = {}
	if event is InputEventJoypadButton and event.pressed:
		binding = button(event.button_index)
	elif event is InputEventJoypadMotion and abs(event.axis_value) >= 0.65:
		binding = axis(event.axis,1 if event.axis_value > 0 else -1)
	if binding.is_empty(): return false
	active_device = event.device
	var map = pad_map(event.device).duplicate(true)
	remove_duplicate(map,action,binding)
	map[action] = [binding]
	profiles[device_key(event.device)] = map
	return true

static func remove_duplicate(map: Dictionary, action: String, binding: Variant) -> void:
	var combat = ["light","medium","kick","heavy","pair","grab","armor","parry"]
	for other in ACTIONS:
		if action in ["confirm","back"] and other in combat: continue
		if (action == "kick" and other == "confirm") or (action == "heavy" and other == "back"): continue
		if other != action:
			var values: Array = map.get(other,[]).duplicate(true)
			values.erase(binding)
			map[other] = values

static func summary(action: String, controller: int) -> String:
	ensure_loaded()
	var keys: Array = []
	for key in keyboard.get(action,[]): keys.append(OS.get_keycode_string(int(key)))
	var buttons: Array = []
	for binding in pad_map(controller).get(action,[]):
		buttons.append("B"+str(binding.index) if binding.kind == "button" else "Axis"+str(binding.index)+("+" if binding.sign > 0 else "-"))
	return (" / ".join(keys) if not keys.is_empty() else "—")+"  |  "+(" / ".join(buttons) if not buttons.is_empty() else "—")

static func snapshot() -> Dictionary:
	ensure_loaded()
	return {"keyboard":keyboard.duplicate(true),"profiles":profiles.duplicate(true)}

static func restore(data: Dictionary) -> void:
	keyboard = data.keyboard.duplicate(true)
	profiles = data.profiles.duplicate(true)
	register_keys()

static func reset_defaults() -> void:
	ensure_loaded()
	keyboard = defaults_keys()
	profiles.erase(device_key(device()))
	register_keys()

static func save_file(path_value: String = SAVE_PATH) -> Error:
	ensure_loaded()
	var file = FileAccess.open(path_value,FileAccess.WRITE)
	if file == null: return FileAccess.get_open_error()
	file.store_string(JSON.stringify({"version":1,"keyboard":keyboard,"profiles":profiles},"\t"))
	return OK

static func load_file(path_value: String) -> bool:
	if not FileAccess.file_exists(path_value): return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(path_value))
	if not data is Dictionary or data.get("version",0) != 1: return false
	var new_keys = defaults_keys()
	var new_profiles: Dictionary = {}
	if not data.get("keyboard",{}) is Dictionary or not data.get("profiles",{}) is Dictionary: return false
	for action in ACTIONS:
		if data.keyboard.has(action):
			var values = data.keyboard[action]
			if not values is Array: return false
			var cleaned: Array = []
			for value in values:
				if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or value < 0 or value > 0xFFFFFF or value != int(value): return false
				cleaned.append(int(value))
			new_keys[action] = cleaned
	for guid in data.profiles:
		if not data.profiles[guid] is Dictionary: return false
		var map = defaults_pad()
		for action in ACTIONS:
			if not data.profiles[guid].has(action): continue
			var values = data.profiles[guid][action]
			if not values is Array: return false
			var cleaned: Array = []
			for binding in values:
				if not binding is Dictionary: return false
				var raw_index = binding.get("index",-1)
				if typeof(raw_index) not in [TYPE_INT,TYPE_FLOAT] or raw_index < 0 or raw_index > 127 or raw_index != int(raw_index): return false
				var index = int(raw_index)
				if binding.get("kind") == "axis":
					var sign_value = binding.get("sign",0)
					if typeof(sign_value) not in [TYPE_INT,TYPE_FLOAT] or index >= JOY_AXIS_MAX or absf(float(sign_value)) != 1: return false
					cleaned.append(axis(index,int(sign_value)))
				elif binding.get("kind") == "button": cleaned.append(button(index))
				else: return false
			map[action] = cleaned
		new_profiles[guid] = map
	keyboard = new_keys
	profiles = new_profiles
	register_keys()
	return true

