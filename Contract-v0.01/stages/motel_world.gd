extends RefCounted

const Builder = preload("res://scripts/world_builder.gd")
const Pixels = preload("res://scripts/pixel_assets.gd")

func build(root: Node3D) -> void:
	var b = Builder.new()
	b.root = root
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("07172d")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("6896c3")
	env.environment.ambient_light_energy = 0.65
	root.add_child(env)
	var moonlight = DirectionalLight3D.new()
	moonlight.rotation_degrees = Vector3(-45,-20,0)
	moonlight.light_color = Color("8abaff")
	moonlight.light_energy = 0.75
	root.add_child(moonlight)
	var camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 18
	camera.position = Vector3(0,8,25)
	root.add_child(camera)
	camera.look_at(Vector3(0,2,0))
	camera.current = true
	b.box(Vector3(0,-0.2,8),Vector3(70,0.4,65),Pixels.textured(Color("202a35"),7))
	var wall = Pixels.textured(Color("5c655b"),31)
	var roof = Pixels.textured(Color("273546"),32)
	var door = Pixels.textured(Color("704932"),33)
	var glass = Pixels.material(Color("b98347"),0.4)
	b.box(Vector3(-3,2,-4),Vector3(27,4,6),wall)
	b.box(Vector3(-3,4.2,-4),Vector3(28,0.45,7),roof)
	for i in range(8):
		var x = -14.8+i*3.35
		b.box(Vector3(x,1.25,-0.96),Vector3(1.0,2.5,0.08),door)
		b.box(Vector3(x+1.1,1.9,-0.94),Vector3(1.0,1.15,0.1),glass)
		b.box(Vector3(x+1.1,1.9,-0.84),Vector3(0.07,1.15,0.03),b.dark)
		b.box(Vector3(x-0.4,3.0,-0.78),Vector3(0.22,0.3,0.12),b.amber)
		b.sign_text(str(i+1),Vector3(x,2.85,-0.84),20)
		b.light(Vector3(x-0.4,2.8,-0.3),Color("ffb257"),1.1,5)
	b.box(Vector3(-3,0.1,-0.25),Vector3(28,0.2,2),b.metal)
	# Office sits forward on the right, as in the user's Motel concept.
	b.box(Vector3(12,2,0),Vector3(6,4,5),wall)
	b.box(Vector3(12,4.3,0),Vector3(6.6,0.6,5.5),roof)
	b.box(Vector3(12,3.7,2.55),Vector3(6,0.12,0.08),b.red)
	b.box(Vector3(12.5,2,2.56),Vector3(3.2,1.6,0.05),glass)
	b.box(Vector3(12.5,2,2.6),Vector3(0.08,1.7,0.04),b.dark)
	b.box(Vector3(10,1.3,2.56),Vector3(1.2,2.6,0.08),door)
	b.sign_text("OFFICE",Vector3(11,3.25,2.64),42,Color("ffd475"))
	b.light(Vector3(12,2.5,3.5),Color("ffad58"),2.0,8)
	car(b,Vector3(-6,0,2.5),Color("922d2f"))
	car(b,Vector3(-1,0,2),Color("283f60"))
	car(b,Vector3(4.5,0,2.5),Color("32628a"))
	b.box(Vector3(-12,1.35,1.5),Vector3(4.5,2.7,2.7),Pixels.textured(Color("a9aea1"),34))
	b.box(Vector3(-12,2.0,2.88),Vector3(3.9,0.8,0.06),Pixels.material(Color("243f5e")))
	b.sign_text("CONTRACT",Vector3(-12,1.15,2.9),27,Color("7b3034"))
	for x in [-13.4,-10.6]:
		var wheel = b.cylinder(Vector3(x,0.4,2.9),0.45,0.18,b.dark)
		wheel.rotation.x = PI/2
	for i in range(10):
		b.box(Vector3(-17+i*3.8,0.012,7),Vector3(0.07,0.02,5),Pixels.material(Color("62716e")))
	var rng = RandomNumberGenerator.new()
	rng.seed = 66
	for i in range(45):
		b.tree(Vector3(rng.randf_range(-30,30),0,rng.randf_range(-28,-10)),rng.randf_range(8,13))
	for i in range(20):
		b.box(Vector3(rng.randf_range(-18,18),0.018,rng.randf_range(6,22)),Vector3(rng.randf_range(0.5,2.0),0.025,rng.randf_range(0.15,0.8)),Pixels.material(Color("274463")))
	var moon = MeshInstance3D.new()
	var sphere = SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	moon.mesh = sphere
	moon.material_override = Pixels.material(Color("b9dafa"),1.4)
	moon.position = Vector3(2,10,-22)
	root.add_child(moon)
	b.cylinder(Vector3(15.5,0.4,4),0.45,0.8,b.metal)
	b.cylinder(Vector3(15.5,0.9,4),0.3,0.6,b.amber,0)
	b.light(Vector3(15.5,1.2,4),Color("ff8943"),1.4,5)

func car(b: RefCounted, position: Vector3, color: Color) -> void:
	b.box(position+Vector3(0,0.65,0),Vector3(3.7,0.8,1.9),Pixels.textured(color,12))
	b.box(position+Vector3(0,1.25,-0.1),Vector3(1.9,0.7,1.75),Pixels.material(Color("233447")))
	for x in [-1.2,1.2]:
		for z in [-0.98,0.98]:
			var wheel = b.cylinder(position+Vector3(x,0.4,z),0.4,0.18,b.dark)
			wheel.rotation.x = PI/2
