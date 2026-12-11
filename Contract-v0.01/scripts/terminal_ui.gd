extends Control

const Retro = preload("res://scripts/retro_theme.gd")

signal row_hovered(index: int)
signal row_clicked(index: int)
const OPTIONS = ["Single-player", "Multiplayer", "Characters", "Options", "Credits", "Exit"]
var selected: int = 0
var placeholder: String = ""
var font = SystemFont.new()
var map_texture: Texture2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map_texture = Retro.world_map()
	font.font_names = PackedStringArray(["Consolas", "Courier New"])
	queue_redraw()

func set_selection(index: int) -> void:
	selected = index
	queue_redraw()

func show_placeholder(option: String) -> void:
	placeholder = option
	queue_redraw()

func hide_placeholder() -> void:
	placeholder = ""
	queue_redraw()

func pointer(point: Vector2, clicked: bool) -> void:
	if not placeholder.is_empty():
		return
	for i in range(6):
		if Rect2(316,132+i*30,300,29).has_point(point):
			if clicked:
				row_clicked.emit(i)
			else:
				row_hovered.emit(i)
			return

func text(value: String, point: Vector2, font_size: int, color: Color) -> void:
	Retro.text(self,value,point,font_size,color)

func _draw() -> void:
	draw_rect(Rect2(0,0,640,360),Color("071725"))
	for x in range(0,640,20):
		draw_line(Vector2(x,0),Vector2(x,360),Color("102a3a"))
	for y in range(0,360,20):
		draw_line(Vector2(0,y),Vector2(640,y),Color("102a3a"))
	draw_rect(Rect2(12,12,616,336),Color("356178"),false,2)
	text("CONTRACT:",Vector2(230,55),40,Color("e2ddcb"))
	text("LETHAL TAKEDOWN",Vector2(202,94),34,Color("ee3839"))
	draw_line(Vector2(202,102),Vector2(613,102),Color("b52c35"),2)
	text("TACTICAL OPERATIONS / 01",Vector2(25,36),12,Color("7db4cc"))
	draw_rect(Rect2(25,58,167,174),Color("0c2031"))
	draw_texture_rect(map_texture,Rect2(25,82,167,82),false,Color("6d9582"))
	text("OPERATIONS MAP",Vector2(34,74),12,Color("abd0df"))
	text("AUSTRALIA / HUNTER",Vector2(31,197),12,Color("d1b46a"))
	text("IRWIN STEVE",Vector2(31,216),12,Color("abd0df"))
	draw_rect(Rect2(164,134,4,4),Color("ee3839"))
	draw_rect(Rect2(25,58,167,174),Color("487184"),false)
	text("FOB // BLACK PINE",Vector2(25,251),13,Color("abd0df"))
	text("CONTAINMENT: ACTIVE",Vector2(25,273),12,Color("d1b46a"))
	text("UPLINK: SECURE",Vector2(25,294),12,Color("abd0df"))
	text("CLASSIFIED / LEVEL 04",Vector2(25,322),11,Color("7d9baa"))
	for i in range(6):
		var y = 132+i*30
		if i == selected:
			draw_rect(Rect2(316,y,300,29),Color("b92132"))
			draw_colored_polygon(PackedVector2Array([Vector2(301,y+7),Vector2(311,y+15),Vector2(301,y+23)]),Color("fff0d0"))
		text(OPTIONS[i],Vector2(328,y+22),22,Color("fff0da") if i == selected else Color("9bb1c6"))
	text("VER. 0.01",Vector2(515,337),14,Color("9bb1c6"))
	if not placeholder.is_empty():
		draw_rect(Rect2(0,0,640,360),Color(0.01,0.025,0.04,0.88))
		draw_rect(Rect2(90,105,460,148),Color("142a38"))
		draw_rect(Rect2(90,105,460,148),Color("c42e38"),false,3)
		text(placeholder.to_upper(),Vector2(115,142),20,Color("c7d0d5"))
		text("COMING SOON",Vector2(155,190),36,Color("ec3c40"))
		text("B / ESC / CLICK TO DISMISS",Vector2(151,228),16,Color("9bb1c6"))
	for y in range(0,360,3):
		draw_line(Vector2(0,y),Vector2(640,y),Color(0,0,0,0.13))

