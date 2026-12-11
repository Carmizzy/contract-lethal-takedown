extends Area2D

var source: Node2D
var definition: Dictionary = {}
var velocity = Vector2.ZERO
var elapsed: float = 0
var lifetime: float = 2
var returning: bool = false
var hit_targets: Dictionary = {}
var facing: int = 1
var collider: CollisionShape2D
var effect: String = "knife"

func _ready() -> void:
	collision_layer = 0
	collision_mask = 3
	monitoring = true
	collider = CollisionShape2D.new()
	collider.shape = RectangleShape2D.new()
	collider.shape.size = Vector2(28,12)
	add_child(collider)
	body_entered.connect(deliver)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func configure(owner_fighter: Node2D, move: Dictionary, direction: int) -> void:
	source = owner_fighter
	definition = move.duplicate(true)
	facing = direction
	effect = move.effect
	velocity = Vector2(430*facing,0)
	if effect == "flame":
		lifetime = 0.35
		velocity.x = 180*facing
		collider.shape.size = Vector2(95,48)
	elif effect == "soundwave":
		lifetime = 0.75
		velocity.x = 320*facing
		collider.shape.size = Vector2(120,125)
	queue_redraw()

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	elapsed += delta
	if elapsed >= lifetime or not is_instance_valid(source) or source.is_queued_for_deletion():
		queue_free()
		return
	if effect == "returning_knife" and elapsed > 0.45:
		returning = true
		var destination = source.global_position+Vector2(0,-80)
		if global_position.distance_to(destination) < 25:
			queue_free()
			return
		velocity = (destination-global_position).normalized()*520
	global_position += velocity*delta
	queue_redraw()

func deliver(target: Node) -> void:
	if not is_instance_valid(target) or target == source or is_queued_for_deletion():
		return
	if not target.has_method("receive_hit"):
		if effect != "returning_knife":
			queue_free()
		return
	var id = target.get_instance_id()
	if hit_targets.has(id):
		return
	hit_targets[id] = true
	var hit = definition.duplicate(true)
	hit.source = source
	hit.knockback = Vector2(hit.knockback.x*facing,hit.knockback.y)
	var result = target.receive_hit(hit)
	if is_instance_valid(source) and source.combat.has_method("notify_contact"):
		source.combat.notify_contact(result,int(definition.get("activation_id",-2)))
	if effect not in ["returning_knife","flame","soundwave"]:
		queue_free()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO,0,Vector2(facing,1))
	if effect == "flame":
		for i in range(6):
			var rise = int(round(sin(elapsed*20+i)*2))*4
			var point = Vector2(i*12,rise)
			draw_rect(Rect2(point-Vector2(12,16-i),Vector2(24,32-i*2)),Color("a54843"))
			draw_rect(Rect2(point-Vector2(8,12-i),Vector2(20,24-i*2)),Color("e99150"))
			draw_rect(Rect2(point-Vector2(4,8-i),Vector2(12,16-i)),Color("f6d584"))
	elif effect == "soundwave":
		for i in range(3):
			for step_index in range(9):
				var angle = -1.4+step_index*0.35
				var point = Vector2(cos(angle),sin(angle))*(30+i*15)
				draw_rect(Rect2((point/4).round()*4,Vector2(4,8)),Color("b1e0ff"))
	else:
		draw_rect(Rect2(-28,-4,12,8),Color("754a32"))
		draw_rect(Rect2(-16,-4,4,12),Color("ecc175"))
		draw_rect(Rect2(-12,-4,28,8),Color("a8c6cc"))
		draw_rect(Rect2(-12,-4,20,4),Color("efecd0"))
		draw_rect(Rect2(16,0,4,4),Color("a8c6cc"))
	draw_set_transform(Vector2.ZERO)
