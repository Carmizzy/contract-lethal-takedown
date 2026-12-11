extends RefCounted

var held_direction: int = 0
var remaining: float = 0
var armed: bool = true

func stick_step(axis: float, delta: float) -> int:
	if not armed:
		if abs(axis) < 0.3:
			armed = true
		return 0
	var threshold = 0.3 if held_direction != 0 and sign(axis) == held_direction else 0.5
	var direction = 0 if abs(axis) < threshold else (1 if axis > 0 else -1)
	if direction == 0:
		held_direction = 0
		remaining = 0
		return 0
	if direction != held_direction:
		held_direction = direction
		remaining = 0.35
		return direction
	remaining -= delta
	if remaining <= 0:
		remaining += 0.12
		return direction
	return 0

func reset() -> void:
	held_direction = 0
	remaining = 0
	armed = false
