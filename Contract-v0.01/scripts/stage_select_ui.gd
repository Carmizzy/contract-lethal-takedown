extends Control

const Retro = preload("res://scripts/retro_theme.gd")
const Scenery = preload("res://scripts/retro_scenery.gd")

signal slot_hovered(index: int)
signal slot_clicked(index: int)
signal back_clicked
const SLOT_RECTS = [Rect2(45,190,250,145),Rect2(45,360,250,145)]
var selected: int = 0
var notice: String = ""
var font = SystemFont.new()
var title_font = SystemFont.new()
var preview: Texture2D
var world_map: Texture2D

func _ready() -> void:
	font.font_names = PackedStringArray(["Consolas","Courier New"])
	title_font.font_names = PackedStringArray(["Impact","Arial Black"])
	preview = Scenery.texture("motel")
	world_map = Retro.world_map()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = MOUSE_FILTER_IGNORE

func set_selection(index: int) -> void:
	selected = index
	queue_redraw()

func show_notice(value: String) -> void:
	notice = value
	queue_redraw()

func hide_notice() -> void:
	notice = ""
	queue_redraw()

func slot_at(point: Vector2) -> int:
	for i in range(SLOT_RECTS.size()):
		if SLOT_RECTS[i].has_point(point): return i
	return -1

func pointer(point: Vector2, clicked: bool) -> void:
	if not notice.is_empty(): return
	if clicked and Rect2(1060,659,180,45).has_point(point):
		back_clicked.emit()
		return
	var index = slot_at(point)
	if index >= 0:
		if clicked: slot_clicked.emit(index)
		else: slot_hovered.emit(index)

func text(value: String, point: Vector2, size_value: int = 20, color: Color = Color("9dd5ed")) -> void:
	Retro.text(self,value,point,size_value,color)

func centered(value: String, x: float, y: float, size_value: int = 20, color: Color = Color("9dd5ed")) -> void:
	text(value,Vector2(x-Retro.measure(value,size_value).x/2,y),size_value,color)

func image_cover(texture: Texture2D, destination: Rect2) -> void:
	var source_size = Vector2(texture.get_size())
	var factor = maxf(destination.size.x/source_size.x,destination.size.y/source_size.y)
	var crop_size = destination.size/factor
	draw_texture_rect_region(texture,destination,Rect2((source_size-crop_size)*0.5,crop_size))

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("040d22"))
	if world_map: draw_texture_rect(world_map,Rect2(95,73,1100,540),false,Color("102e4d"))
	for x in range(0,1280,20): draw_line(Vector2(x,0),Vector2(x,720),Color("102546"))
	for y in range(0,720,20): draw_line(Vector2(0,y),Vector2(1280,y),Color("102546"))
	draw_rect(Rect2(16,20,1248,651),Color("2375ad"),false,2)
	draw_rect(Rect2(354,25,572,80),Color("06162d"))
	var title_width = Retro.measure("STAGE SELECT",50).x
	Retro.text(self,"STAGE SELECT",Vector2(640-title_width/2,85),50,Color("c3e9ff"))
	text("GLOBAL CONTRACT NETWORK",Vector2(35,48),14)
	text("CLASSIFIED / ALPHA",Vector2(1040,48),14)
	centered("1P: IRWIN STEVE   VS   BOT: IRWIN STEVE",640,145,21)
	text("AVAILABLE STAGES",Vector2(45,175),18)
	for i in range(SLOT_RECTS.size()):
		var slot: Rect2 = SLOT_RECTS[i]
		draw_rect(slot,Color("0b2035"))
		if i == 0 and preview:
			image_cover(preview,slot)
			draw_rect(Rect2(slot.position+Vector2(0,110),Vector2(250,35)),Color(0.02,0.06,0.12,0.88))
			text("MOTEL",slot.position+Vector2(14,135),24,Color("f0e2bc"))
		else:
			centered("LOCKED",slot.get_center().x,slot.get_center().y,25,Color("7f95ae"))
			centered("COMING SOON",slot.get_center().x,slot.get_center().y+29,16,Color("7f95ae"))
		draw_rect(slot,Color("58e7ff") if selected == i else Color("536c8c"),false,3)
	var display = Rect2(360,190,860,430)
	draw_rect(display,Color("0b2035"))
	if selected == 0 and preview:
		image_cover(preview,display)
		text("MOTEL",Vector2(360,656),32,Color("f0e2bc"))
	else:
		centered("CLASSIFIED STAGE",display.get_center().x,365,32,Color("7f95ae"))
		centered("LOCKED",display.get_center().x,412,24,Color("7f95ae"))
		text("LOCKED",Vector2(360,656),32,Color("7f95ae"))
	draw_rect(display,Color("536c8c"),false,2)
	text("D-PAD / STICK: SELECT     A: CONFIRM",Vector2(35,699),20)
	text("B: BACK",Vector2(1110,699),20)
	if not notice.is_empty():
		draw_rect(Rect2(0,0,1280,720),Color(0.01,0.03,0.07,0.9))
		draw_rect(Rect2(265,250,750,220),Color("0d2440"))
		draw_rect(Rect2(265,250,750,220),Color("56ceff"),false,3)
		var lines = notice.split("\n")
		for i in range(lines.size()): centered(lines[i],640,315+i*50,29,Color("d6edff"))
		centered("B / ESC / CLICK TO RETURN",640,432,20)

