extends Control

const Retro = preload("res://scripts/retro_theme.gd")

signal closed
const Bindings = preload("res://scripts/controller_bindings.gd")
var font = SystemFont.new()
var selected: int = 0
var listening: bool = false
var armed: bool = false
var backup: Dictionary = {}
var status: String = ""
var repeat_clock: float = 0
var save_path: String = Bindings.SAVE_PATH
const SAVE_RECT = Rect2(660,630,260,40)
const DEFAULT_RECT = Rect2(950,630,240,40)
const BACK_RECT = Rect2(40,630,180,40)
const DEVICE_RECT = Rect2(40,80,1200,44)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	font.font_names = PackedStringArray(["Consolas","Courier New"])
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = MOUSE_FILTER_STOP
	hide()

func begin() -> void:
	backup = Bindings.snapshot()
	selected = 0
	listening = false
	status = "Select a control, then press the key or FightBox button to assign."
	show()

func row(index: int) -> Rect2:
	return Rect2(40+(index/8)*630,145+(index%8)*56,570,48)

func _process(delta: float) -> void:
	if not visible: return
	queue_redraw()
	if listening: return
	repeat_clock = maxf(0,repeat_clock-delta)
	var axis_value = Bindings.analog_axis(false)
	if abs(axis_value) > 0.5 and repeat_clock == 0:
		selected = posmod(selected+int(sign(axis_value)),Bindings.ACTIONS.size())
		repeat_clock = 0.25

func cancel() -> void:
	Bindings.restore(backup)
	hide()
	closed.emit()

func start_listening() -> void:
	listening = true
	armed = false
	status = "Release the selection button, then press the new input. Esc cancels."

func save() -> void:
	var result = Bindings.save_file(save_path)
	if result != OK:
		status = "Could not save controls ("+str(result)+"). Try again or Back to discard."
		return
	listening = false
	hide()
	closed.emit()

func _input(event: InputEvent) -> void:
	if not visible: return
	if event is InputEventKey and event.pressed and event.alt_pressed and event.keycode == KEY_F4:
		get_tree().quit()
		return
	get_viewport().set_input_as_handled()
	if listening:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			listening = false
			status = "Binding canceled."
			return
		if (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton) and not event.pressed:
			armed = true
		if event is InputEventJoypadMotion and abs(event.axis_value) < 0.2: armed = true
		if armed and Bindings.learn(Bindings.ACTIONS[selected],event):
			listening = false
			status = "Assigned "+Bindings.LABELS[selected]+". Save when ready."
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if SAVE_RECT.has_point(event.position): save()
		elif BACK_RECT.has_point(event.position): cancel()
		elif DEFAULT_RECT.has_point(event.position):
			Bindings.reset_defaults()
			status = "Default keyboard and selected controller bindings restored. Save to keep."
		elif DEVICE_RECT.has_point(event.position):
			var devices = Input.get_connected_joypads()
			if not devices.is_empty():
				Bindings.active_device = devices[posmod(devices.find(Bindings.device())+1,devices.size())]
		else:
			for index in range(Bindings.ACTIONS.size()):
				if row(index).has_point(event.position):
					selected = index
					start_listening()
		return
	var actions = Bindings.event_actions(event)
	if "back" in actions: cancel()
	elif "pause" in actions: save()
	elif "down" in actions: selected = posmod(selected+1,Bindings.ACTIONS.size())
	elif "up" in actions: selected = posmod(selected-1,Bindings.ACTIONS.size())
	elif "right" in actions: selected = posmod(selected+8,Bindings.ACTIONS.size())
	elif "left" in actions: selected = posmod(selected-8,Bindings.ACTIONS.size())
	elif "confirm" in actions: start_listening()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F2: save()

func text(value: String, position: Vector2, size_value: int = 18, color: Color = Color("c3e9ff")) -> void:
	Retro.text(self,value,position,size_value,color)

func _draw() -> void:
	if not visible: return
	draw_rect(Rect2(0,0,1280,720),Color("061426"))
	for x in range(0,1281,32): draw_line(Vector2(x,0),Vector2(x,720),Color("132f49"))
	for y in range(0,721,32): draw_line(Vector2(0,y),Vector2(1280,y),Color("132f49"))
	text("CONTROLS / FIGHTBOX SETUP",Vector2(40,52),32)
	var controller = Bindings.device()
	var device_name = Input.get_joy_name(controller) if controller >= 0 else "No USB controller detected — connect your FightBox"
	draw_rect(DEVICE_RECT,Color("132c45"))
	text(device_name+"  [click to change device]",Vector2(52,109),18)
	for index in range(Bindings.ACTIONS.size()):
		var rect = row(index)
		draw_rect(rect,Color("245577") if selected == index else Color("0c2038"))
		text(Bindings.LABELS[index],rect.position+Vector2(12,20),17,Color("ffc36e") if listening and selected == index else Color("c3e9ff"))
		text(Bindings.summary(Bindings.ACTIONS[index],controller),rect.position+Vector2(12,40),16,Color("91b3d1"))
	for button in [[BACK_RECT,"BACK / DISCARD"],[SAVE_RECT,"SAVE / F2 / PAUSE"],[DEFAULT_RECT,"RESTORE DEFAULTS"]]:
		draw_rect(button[0],Color("245577"))
		text(button[1],button[0].position+Vector2(10,27),18)
	text(status,Vector2(40,607),16)
	text("Opposite direction buttons cancel to neutral. F1 opens setup; Esc always backs out.",Vector2(40,702),16)


