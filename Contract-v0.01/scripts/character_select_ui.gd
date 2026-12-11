extends Control

const Retro = preload("res://scripts/retro_theme.gd")
const Frames = preload("res://fighters/irwin/pixel_frames.gd")

signal slot_hovered(index: int)
signal slot_clicked(index: int)
signal back_clicked
var selected: int = 0
var selecting_bot: bool = false
var notice: String = ""
var font = SystemFont.new()
var title_font = SystemFont.new()
var stance: Texture2D
var world_map: Texture2D
var elapsed: float = 0
const SLOT_RECTS = [Rect2(462,188,168,207),Rect2(662,188,168,207),Rect2(462,414,168,204),Rect2(662,414,168,204)]
const CENTERS = [Vector2(546,291.5),Vector2(746,291.5),Vector2(546,516),Vector2(746,516)]
const PREVIEW_RECT = Rect2(34,144,266,440)
const TITLE_RECT = Rect2(354,25,572,80)

func _ready() -> void:
	font.font_names = PackedStringArray(["Consolas","Courier New"])
	title_font.font_names = PackedStringArray(["Impact","Arial Black"])
	stance = Frames.frame("idle",0)
	world_map = Retro.world_map()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	elapsed += delta
	stance = Frames.frame("idle",int(elapsed*8)%8)
	queue_redraw()

func set_selection(index: int) -> void:
	selected = index
	queue_redraw()

func set_selector(bot: bool) -> void:
	selecting_bot = bot
	queue_redraw()

func show_notice(value: String) -> void:
	notice = value
	queue_redraw()

func hide_notice() -> void:
	notice = ""
	queue_redraw()

func slot_at(point: Vector2) -> int:
	for i in range(SLOT_RECTS.size()):
		if SLOT_RECTS[i].has_point(point):
			return i
	return -1

func pointer(point: Vector2, clicked: bool) -> void:
	if not notice.is_empty():
		return
	if clicked and Rect2(1060,659,180,45).has_point(point):
		back_clicked.emit()
		return
	var index = slot_at(point)
	if index >= 0:
		if clicked:
			slot_clicked.emit(index)
		else:
			slot_hovered.emit(index)

func text(value: String, point: Vector2, size_value: int = 18, color: Color = Color("9dd5ed")) -> void:
	Retro.text(self,value,point,size_value,color)

func centered_text(value: String, center_x: float, baseline: float, size_value: int, color: Color) -> void:
	var width = Retro.measure(value,size_value).x
	text(value,Vector2(center_x-width*0.5,baseline),size_value,color)

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("040d22"))
	if world_map:
		draw_texture_rect(world_map,Rect2(95,73,1100,540),false,Color("16416b"))
	# Grid remains visible over land and through the translucent preview panel.
	for x in range(0,1280,20):
		draw_line(Vector2(x,0),Vector2(x,720),Color("102c4a"))
	for y in range(0,720,20):
		draw_line(Vector2(0,y),Vector2(1280,y),Color("102c4a"))
	draw_rect(Rect2(16,20,1248,651),Color("2375ad"),false,2)
	draw_rect(TITLE_RECT,Color("06162d"))
	var title_size = 50
	var title = "CHARACTER SELECT"
	var title_width = Retro.measure(title,title_size).x
	var title_baseline = TITLE_RECT.get_center().y+Retro.measure(title,title_size).y*0.5
	Retro.text(self,title,Vector2(TITLE_RECT.get_center().x-title_width*0.5,title_baseline),title_size,Color("c3e9ff"))
	text("GLOBAL CONTRACT NETWORK",Vector2(35,48),14)
	text("THREAT EXTRACTION / 1P",Vector2(35,71),14)
	text("CLASSIFIED / ALPHA",Vector2(1040,48),14)
	text("BUILD: V0.01",Vector2(1040,71),14)
	centered_text("VERSUS BOT — CHOOSE OPPONENT" if selecting_bot else "PLAYER 1 — CHOOSE YOUR CHARACTER",640,131,17,Color("f0d495") if selecting_bot else Color("9dd5ed"))
	draw_rect(PREVIEW_RECT,Color(0.5,0.53,0.56,0.24))
	draw_rect(PREVIEW_RECT,Color("617a91"),false,1)
	if stance:
		draw_texture_rect(stance,Rect2(PREVIEW_RECT.get_center().x-215,153,430,430),false)
	text("IRWIN STEVE",Vector2(38,612),29,Color("f0e2bc"))
	text("AUSTRALIA",Vector2(39,636),19,Color("42c6ea"))
	text("OUTBACK COMBAT / HUNTER",Vector2(39,656),15)
	centered_text("HUNTERS",546,177,25,Color("08c96a"))
	centered_text("TARGETS",746,177,25,Color("f12c40"))
	for i in range(SLOT_RECTS.size()):
		var slot: Rect2 = SLOT_RECTS[i]
		var center = slot.get_center()
		var color = (Color("ffc36e") if selecting_bot else Color("58e7ff")) if i == selected else Color("536c8c")
		draw_rect(slot,Color("0b2035"))
		if i == selected:
			draw_rect(slot.grow(3),Color(0.12,0.65,1.0,0.25+sin(elapsed*3)*0.08),false,5)
		if i == 0 and stance:
			var height = slot.size.y-14
			var width = height*stance.get_width()/stance.get_height()
			draw_texture_rect(stance,Rect2(center.x-width*0.5,slot.position.y+7,width,height),false)
		else:
			draw_circle(center-Vector2(0,29),18,Color("293f59"))
			draw_colored_polygon(PackedVector2Array([center+Vector2(-39,43),center+Vector2(-23,-4),center+Vector2(23,-4),center+Vector2(39,43)]),Color("293f59"))
			centered_text("LOCKED",center.x,slot.end.y-20,18,Color("7895b4"))
		draw_rect(slot,color,false,3)
		if i == selected:
			text("CPU" if selecting_bot else "1P",slot.position+Vector2(8,30),25,color)
	if selecting_bot:
		centered_text("1P: IRWIN STEVE",646,652,17,Color("9dd5ed"))
	text("FIELD DOSSIER",Vector2(1004,205),20)
	draw_line(Vector2(1000,214),Vector2(1240,214),Color("6486a2"))
	text("IRWIN STEVE",Vector2(1004,246),27,Color("e9d7ac"))
	text("ALIGNMENT: ANTIHERO",Vector2(1004,290),18)
	text("BOWIE KNIFE",Vector2(1004,334),18)
	text("THROWING KNIVES",Vector2(1004,366),18)
	text("DIDGERIDOO",Vector2(1004,398),18)
	draw_line(Vector2(1000,444),Vector2(1240,444),Color("6486a2"))
	text("SOME THINGS DESERVE",Vector2(1004,476),18)
	text("TO BE HUNTED.",Vector2(1004,503),18)
	text("D-PAD / STICK: SELECT     A: CONFIRM",Vector2(35,699),20)
	text("B: BACK",Vector2(1110,699),20)
	if not notice.is_empty():
		draw_rect(Rect2(0,0,1280,720),Color(0.01,0.03,0.07,0.9))
		draw_rect(Rect2(265,250,750,220),Color("0d2440"))
		draw_rect(Rect2(265,250,750,220),Color("56ceff"),false,3)
		var lines = notice.split("\n")
		for i in range(lines.size()):
			text(lines[i],Vector2(320,315+i*50),29,Color("d6edff"))
		text("B / ESC / CLICK TO RETURN",Vector2(397,432),20)

