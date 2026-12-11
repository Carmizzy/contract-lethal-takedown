extends Node2D

const Raster = preload("res://fighters/irwin/pixel_frames.gd")
const Retro = preload("res://scripts/retro_theme.gd")
static var cache: Dictionary = {}
var mode: String = "outpost"
var terminal_blend: float = 0
var elapsed: float = 0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

static func r(img: Image,x: int,y: int,w: int,h: int,color: String) -> void:
	Raster.rect(img,x,y,w,h,Color(color))

static func tree(img: Image,x: int,y: int,height: int,color: String) -> void:
	r(img,x-1,y-height,3,height,"253137")
	for tier in range(4):
		var top = Vector2(x,y-height+tier*height/6)
		var spread = 5+tier*3
		Raster.poly(img,[top,top+Vector2(-spread,height/3),top+Vector2(spread,height/3)],Color(color))

static func car(img: Image,x: int,y: int,color: String) -> void:
	Raster.poly(img,[Vector2(x,y),Vector2(x+4,y-8),Vector2(x+12,y-14),Vector2(x+31,y-14),Vector2(x+40,y-6),Vector2(x+46,y-4),Vector2(x+47,y+7),Vector2(x-1,y+7)],Color("091524"))
	r(img,x,y,46,6,color)
	Raster.poly(img,[Vector2(x+7,y-7),Vector2(x+14,y-12),Vector2(x+30,y-12),Vector2(x+36,y-6)],Color(color))
	r(img,x+14,y-10,8,5,"729ca4")
	r(img,x+25,y-10,7,5,"32536b")
	r(img,x+2,y,40,1,"729ca4")
	r(img,x+3,y+2,2,2,"e9c280")
	r(img,x+43,y+2,3,2,"b74c4b")
	for wheel_x in [x+9,x+36]:
		Raster.oval(img,Vector2(wheel_x,y+5),Vector2(5,5),Color("091524"))
		Raster.oval(img,Vector2(wheel_x,y+5),Vector2(2,2),Color("577382"))

static func texture(scene_mode: String) -> Texture2D:
	if cache.has(scene_mode): return cache[scene_mode]
	var img = Image.create(320,180,false,Image.FORMAT_RGBA8)
	img.fill(Color("081326"))
	for band in range(5): r(img,0,band*16,320,16,["081326","101b32","192844","263652","31445c"][band])
	var rng = RandomNumberGenerator.new()
	rng.seed = 66
	for index in range(65): r(img,rng.randi_range(0,319),rng.randi_range(0,65),1,1,"7895a4")
	Raster.oval(img,Vector2(227,28),Vector2(11,11),Color("cfdbbf"))
	Raster.oval(img,Vector2(223,26),Vector2(3,4),Color("a9bda9"))
	for index in range(28): tree(img,index*13-7,96,rng.randi_range(22,65),"1a3040")
	for index in range(19): tree(img,index*19,109,rng.randi_range(35,60),"102534")
	if scene_mode == "motel":
		r(img,0,69,259,44,"686c62")
		for y in range(73,111,4): r(img,0,y,259,1,"414f50")
		Raster.poly(img,[Vector2(0,63),Vector2(247,63),Vector2(261,73),Vector2(0,73)],Color("1b2c40"))
		for y in range(63,72,2): r(img,0,y,254,1,"34455b")
		r(img,0,74,260,3,"142137")
		r(img,0,111,262,5,"263a45")
		r(img,0,116,320,64,"152439")
		for room in range(8):
			var x = 7+room*31
			r(img,x,79,7,33,"835344")
			for y in range(81,110,4): r(img,x,y,7,1,"603e39")
			r(img,x+8,85,10,25,"162535")
			r(img,x+9,86,8,23,"835c3c")
			r(img,x+14,98,1,2,"e6c082")
			r(img,x+20,86,10,13,"142137")
			r(img,x+21,87,8,11,"e6ab6a")
			r(img,x+25,87,1,11,"925b3e")
			r(img,x+1,79,3,3,"ffda90")
			r(img,x-2,82,9,1,"89816a")
		# Forward office on the right with neon trim.
		r(img,250,86,70,31,"565e5b")
		for y in range(89,116,4): r(img,250,y,70,1,"394c52")
		Raster.poly(img,[Vector2(246,78),Vector2(320,78),Vector2(320,89),Vector2(250,89)],Color("1b2c40"))
		for y in range(79,87,2): r(img,249,y,71,1,"34455b")
		r(img,250,89,70,2,"d76258")
		r(img,254,97,10,20,"142137")
		r(img,256,98,7,18,"80573d")
		r(img,271,96,40,17,"142137")
		r(img,273,98,36,13,"efa96b")
		r(img,290,98,1,13,"8f563e")
		r(img,270,114,43,2,"89917a")
		car(img,76,111,"7a404d")
		car(img,135,111,"38506e")
		car(img,191,112,"3c6a83")
		# Contract van.
		r(img,16,88,45,31,"102034")
		r(img,17,89,43,27,"839ba0")
		r(img,20,94,35,9,"203a58")
		r(img,20,94,35,2,"577c92")
		r(img,37,91,1,21,"bfd0b9")
		r(img,17,108,42,4,"b4c4ad")
		for wheel in [25,53]: Raster.oval(img,Vector2(wheel,116),Vector2(5,5),Color("091524"))
		for line_x in [27,65,105,147,189,231,272]:
			r(img,line_x,123,1,12,"587c85")
			r(img,line_x-3,135,7,1,"344c64")
		for index in range(75):
			r(img,rng.randi_range(0,319),rng.randi_range(123,179),rng.randi_range(1,5),1,"20344c" if index%2 else "29415b")
		r(img,276,33,3,45,"647581")
		r(img,250,35,57,17,"182537")
		r(img,252,37,53,13,"87414b")
		# Roadside drum and pixels of fire.
		r(img,311,118,7,11,"263e49")
		r(img,312,116,5,4,"f0be71")
		r(img,314,113,2,4,"f9e5a0")
	elif scene_mode == "terminal":
		img.fill(Color("182b33"))
		for y in range(0,144,8):
			r(img,0,y,320,2,"263d43")
			for x in range((y%16)*2,320,32): r(img,x,y,1,8,"0e202d")
		r(img,0,143,320,37,"0d1d2b")
		for x in range(0,320,26): r(img,x,147,1,33,"233640")
		r(img,65,23,255,149,"060f1d")
		r(img,67,25,251,143,"5a665d")
		r(img,69,27,247,139,"263c46")
		r(img,71,28,244,136,"0c1a2d")
		r(img,76,168,231,4,"111f2d")
		r(img,11,26,47,45,"0b1b27")
		r(img,14,29,41,39,"59675d")
		for index in range(14): r(img,18,index*2+32,rng.randi_range(8,33),1,"9f9e79")
		r(img,15,82,40,28,"384c46")
		for x in [18,48]: r(img,x,82,2,28,"162c33")
		r(img,22,91,23,6,"7b8261")
		r(img,8,117,47,26,"3c5048")
		r(img,9,121,45,2,"71806a")
		r(img,48,65,8,12,"071827")
		r(img,50,66,4,3,"d56d4b")
		r(img,50,72,4,3,"679970")
	else:
		r(img,0,137,320,43,"182b35")
		Raster.poly(img,[Vector2(57,92),Vector2(81,61),Vector2(231,61),Vector2(254,92)],Color("071526"))
		Raster.poly(img,[Vector2(66,89),Vector2(85,66),Vector2(228,66),Vector2(245,89)],Color("34434b"))
		for y in range(68,89,4): r(img,79,y,152,1,"58605a")
		r(img,68,91,178,56,"46534b")
		for y in range(95,146,6): r(img,68,y,178,1,"263e3c")
		r(img,143,107,28,40,"142532")
		r(img,147,111,20,32,"354949")
		r(img,150,117,14,9,"83b6ac")
		r(img,164,133,1,3,"f0bc77")
		for x in [91,195]:
			r(img,x,107,24,24,"142532")
			r(img,x+3,110,18,18,"e5b67d")
			r(img,x+11,110,2,18,"485950")
			r(img,x+3,119,18,2,"485950")
		r(img,79,96,156,4,"273c3a")
		for x in [133,175]:
			r(img,x,103,3,3,"ffdf93")
			r(img,x-2,107,7,1,"8f9577")
		r(img,74,147,166,5,"677265")
		r(img,80,152,154,2,"334a48")
		for index in range(11): tree(img,index*35-9,156,rng.randi_range(45,90),"102734")
		r(img,39,139,21,18,"3e554a")
		r(img,40,143,19,1,"829477")
		car(img,222,151,"455955")
		for index in range(65): r(img,rng.randi_range(0,319),rng.randi_range(157,179),rng.randi_range(1,5),1,"2e4650")
	var result = ImageTexture.create_from_image(img)
	cache[scene_mode] = result
	return result

func _draw() -> void:
	draw_texture_rect(texture("motel" if mode == "motel" else "outpost"),Rect2(0,0,1280,720),false)
	if mode == "outpost" and terminal_blend > 0:
		draw_texture_rect(texture("terminal"),Rect2(0,0,1280,720),false,Color(1,1,1,terminal_blend))
	if mode == "motel":
		Retro.text(self,"MOTEL",Vector2(1020,190),32,Color("ffd19a") if int(elapsed*4)%12 != 0 else Color("bb7160"))
		Retro.text(self,"OFFICE",Vector2(1056,380),14,Color("f0d9a1"))
		Retro.text(self,"CONTRACT",Vector2(92,440),10,Color("8b4348"))
	else:
		Retro.text(self,"BLACK PINE",Vector2(420,388),20,Color("c5c4a5"))

