extends RefCounted

# Authored 5x7 bitmap alphabet. No system font or smoothing is used at runtime.
static var cache: Dictionary = {}
static var land_texture: Texture2D
const GLYPHS = {
"A":[14,17,17,31,17,17,17],"B":[30,17,17,30,17,17,30],"C":[14,17,16,16,16,17,14],"D":[30,17,17,17,17,17,30],
"E":[31,16,16,30,16,16,31],"F":[31,16,16,30,16,16,16],"G":[14,17,16,23,17,17,15],"H":[17,17,17,31,17,17,17],
"I":[14,4,4,4,4,4,14],"J":[7,2,2,2,18,18,12],"K":[17,18,20,24,20,18,17],"L":[16,16,16,16,16,16,31],
"M":[17,27,21,21,17,17,17],"N":[17,25,25,21,19,19,17],"O":[14,17,17,17,17,17,14],"P":[30,17,17,30,16,16,16],
"Q":[14,17,17,17,21,18,13],"R":[30,17,17,30,20,18,17],"S":[15,16,16,14,1,1,30],"T":[31,4,4,4,4,4,4],
"U":[17,17,17,17,17,17,14],"V":[17,17,17,17,17,10,4],"W":[17,17,17,21,21,21,10],"X":[17,17,10,4,10,17,17],
"Y":[17,17,10,4,4,4,4],"Z":[31,1,2,4,8,16,31],"0":[14,17,19,21,25,17,14],"1":[4,12,4,4,4,4,14],
"2":[14,17,1,2,4,8,31],"3":[30,1,1,14,1,1,30],"4":[2,6,10,18,31,2,2],"5":[31,16,16,30,1,1,30],
"6":[14,16,16,30,17,17,14],"7":[31,1,2,4,8,8,8],"8":[14,17,17,14,17,17,14],"9":[14,17,17,15,1,1,14],
" ":[0,0,0,0,0,0,0],".":[0,0,0,0,0,12,12],":":[0,12,12,0,12,12,0],"/":[1,2,2,4,8,8,16],
"- ":[0,0,0,31,0,0,0],"-":[0,0,0,31,0,0,0],"+":[0,4,4,31,4,4,0],"|":[4,4,4,4,4,4,4],
"(":[2,4,8,8,8,4,2],")":[8,4,2,2,2,4,8],"[":[14,8,8,8,8,8,14],"]":[14,2,2,2,2,2,14],
"<":[1,2,4,8,4,2,1],">":[16,8,4,2,4,8,16],"!":[4,4,4,4,4,0,4],"?":[14,17,1,2,4,0,4],
"=":[0,31,0,31,0,0,0],"_ ":[0,0,0,0,0,0,31],"_":[0,0,0,0,0,0,31],",":[0,0,0,0,0,4,8],
"#":[10,31,10,10,31,10,0],"%":[17,2,4,8,16,17,0],"'":[4,4,8,0,0,0,0],"*":[0,21,14,31,14,21,0]
}

static func normalized(value: String) -> String:
	return value.to_upper().replace("—","-").replace("–","-").replace("→",">").replace("×","X").replace("…","...")

static func world_map() -> Texture2D:
	if land_texture != null: return land_texture
	# Rasterize the vendored geographic polygons directly on a native pixel grid.
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://assets/ui/ne_110m_land.geojson"))
	var img = Image.create(275,135,false,Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	for feature in data.features:
		var geometry = feature.geometry
		var polygons = geometry.coordinates if geometry.type == "MultiPolygon" else [geometry.coordinates]
		for polygon in polygons:
			for ring_index in range(polygon.size()):
				var points: Array[Vector2] = []
				for coordinate in polygon[ring_index]: points.append(Vector2((float(coordinate[0])+180)/360*275,(90-float(coordinate[1]))/180*135))
				for y in range(135):
					var crossings: Array[float] = []
					for index in range(points.size()):
						var a = points[index]
						var b = points[(index+1)%points.size()]
						if (a.y <= y+0.5 and b.y > y+0.5) or (b.y <= y+0.5 and a.y > y+0.5): crossings.append(a.x+(y+0.5-a.y)*(b.x-a.x)/(b.y-a.y))
					crossings.sort()
					for pair in range(0,crossings.size()-1,2):
						for x in range(maxi(0,int(ceil(crossings[pair]))),mini(275,int(ceil(crossings[pair+1])))):
							img.set_pixel(x,y,Color.WHITE if ring_index == 0 else Color.TRANSPARENT)
	land_texture = ImageTexture.create_from_image(img)
	return land_texture

static func measure(value: String, size_value: int) -> Vector2:
	var cell = maxi(1,int(round(size_value/10.0)))
	return Vector2(maxi(0,normalized(value).length()*6-1)*cell,7*cell)

static func bitmap(value: String) -> Texture2D:
	var key = normalized(value)
	if cache.has(key): return cache[key]
	var img = Image.create(maxi(1,key.length()*6-1),7,false,Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	for index in range(key.length()):
		var rows: Array = GLYPHS.get(key[index],GLYPHS["?"])
		for y in range(7):
			for x in range(5):
				if int(rows[y]) & (1<<(4-x)): img.set_pixel(index*6+x,y,Color.WHITE)
	var texture = ImageTexture.create_from_image(img)
	cache[key] = texture
	return texture

static func text(canvas: CanvasItem, value: String, point: Vector2, size_value: int = 20, color: Color = Color("b7d5de")) -> void:
	if value.is_empty(): return
	var dimensions = measure(value,size_value)
	canvas.draw_texture_rect(bitmap(value),Rect2(point.round()-Vector2(0,dimensions.y),dimensions),false,color)

static func panel(canvas: CanvasItem, box: Rect2, fill: Color = Color("10243a"), border: Color = Color("466781")) -> void:
	canvas.draw_rect(box,Color("050d1b"))
	canvas.draw_rect(box.grow(-4),fill)
	canvas.draw_rect(box.grow(-4),border,false,2)
	canvas.draw_line(box.position+Vector2(8,8),Vector2(box.end.x-8,box.position.y+8),border.lightened(0.15),2)
