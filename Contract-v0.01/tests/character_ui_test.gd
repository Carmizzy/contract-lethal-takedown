extends SceneTree
func _initialize() -> void:
	var ui = load("res://scripts/character_select_ui.gd").new()
	for i in range(4):
		assert(ui.slot_at(ui.CENTERS[i]) == i)
	assert(ui.slot_at(Vector2(10,10)) == -1)
	# Rectangular portrait corners must be clickable, while the gutter is not.
	assert(ui.slot_at(Vector2(470,196)) == 0)
	assert(ui.slot_at(Vector2(670,196)) == 1)
	assert(ui.slot_at(Vector2(645,295)) == -1)
	var clicked = [false]
	ui.slot_clicked.connect(func(_index): clicked[0] = true)
	ui.show_notice("LOCKED")
	ui.pointer(ui.CENTERS[0],true)
	assert(not clicked[0])
	ui.hide_notice()
	ui.pointer(ui.CENTERS[0],true)
	assert(clicked[0])
	ui.free()
	print("PASS: rectangular hit regions, gutter and modal click blocking")
	quit(0)
