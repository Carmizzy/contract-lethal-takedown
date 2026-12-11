extends Node

const Buffer = preload("res://fighters/irwin/command_buffer.gd")
const Catalog = preload("res://fighters/irwin/move_catalog.gd")
var fighter: CharacterBody2D
var enabled: bool = false
var buffer = Buffer.new()
var clock: float = 0
var previous_buttons: int = 0
var previous_parry: bool = false
var previous_direction = Vector2i.ZERO
var horizontal_tap: int = 0
var tap_time: float = -10
var down_time: float = -10
var up_time: float = -10

func _physics_process(delta: float) -> void:
	if not enabled:
		return
	var bindings = preload("res://scripts/controller_bindings.gd")
	var buttons = 0
	for item in [["light",Catalog.X],["medium",Catalog.Y],["kick",Catalog.A],["heavy",Catalog.B],["pair",Catalog.X|Catalog.Y],["grab",Catalog.RT],["armor",Catalog.LT]]:
		if bindings.held(item[0]): buttons |= item[1]
	sample(bindings.direction(),buttons,delta,bindings.held("parry"))

func sample(direction: Vector2i, buttons: int, delta: float, parry_pressed: bool = false) -> void:
	clock += delta
	var movement: StringName = &""
	if direction.x != 0 and previous_direction.x == 0:
		if horizontal_tap == direction.x and clock-tap_time <= 0.22:
			movement = &"super_dash" if buttons & Catalog.LT else &"dash"
			tap_time = -10
		else:
			horizontal_tap = direction.x
			tap_time = clock
	if direction.y > 0 and previous_direction.y <= 0:
		if clock-up_time <= 0.22 and direction.x != 0:
			movement = &"super_slide"
		down_time = clock
	if direction.y < 0 and previous_direction.y >= 0:
		if clock-down_time <= 0.22:
			movement = &"super_jump"
		up_time = clock
	var edges = buttons & ~previous_buttons
	fighter.apply_command({"direction":direction,"movement":movement,"parry":parry_pressed and not previous_parry})
	buffer.push(direction,edges,clock)
	var command = buffer.consume(clock,fighter.facing)
	if not command.is_empty():
		fighter.apply_command(command)
	previous_direction = direction
	previous_buttons = buttons
	previous_parry = parry_pressed

func clear() -> void:
	buffer.clear()
	previous_buttons = 0
	previous_parry = false
	previous_direction = Vector2i.ZERO
	horizontal_tap = 0
	tap_time = -10
	down_time = -10
	up_time = -10
