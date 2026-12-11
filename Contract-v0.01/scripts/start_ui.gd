extends Control

const Retro = preload("res://scripts/retro_theme.gd")

var title_font = SystemFont.new()
var mono_font = SystemFont.new()
var elapsed: float = 0

func _ready() -> void:
	title_font.font_names = PackedStringArray(["Impact", "Arial Black"])
	mono_font.font_names = PackedStringArray(["Consolas", "Courier New"])
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func centered(value: String, y: float, font: Font, font_size: int, color: Color) -> void:
	var width = Retro.measure(value,font_size).x
	var pos = Vector2((1280-width)*0.5,y)
	Retro.text(self,value,pos+Vector2(4,4),font_size,Color("080b10"))
	Retro.text(self,value,pos,font_size,color)

func _draw() -> void:
	draw_rect(Rect2(340,59,600,107),Color(0.02,0.025,0.035,0.83))
	draw_rect(Rect2(340,59,600,107),Color("c6bdac"),false,3)
	centered("CONTRACT:",147,title_font,96,Color("e6deca"))
	centered("LETHAL TAKEDOWN",239,title_font,78,Color("e72b2e"))
	draw_line(Vector2(305,254),Vector2(975,254),Color("c52a2e"),4)
	var rng = RandomNumberGenerator.new()
	rng.seed = 66
	for i in range(65):
		var x = rng.randi_range(80,240)*4
		var y = rng.randi_range(44,60)*4
		draw_rect(Rect2(x,y,4,4),Color("131a20"))
	if fmod(elapsed,1.4) < 1.0:
		centered("PRESS START",588,mono_font,46,Color("f1c37c"))
	centered("FORWARD OPERATING STATION // BLACK PINE",630,mono_font,16,Color("b9c5ce"))
	centered("VER. 0.01 / 16-BIT EDITION",682,mono_font,20,Color("e1ddce"))

