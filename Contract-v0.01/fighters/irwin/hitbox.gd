extends Area2D

var fighter: CharacterBody2D
var definition: Dictionary = {}
var struck: Dictionary = {}
var active: bool = false
var collider: CollisionShape2D

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = false
	collider = CollisionShape2D.new()
	collider.shape = RectangleShape2D.new()
	add_child(collider)
	body_entered.connect(deliver)

func activate(move: Dictionary) -> void:
	definition = move.duplicate(true)
	struck.clear()
	active = true
	collider.shape.size = move.hitbox_size
	position = Vector2(move.hitbox_offset.x*fighter.facing,move.hitbox_offset.y)
	set_deferred("monitoring",true)

func deactivate() -> void:
	active = false
	set_deferred("monitoring",false)
	struck.clear()

func deliver(target: Node) -> void:
	if not active or not is_instance_valid(target) or target == fighter or not target.has_method("receive_hit"):
		return
	var id = target.get_instance_id()
	if struck.has(id):
		return
	struck[id] = true
	var hit = definition.duplicate(true)
	hit.source = fighter
	hit.knockback = Vector2(hit.knockback.x*fighter.facing,hit.knockback.y)
	var result = target.receive_hit(hit)
	if fighter.combat.has_method("notify_contact"):
		fighter.combat.notify_contact(result,int(definition.get("activation_id",-2)))
