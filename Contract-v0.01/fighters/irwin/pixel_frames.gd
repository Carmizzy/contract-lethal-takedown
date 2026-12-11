extends RefCounted

# Original 96x96 pixel raster rig; related moves share keyed pose families.
static var cache: Dictionary = {}
const INK = Color("141827")
const SKIN_DARK = Color("8f4938")
const SKIN = Color("cb7851")
const SKIN_LIGHT = Color("f2b479")
const OLIVE_DARK = Color("323a2b")
const OLIVE = Color("5b6540")
const OLIVE_LIGHT = Color("92905b")
const LEATHER = Color("754a32")
const LEATHER_LIGHT = Color("b4824c")
const GOLD = Color("ecc175")
const STEEL = Color("a8c6cc")

static func rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for py in range(maxi(0,y),mini(img.get_height(),y+h)):
		for px in range(maxi(0,x),mini(img.get_width(),x+w)): img.set_pixel(px,py,color)

static func oval(img: Image, point: Vector2, radius: Vector2, color: Color) -> void:
	for y in range(maxi(0,int(point.y-radius.y)),mini(img.get_height(),int(point.y+radius.y)+1)):
		for x in range(maxi(0,int(point.x-radius.x)),mini(img.get_width(),int(point.x+radius.x)+1)):
			if Vector2((x-point.x)/radius.x,(y-point.y)/radius.y).length_squared() <= 1.05: img.set_pixel(x,y,color)

static func line(img: Image, a: Vector2, b: Vector2, width: float, color: Color) -> void:
	var steps = maxi(1,int(maxf(abs(a.x-b.x),abs(a.y-b.y))))
	for index in range(steps+1): oval(img,a.lerp(b,float(index)/steps).round(),Vector2.ONE*maxf(0.6,width*0.5),color)

static func poly(img: Image, points: Array, color: Color) -> void:
	var shape = PackedVector2Array(points)
	var box = Rect2(shape[0],Vector2.ZERO)
	for point in shape: box = box.expand(point)
	for y in range(maxi(0,int(box.position.y)),mini(img.get_height(),int(box.end.y)+1)):
		for x in range(maxi(0,int(box.position.x)),mini(img.get_width(),int(box.end.x)+1)):
			if Geometry2D.is_point_in_polygon(Vector2(x+0.5,y+0.5),shape): img.set_pixel(x,y,color)

static func limb(img: Image, a: Vector2, b: Vector2, width: float, shadow: Color, fill: Color, light: Color) -> void:
	line(img,a,b,width+2,INK)
	line(img,a,b,width,shadow)
	line(img,a+Vector2(1,-1),b+Vector2(1,-1),maxf(1,width-2),fill)
	line(img,a+Vector2(1,-2),a.lerp(b,0.7)+Vector2(1,-2),maxf(1,width-5),light)

static func v(x: float, y: float) -> Vector2:
	return Vector2(x+16,y).round()

static func frame(family: String = "idle", index: int = 0) -> Texture2D:
	index = posmod(index,8)
	var key = family+":"+str(index)
	if cache.has(key): return cache[key]
	var posture = ""
	if family.begins_with("crouch_"):
		posture = "crouch"
		family = family.trim_prefix("crouch_")
	elif family.begins_with("air_"):
		posture = "air"
		family = family.trim_prefix("air_")
	var img = Image.create(96,96,false,Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	var stroke: float = [0.0,-0.25,-0.6,0.7,1.0,0.6,0.25,0.0][index]
	var bob = round(sin(index*TAU/8.0)) if family in ["idle","walk"] else 0.0
	var head = v(34,18+bob)
	var shoulder = v(30,31+bob)
	var rear_shoulder = v(40,31+bob)
	var hip = v(32,57)
	var front_elbow = v(19,43+bob)
	var wrist = v(31,51+bob)
	var rear_elbow = v(49,40+bob)
	var rear_wrist = v(51,32+bob)
	var knee = v(21,74)
	var foot = v(15,91)
	var rear_knee = v(42,74)
	var rear_foot = v(48,90)
	var knife = true
	if family == "walk":
		var stride = sin(index*TAU/8.0)*9
		knee.x += stride*0.5
		foot.x += stride
		rear_knee.x -= stride*0.5
		rear_foot.x -= stride
		foot.y -= maxf(0,stride*0.45)
		rear_foot.y -= maxf(0,-stride*0.45)
		wrist.x -= stride*0.4
		rear_wrist.x += stride*0.4
	elif family in ["crouch","sweep"]:
		head.y += 22
		shoulder.y += 22
		rear_shoulder.y += 22
		hip.y += 13
		front_elbow.y += 15
		wrist.y += 17
		rear_elbow.y += 19
		rear_wrist.y += 22
		knee = v(13,80)
		rear_knee = v(47,80)
		if family == "sweep":
			rear_knee = v(50+stroke*8,79-stroke*6)
			rear_foot = v(53+stroke*19,90-stroke*13)
	elif family == "jump":
		knee = v(24,68)
		foot = v(29,78)
		rear_knee = v(45,63)
		rear_foot = v(48,75)
	elif family in ["dash","pounce"]:
		head += Vector2(7,-5)
		shoulder += Vector2(5,-3)
		rear_shoulder += Vector2(5,-3)
		wrist += Vector2(10,-7)
		foot.x -= 8
		rear_foot.x += 8
		if family == "pounce":
			head.x += stroke*4
			wrist += Vector2(stroke*23,stroke*-10)
	elif family in ["guard","parry"]:
		front_elbow = v(22,33)
		wrist = v(38,20)
		rear_elbow = v(43,32)
		rear_wrist = v(47,23)
		knife = false
	elif family == "hurt":
		var recoil: float = [0.35,0.7,1.0,1.0,0.8,0.5,0.2,0.0][index]
		head += Vector2(-10*recoil,-3*recoil)
		shoulder += Vector2(-7*recoil,-2*recoil)
		rear_shoulder += Vector2(-5*recoil,-2*recoil)
		hip.x -= 2*recoil
		front_elbow += Vector2(-6*recoil,2*recoil)
		wrist += Vector2(-15*recoil,-5*recoil)
		rear_elbow += Vector2(3*recoil,3*recoil)
		rear_wrist += Vector2(-5*recoil,10*recoil)
		knee += Vector2(-3*recoil,2*recoil)
		rear_knee += Vector2(-2*recoil,2*recoil)
	elif family in ["knife","slash","throw_knife"]:
		shoulder.x += stroke*4
		head.x += stroke*3
		front_elbow = v(26+stroke*16,41-stroke*4)
		wrist = v(33+stroke*27,49-stroke*12)
		if family == "slash": wrist.y -= stroke*14
		if family == "throw_knife":
			wrist = v(35+stroke*29,28-stroke*6)
			knife = stroke < 0.8
	elif family in ["kick","heavy","knee"]:
		knife = false
		wrist = v(27,31)
		front_elbow = v(18,40)
		rear_knee = v(42+stroke*14,74-stroke*25)
		rear_foot = v(48+stroke*24,90-stroke*(46 if family == "heavy" else 37))
		if family == "knee": rear_foot = rear_knee+Vector2(-6,13)
		head.x -= stroke*3
	elif family == "elbow":
		front_elbow = v(23+stroke*28,40-stroke*12)
		wrist = front_elbow+Vector2(-8,-11)
		knife = false
	elif family in ["grab","throw"]:
		front_elbow = v(28+stroke*16,39-stroke*4)
		wrist = v(36+stroke*24,38-stroke*12)
		rear_wrist = v(50+stroke*13,28-stroke*6)
		knife = false
	elif family in ["didgeridoo","fury","armor"]:
		front_elbow = v(27+stroke*10,38)
		wrist = v(40+stroke*7,29)
		rear_wrist = v(54,38)
		knife = false
	if posture == "crouch" and family != "sweep":
		head.y += 22
		shoulder.y += 22
		rear_shoulder.y += 22
		hip.y += 13
		front_elbow.y += 17
		wrist.y += 17
		rear_elbow.y += 19
		rear_wrist.y += 19
		knee = v(13,80)
		foot = v(15,91)
		rear_knee = v(47,80)
		rear_foot = v(48,90)
	elif posture == "air":
		knee = v(24,68)
		foot = v(29,78)
		rear_knee.y -= 10
		rear_foot.y -= 14
	var pipe_top = v(43,2)
	var pipe_bottom = v(13,68)
	if family in ["didgeridoo","fury"]:
		pipe_top = v(43,24)
		pipe_bottom = v(74,62)
	line(img,pipe_top,pipe_bottom,7,INK)
	line(img,pipe_top,pipe_bottom,5,LEATHER)
	line(img,pipe_top+Vector2(-1,0),pipe_bottom+Vector2(-1,0),1,GOLD)
	for part in [0.15,0.45,0.75]:
		var band = pipe_top.lerp(pipe_bottom,part)
		line(img,band+Vector2(-3,-1),band+Vector2(3,2),2,Color("d9653b"))
	limb(img,hip+Vector2(7,0),rear_knee,10,OLIVE_DARK,OLIVE,OLIVE_LIGHT)
	limb(img,rear_knee,rear_foot,8,OLIVE_DARK,OLIVE,OLIVE_LIGHT)
	limb(img,rear_shoulder,rear_elbow,9,SKIN_DARK,SKIN,SKIN_LIGHT)
	limb(img,rear_elbow,rear_wrist,7,SKIN_DARK,SKIN,SKIN_LIGHT)
	oval(img,rear_wrist,Vector2(4,4),INK)
	oval(img,rear_wrist+Vector2(1,-1),Vector2(3,2),LEATHER)
	poly(img,[shoulder+Vector2(-7,-4),rear_shoulder+Vector2(5,-3),hip+Vector2(11,4),hip+Vector2(-11,3)],INK)
	poly(img,[shoulder+Vector2(-5,-2),rear_shoulder+Vector2(3,-1),hip+Vector2(8,2),hip+Vector2(-9,1)],OLIVE)
	poly(img,[shoulder+Vector2(6,-3),rear_shoulder+Vector2(-2,0),hip+Vector2(2,-5)],SKIN)
	line(img,head+Vector2(-2,6),shoulder+Vector2(6,-3),7,SKIN_DARK)
	line(img,head+Vector2(-1,5),shoulder+Vector2(7,-3),5,SKIN_LIGHT)
	line(img,shoulder+Vector2(-3,0),hip+Vector2(-6,-1),2,LEATHER_LIGHT)
	line(img,shoulder+Vector2(2,2),hip+Vector2(-2,-2),1,GOLD)
	for clasp in range(3): rect(img,int(shoulder.x-4),int(shoulder.y+6+clasp*6),2,2,GOLD)
	line(img,shoulder+Vector2(7,-2),shoulder+Vector2(10,6),1,GOLD)
	line(img,shoulder+Vector2(10,6),rear_shoulder+Vector2(1,0),1,GOLD)
	rect(img,int(shoulder.x+10),int(shoulder.y+6),1,4,Color("fff0be"))
	rect(img,int(hip.x-10),int(hip.y-3),22,4,LEATHER)
	rect(img,int(hip.x),int(hip.y-3),5,4,GOLD)
	limb(img,hip+Vector2(-6,0),knee,11,OLIVE_DARK,OLIVE,OLIVE_LIGHT)
	limb(img,knee,foot,8,OLIVE_DARK,OLIVE,OLIVE_LIGHT)
	oval(img,knee,Vector2(4,5),OLIVE_LIGHT)
	rect(img,int(hip.x-12),int(hip.y+6),5,8,OLIVE_DARK)
	rect(img,int(hip.x-11),int(hip.y+6),4,2,OLIVE_LIGHT)
	for end in [rear_foot,foot]:
		poly(img,[end+Vector2(-5,-4),end+Vector2(3,-4),end+Vector2(7,0),end+Vector2(7,3),end+Vector2(-6,3)],INK)
		rect(img,int(end.x-4),int(end.y-3),7,5,LEATHER)
		rect(img,int(end.x+2),int(end.y),4,2,LEATHER_LIGHT)
		for y in range(3): rect(img,int(end.x-2),int(end.y-3+y*2),3,1,GOLD)
	oval(img,head,Vector2(7,9),INK)
	poly(img,[head+Vector2(-5,-6),head+Vector2(5,-6),head+Vector2(7,0),head+Vector2(10,2),head+Vector2(5,4),head+Vector2(4,8),head+Vector2(-3,7)],SKIN)
	rect(img,int(head.x),int(head.y-3),5,3,SKIN_LIGHT)
	rect(img,int(head.x+4),int(head.y-2),3,1,INK)
	rect(img,int(head.x+5),int(head.y+5),3,1,INK)
	line(img,head+Vector2(-5,-2),head+Vector2(-8,8),4,LEATHER)
	poly(img,[head+Vector2(-10,-9),head+Vector2(-7,-14),head+Vector2(6,-13),head+Vector2(10,-7),head+Vector2(17,-4),head+Vector2(15,-1),head+Vector2(-16,-5)],INK)
	poly(img,[head+Vector2(-9,-9),head+Vector2(-6,-12),head+Vector2(5,-11),head+Vector2(8,-6),head+Vector2(15,-4),head+Vector2(13,-3),head+Vector2(-13,-6)],LEATHER)
	line(img,head+Vector2(-6,-10),head+Vector2(4,-9),1,LEATHER_LIGHT)
	line(img,head+Vector2(-8,-7),head+Vector2(7,-5),1,GOLD)
	for tooth in range(4): rect(img,int(head.x-7+tooth*4),int(head.y-8+tooth/2),1,3,Color("fff0be"))
	# Eyes are placed below the brim so the face remains readable.
	rect(img,int(head.x+3),int(head.y),4,1,SKIN_DARK)
	rect(img,int(head.x+5),int(head.y+1),2,1,INK)
	rect(img,int(head.x+6),int(head.y+5),3,1,INK)
	oval(img,head+Vector2(-3,1),Vector2(2,3),SKIN_LIGHT)
	limb(img,shoulder,front_elbow,11,SKIN_DARK,SKIN,SKIN_LIGHT)
	limb(img,front_elbow,wrist,8,SKIN_DARK,SKIN,SKIN_LIGHT)
	var band = shoulder.lerp(front_elbow,0.35)
	line(img,band+Vector2(-4,-1),band+Vector2(4,1),4,Color("244c88"))
	rect(img,int(band.x-4),int(band.y-2),3,2,Color("eee7ca"))
	rect(img,int(band.x-3),int(band.y-2),1,3,Color("c33f43"))
	rect(img,int(band.x+2),int(band.y),1,1,Color("eee7ca"))
	oval(img,wrist,Vector2(4,4),INK)
	oval(img,wrist+Vector2(1,-1),Vector2(3,2),LEATHER_LIGHT)
	if knife:
		line(img,wrist,wrist+Vector2(4,1),3,LEATHER)
		line(img,wrist+Vector2(4,-2),wrist+Vector2(4,4),1,GOLD)
		poly(img,[wrist+Vector2(5,-1),wrist+Vector2(19,1),wrist+Vector2(12,4),wrist+Vector2(5,3)],INK)
		poly(img,[wrist+Vector2(5,0),wrist+Vector2(17,1),wrist+Vector2(11,3),wrist+Vector2(5,2)],STEEL)
		line(img,wrist+Vector2(5,0),wrist+Vector2(12,1),1,Color("f3f0d6"))
	if family == "knockdown":
		img.rotate_90(CLOCKWISE)
		img.flip_y()
	var texture = ImageTexture.create_from_image(img)
	cache[key] = texture
	return texture

static func family_for(move: Dictionary) -> String:
	var name_value: String = move.get("name","")
	var family = "knife"
	if move.get("effect","") == "armor": family = "armor"
	elif move.get("effect","") in ["flame","soundwave"]: family = "didgeridoo"
	elif move.get("effect","") == "fury": family = "fury"
	elif move.get("effect","") in ["returning_knife","knives"]: family = "throw_knife"
	elif move.get("effect","") in ["grab","tackle"]: family = "grab"
	elif name_value.contains("Sweep") or name_value.contains("Ground") or name_value.contains("Leg Breaker"): family = "sweep"
	elif name_value.contains("Elbow"): family = "elbow"
	elif name_value.contains("Knee"): family = "knee"
	elif name_value.contains("Heavy") or name_value.contains("Stomp") or name_value.contains("Heel"): family = "heavy"
	elif name_value.contains("Kick"): family = "kick"
	elif name_value.contains("Dingo") or name_value.contains("Pounce"): family = "pounce"
	elif move.get("rank",1) >= 3: family = "slash"
	if move.get("group","") == "down" and family != "sweep": family = "crouch_"+family
	elif str(move.get("group","")).begins_with("air"): family = "air_"+family
	return family
