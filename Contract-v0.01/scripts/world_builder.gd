extends RefCounted

const Pixels = preload("res://scripts/pixel_assets.gd")
var root: Node3D
var metal = Pixels.textured(Color("303d3c"), 1)
var olive = Pixels.textured(Color("55573b"), 2)
var dark = Pixels.material(Color("111c25"))
var rust = Pixels.textured(Color("785743"), 3)
var amber = Pixels.material(Color("ffb64f"), 2.0)
var blue = Pixels.material(Color("429fc9"), 1.0)
var red = Pixels.material(Color("e83133"), 2.0)

func box(pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var node = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	root.add_child(node)
	return node

func cylinder(pos: Vector3, radius: float, height: float, mat: Material, top: float = -1.0) -> MeshInstance3D:
	var node = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top < 0 else top
	mesh.height = height
	mesh.radial_segments = 8
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	root.add_child(node)
	return node

func beam(a: Vector3, b: Vector3, width: float, mat: Material) -> void:
	var node = box((a+b)*0.5, Vector3(width, width, a.distance_to(b)), mat)
	if a.distance_to(b) > 0.001:
		node.look_at(b, Vector3.UP if abs((b-a).normalized().y) < 0.99 else Vector3.RIGHT)

func sign_text(text: String, pos: Vector3, size: int = 32, color: Color = Color("d4d2bb")) -> Label3D:
	var label = Label3D.new()
	label.text = text
	label.position = pos
	label.font_size = size
	label.pixel_size = 0.008
	label.modulate = color
	label.outline_size = 3
	label.no_depth_test = false
	root.add_child(label)
	return label

func light(pos: Vector3, color: Color, energy: float, reach: float) -> void:
	var lamp = OmniLight3D.new()
	lamp.position = pos
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = reach
	root.add_child(lamp)

func crate(pos: Vector3, size: Vector3 = Vector3(1.5, 0.9, 1.1)) -> void:
	box(pos, size, olive)
	for x in [-0.35, 0.35]:
		box(pos + Vector3(size.x*x, 0, 0), Vector3(0.08, size.y+0.04, size.z+0.04), dark)
	box(pos+Vector3(0,size.y*0.2,size.z*0.5+0.02), Vector3(size.x*0.45,0.21,0.03), Pixels.material(Color("afad95")))

func tree(pos: Vector3, height: float) -> void:
	cylinder(pos+Vector3(0,height*0.35,0),0.22,height*0.7,rust)
	for i in range(3):
		cylinder(pos+Vector3(0,height*(0.4+i*0.2),0),height*(0.24-i*0.035),height*0.45,Pixels.material(Color("102a30")),0)

func floodlight(pos: Vector3) -> void:
	cylinder(pos+Vector3(0,2.5,0),0.08,5,metal)
	box(pos+Vector3(0,5.1,0),Vector3(0.8,0.5,0.2),dark)
	for x in [-0.2,0.2]:
		box(pos+Vector3(x,5.1,0.12),Vector3(0.28,0.3,0.05),amber)
	light(pos+Vector3(0,4.8,0.5),Color("ffbf70"),2.2,12)

func vehicle(pos: Vector3) -> void:
	box(pos+Vector3(0,0.9,0),Vector3(2.5,1.0,4.2),olive)
	box(pos+Vector3(0,1.75,-0.25),Vector3(2.3,1.0,2.5),metal)
	box(pos+Vector3(0,1.85,1.02),Vector3(1.9,0.65,0.03),Pixels.material(Color("243e50")))
	for x in [-1.25,1.25]:
		for z in [-1.3,1.3]:
			var wheel = cylinder(pos+Vector3(x,0.55,z),0.55,0.3,dark)
			wheel.rotation.z = PI/2
	for x in [-0.9,0.9]:
		box(pos+Vector3(x,0.9,2.12),Vector3(0.25,0.22,0.05),red)

func build(parent: Node3D) -> Dictionary:
	root = parent
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("071525")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("7593b1")
	env.environment.ambient_light_energy = 0.55
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	root.add_child(env)
	var moonlight = DirectionalLight3D.new()
	moonlight.rotation_degrees = Vector3(-40,-30,0)
	moonlight.light_color = Color("7ca4da")
	moonlight.light_energy = 0.65
	root.add_child(moonlight)
	box(Vector3(0,-0.3,8),Vector3(100,0.5,100),Pixels.textured(Color("202b34"),6))
	var rng = RandomNumberGenerator.new()
	rng.seed = 66
	for i in range(55):
		var x = rng.randf_range(-45,45)
		var z = rng.randf_range(-34,34)
		if abs(x) < 20 and z > -15:
			continue
		tree(Vector3(x,0,z),rng.randf_range(8,16))
	var moon = MeshInstance3D.new()
	var sphere = SphereMesh.new()
	sphere.radius = 3
	sphere.height = 6
	moon.mesh = sphere
	moon.material_override = Pixels.material(Color("9bb9df"),1)
	moon.position = Vector3(24,23,-35)
	root.add_child(moon)
	for i in range(65):
		box(Vector3(rng.randf_range(-55,55),rng.randf_range(16,40),-45),Vector3(0.08,0.08,0.03),Pixels.material(Color("a8bbce"),1))
	# Yard fence: individual chain links, posts, and barbed strands.
	for side in [-1,1]:
		var x = side*18.0
		for z in range(-5,26,3):
			cylinder(Vector3(x,1.7,z),0.06,3.4,metal)
		for y in [0.4,3.0,3.35]:
			beam(Vector3(x,y,-5),Vector3(x,y,25),0.035,metal)
		for z in range(-5,25):
			for y in range(3):
				beam(Vector3(x,y,z),Vector3(x,y+1,z+1),0.013,metal)
				beam(Vector3(x,y+1,z),Vector3(x,y,z+1),0.013,metal)
	for pos in [Vector3(-15,0,4),Vector3(15,0,7),Vector3(-8,0,15),Vector3(10,0,-1)]:
		floodlight(pos)
	# Watchtower and communications mast.
	for x in [-14.5,-11.5]:
		for z in [0,3]:
			cylinder(Vector3(x,4,z),0.13,8,metal)
		beam(Vector3(x,0,0),Vector3(x,7,3),0.12,rust)
		beam(Vector3(x,0,3),Vector3(x,7,0),0.12,rust)
	box(Vector3(-13,7,1.5),Vector3(4,0.3,4),olive)
	box(Vector3(-13,9.3,1.5),Vector3(4.2,0.3,4.2),metal)
	for x in [-14.8,-11.2]:
		box(Vector3(x,8.1,1.5),Vector3(0.15,2,3.8),metal)
	box(Vector3(-13,8.2,-0.3),Vector3(3.5,1.8,0.15),metal)
	box(Vector3(-13,8.2,3.3),Vector3(3.5,1.6,0.1),Pixels.material(Color("bda062"),0.4))
	box(Vector3(-13,5.2,3.55),Vector3(2,2.2,0.05),dark)
	sign_text("C / L T",Vector3(-13,5.2,3.6),38)
	for y in range(0,14,2):
		for x in [12.5,13.5]:
			cylinder(Vector3(x,y+1,-6),0.07,2,metal)
		beam(Vector3(12.5,y,-6),Vector3(13.5,y+2,-6),0.05,metal)
		box(Vector3(13,y+2,-6),Vector3(0.15,0.15,0.15),red)
	var dish = cylinder(Vector3(13.5,10,-5.8),1.1,0.2,metal)
	dish.rotation_degrees.x = 65
	vehicle(Vector3(-8,0,7))
	vehicle(Vector3(-4,0,13))
	for i in range(12):
		crate(Vector3(rng.randf_range(7,13),0.5,rng.randf_range(8,19)))
	# Puddle strips catch the amber yard lights.
	for i in range(35):
		box(Vector3(rng.randf_range(-14,14),-0.035,rng.randf_range(2,24)),Vector3(rng.randf_range(0.3,2.3),0.015,0.16),Pixels.material(Color("536877")))
	# Command center facade and interior. Front opening is camera-accessible.
	box(Vector3(0,0,-5.5),Vector3(14,0.25,11),metal)
	box(Vector3(-7,2.8,-5.5),Vector3(0.25,5.6,11),metal)
	box(Vector3(7,2.8,-5.5),Vector3(0.25,5.6,11),metal)
	box(Vector3(0,2.8,-11),Vector3(14,5.6,0.25),metal)
	box(Vector3(0,5.6,-5.5),Vector3(14.3,0.2,11.3),metal)
	box(Vector3(-4,2.8,0),Vector3(6,5.6,0.25),olive)
	box(Vector3(4,2.8,0),Vector3(6,5.6,0.25),olive)
	box(Vector3(0,4.7,0),Vector3(2,1.8,0.25),olive)
	for x in range(-6,7):
		box(Vector3(x,2.8,0.16),Vector3(0.07,5.5,0.05),rust)
	box(Vector3(0,4.0,0.25),Vector3(1.8,0.35,0.15),amber)
	sign_text("FORWARD OPERATING STATION",Vector3(0,5.0,0.3),26)
	sign_text("AUTHORIZED\nPERSONNEL ONLY",Vector3(3.7,2.5,0.25),28)
	light(Vector3(0,3.8,1),Color("ffc17d"),2,9)
	# Steps, rails, entry glow.
	for i in range(3):
		box(Vector3(0,0.06+i*0.09,1.3-i*0.4),Vector3(2.5,0.15,0.5),metal)
	light(Vector3(0,4,-5),Color("ffbd75"),2.2,12)
	light(Vector3(0,3,-7),Color("4a99d1"),1.5,6)
	# Workstation: a large computer is the functional main menu.
	box(Vector3(0,1.1,-8.4),Vector3(7,0.2,2.4),rust)
	for x in [-3,3]:
		box(Vector3(x,0.5,-8.4),Vector3(0.2,1,1.8),metal)
	box(Vector3(0,2.9,-8.8),Vector3(5.25,3.15,0.32),olive)
	box(Vector3(0,1.55,-8.8),Vector3(0.35,0.9,0.3),metal)
	box(Vector3(0,1.28,-8.5),Vector3(1.8,0.12,0.8),dark)
	box(Vector3(0,1.28,-7.75),Vector3(2.5,0.13,0.7),dark)
	for row in range(4):
		for col in range(14):
			box(Vector3(-1.1+col*0.17,1.36,-7.48-row*0.14),Vector3(0.12,0.035,0.09),amber if col % 4 == 0 else metal)
	cylinder(Vector3(2.7,1.5,-8.1),0.18,0.45,metal)
	box(Vector3(-1.8,0.8,-6.7),Vector3(1.1,0.2,1),olive)
	box(Vector3(-1.8,1.3,-6.1),Vector3(1.1,1.1,0.2),olive)
	cylinder(Vector3(-1.8,0.35,-6.7),0.07,0.7,metal)
	# Interior evidence stacks and surveillance screens.
	for i in range(8):
		crate(Vector3(-5.3+(i%2)*1.4,0.5+floor(i/4.0),-8+(i%4)*1.5))
	for i in range(4):
		box(Vector3(4.6,2.1+(i/2)*1.1,-8.8+(i%2)*1.9),Vector3(0.22,0.9,1.5),dark)
		box(Vector3(4.46,2.1+(i/2)*1.1,-8.8+(i%2)*1.9),Vector3(0.04,0.65,1.2),blue)
	for x in [-5.5,-3.5,3.5,5.5]:
		beam(Vector3(x,5.35,-10),Vector3(x,5.35,-1),0.12,dark)
		beam(Vector3(x,5.35,-10),Vector3(x,2.2,-10),0.08,red)
	var map_mat = Pixels.material(Color.WHITE)
	map_mat.albedo_texture = Pixels.tactical_map()
	box(Vector3(-4.8,3.4,-10.8),Vector3(3.4,2.1,0.05),map_mat)
	sign_text("OPERATIONAL ZONE",Vector3(-4.8,4.7,-10.7),22)
	sign_text("CRYPTID CONTAINMENT\nCOMMAND / 01",Vector3(4.9,4.1,-10.7),22)
	var screen = MeshInstance3D.new()
	var quad = QuadMesh.new()
	quad.size = Vector2(4.8,2.7)
	screen.mesh = quad
	screen.position = Vector3(0,2.9,-8.61)
	root.add_child(screen)
	var camera = Camera3D.new()
	camera.fov = 58
	camera.far = 160
	root.add_child(camera)
	camera.position = Vector3(15,8,26)
	camera.look_at(Vector3(0,3,0))
	var start_transform = camera.transform
	camera.position = Vector3(0,2.8,1.8)
	camera.look_at(Vector3(0,2.9,-8.6))
	var door_transform = camera.transform
	camera.position = Vector3(0,2.95,-3.7)
	camera.look_at(Vector3(0,2.9,-8.6))
	var terminal_transform = camera.transform
	camera.transform = start_transform
	return {"camera":camera,"start_transform":start_transform,"door_transform":door_transform,"terminal_transform":terminal_transform,"screen_mesh":screen}
