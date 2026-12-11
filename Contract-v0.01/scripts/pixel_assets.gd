extends RefCounted

static func material(color: Color, emission: float = 0.0) -> StandardMaterial3D:
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if emission > 0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = emission
	return mat

static func textured(color: Color, seed_value: int) -> StandardMaterial3D:
	var img = Image.create(32, 32, false, Image.FORMAT_RGB8)
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_value
	for y in range(32):
		for x in range(32):
			var shade = rng.randf_range(0.65, 1.2)
			if y % 8 == 0:
				shade *= 0.65
			img.set_pixel(x, y, Color(color.r * shade, color.g * shade, color.b * shade))
	var mat = material(Color.WHITE)
	mat.albedo_texture = ImageTexture.create_from_image(img)
	return mat

static func tactical_map() -> ImageTexture:
	var img = Image.create(160, 100, false, Image.FORMAT_RGB8)
	img.fill(Color("172d36"))
	var rng = RandomNumberGenerator.new()
	rng.seed = 66
	for y in range(100):
		for x in range(160):
			if x % 16 == 0 or y % 10 == 0:
				img.set_pixel(x, y, Color("31505a"))
			elif sin(x * 0.12 + sin(y * 0.2) * 2.0) > 0.6:
				img.set_pixel(x, y, Color("4c635c"))
	for point in [Vector2i(31, 22), Vector2i(69, 65), Vector2i(113, 35)]:
		for i in range(-4, 5):
			img.set_pixel(point.x+i, point.y+i, Color("e53335"))
			img.set_pixel(point.x+i, point.y-i, Color("e53335"))
	return ImageTexture.create_from_image(img)
