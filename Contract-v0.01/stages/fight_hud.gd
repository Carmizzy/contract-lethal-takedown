extends Control

const Retro = preload("res://scripts/retro_theme.gd")

signal controls_requested
const Bindings = preload("res://scripts/controller_bindings.gd")

var fight: Node2D
var font = SystemFont.new()
var selected: int = 0
var stick_clock: float = 0
const ROWS = [Rect2(430,280,420,45),Rect2(430,335,420,45),Rect2(430,390,420,45),Rect2(430,445,420,45),Rect2(430,500,420,45)]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	font.font_names = PackedStringArray(["Consolas","Courier New"])
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	queue_redraw()
	if fight.round_state in [&"paused",&"result"]:
		stick_clock = maxf(0,stick_clock-delta)
		if Bindings.device() >= 0 and stick_clock == 0:
			var axis = Bindings.analog_axis(false)
			if abs(axis) > 0.5:
				selected = posmod(selected+int(sign(axis)),options().size())
				stick_clock = 0.25

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.alt_pressed and event.keycode == KEY_F4:
		get_tree().quit()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		controls_requested.emit()
		get_viewport().set_input_as_handled()
		return
	var actions = Bindings.event_actions(event)
	var back = "pause" in actions
	if back:
		if fight.round_state == &"paused": fight.resume_round()
		elif fight.round_state in [&"playing",&"countdown",&"round_end"]: fight.pause_round()
		elif fight.round_state == &"result": fight.leave_stage()
		get_viewport().set_input_as_handled()
		return
	if fight.round_state not in [&"paused",&"result"]: return
	var down = "down" in actions
	var up = "up" in actions
	if down or up: selected = posmod(selected+(1 if down else -1),options().size())
	var confirm = "confirm" in actions
	if event is InputEventMouseMotion:
		for i in range(options().size()):
			if ROWS[i].has_point(event.position): selected = i
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in range(options().size()):
			if ROWS[i].has_point(event.position):
				selected = i
				confirm = true
	if confirm: activate()
	if "back" in actions:
		if fight.round_state == &"paused": fight.resume_round()
		else: fight.leave_stage()

func options() -> Array:
	return ["RESUME","REMATCH","STAGE SELECT","MAIN MENU","CONTROLS"] if fight.round_state == &"paused" else ["REMATCH","STAGE SELECT","MAIN MENU","CONTROLS"]

func activate() -> void:
	if fight.round_state == &"result":
		match selected:
			0: fight.restart_match()
			1: fight.leave_stage()
			2: fight.leave_main()
			3: controls_requested.emit()
		return
	match selected:
		0:
			if fight.round_state == &"paused": fight.resume_round()
			else: fight.restart_match()
		1: fight.restart_match()
		2: fight.leave_stage()
		3: fight.leave_main()
		4: controls_requested.emit()

func text(value: String, position: Vector2, size_value: int = 20, color: Color = Color("c3e9ff")) -> void:
	Retro.text(self,value,position,size_value,color)

func center(value: String, y: float, size_value: int = 24) -> void:
	text(value,Vector2(640-Retro.measure(value,size_value).x/2,y),size_value)

func title_card(value: String, rect: Rect2) -> void:
	draw_rect(rect,Color("153047"))
	draw_rect(rect,Color("728ba3"),false,1)
	var title_size = 17
	while title_size > 10 and Retro.measure(value,title_size).x > rect.size.x-12:
		title_size -= 1
	Retro.text(self,value,Vector2(rect.get_center().x-Retro.measure(value,title_size).x/2,rect.end.y-7),title_size,Color("e6edfa"))

func meter_gauge(actor: CharacterBody2D, rect: Rect2, mirrored: bool) -> void:
	draw_rect(rect,Color("08122e"))
	var inner = rect.grow(-3)
	var fill = inner
	fill.size.x *= clampf(actor.combat.meter/actor.combat.MAX_METER,0,1)
	if mirrored: fill.position.x += inner.size.x-fill.size.x
	draw_rect(fill,Color("174aff"))
	draw_rect(rect,Color("4258cb"),false,3)
	for section in range(1,3):
		var x = rect.position.x+rect.size.x*section/3.0
		draw_line(Vector2(x,rect.position.y),Vector2(x,rect.end.y),Color("4258cb"),3)

func round_circles(side: int) -> void:
	for index in range(fight.wins_required):
		var point = Vector2(510+index*26 if side == 0 else 770-index*26,94)
		if index < fight.wins[side]:
			draw_circle(point,7,Color("20ca79"),true,-1,false)
		else:
			draw_circle(point,7,Color("20ca79"),false,2,false)

func _draw() -> void:
	if not is_instance_valid(fight.player) or not is_instance_valid(fight.bot): return
	draw_rect(Rect2(0,0,1280,115),Color(0.02,0.04,0.08,0.83))
	text("1P / IRWIN STEVE",Vector2(40,32),23)
	text("IRWIN STEVE / CPU",Vector2(970,32),23,Color("ffc36e"))
	for i in range(2):
		var actor = fight.player if i == 0 else fight.bot
		var bar = Rect2(40 if i == 0 else 710,46,530,25)
		draw_rect(bar,Color("472832"))
		var fill = bar
		fill.size.x *= actor.health/100
		if i == 1: fill.position.x += bar.size.x-fill.size.x
		draw_rect(fill,Color("d54648"))
		draw_rect(bar,Color("b3c7c4"),false,2)
		if fill.size.x > 4: draw_line(fill.position+Vector2(2,4),Vector2(fill.end.x-2,fill.position.y+4),Color("e87769"),2)
		round_circles(i)
	center(str(int(ceil(fight.remaining_time))),75,36)
	title_card(fight.player_title,Rect2(40,82,100,26))
	title_card(fight.bot_title,Rect2(1140,82,100,26))
	meter_gauge(fight.player,Rect2(160,82,310,26),false)
	meter_gauge(fight.bot,Rect2(810,82,310,26),true)
	if fight.round_state == &"countdown":
		center(str(int(ceil(fight.countdown))),300,64)
	if fight.round_state == &"round_end":
		draw_rect(Rect2(300,240,680,90),Color(0.02,0.04,0.08,0.88))
		center(fight.result_text,297,28)
	if fight.round_state in [&"paused",&"result"]:
		draw_rect(Rect2(0,0,1280,720),Color(0.01,0.03,0.07,0.85))
		draw_rect(Rect2(390,190,500,410),Color("0d2440"))
		center("PAUSED" if fight.round_state == &"paused" else fight.result_text,242,32)
		var labels = options()
		for i in range(labels.size()):
			if i == selected: draw_rect(ROWS[i],Color("245577"))
			center(labels[i],ROWS[i].position.y+30,23)

