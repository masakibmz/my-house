extends RefCounted
const InputChecks = preload("res://tests/input_checks.gd")


static func run(game):
	var b = game.builder
	var original = b.pieces
	var result = {}
	b.replace([{"id": "vend", "x": .083, "y": .37, "layer": 4, "swatch": 2, "flip": false}], false)
	var item = b.pieces[0]
	var local_point = game.stage.location(item) + Vector3(0, .73, .35)
	var at = game.cam.unproject_position(local_point)
	game.testing = false
	InputChecks.press(game, KEY_M)
	InputChecks.click(game, at, MOUSE_BUTTON_LEFT)
	InputChecks.click(game, at, MOUSE_BUTTON_LEFT, false)
	result["M selects without snapping"] = b.focused == item.uid and b.pieces[0] == item
	InputChecks.click(game, at, MOUSE_BUTTON_LEFT)
	var drag = InputEventMouseMotion.new()
	drag.position = at + Vector2(162, 10)
	game._input(drag)
	InputChecks.press(game, KEY_C)
	InputChecks.press(game, KEY_F)
	InputChecks.click(game, drag.position, MOUSE_BUTTON_WHEEL_UP)
	InputChecks.click(game, drag.position, MOUSE_BUTTON_LEFT, false)
	var after = b.pieces[0]
	result["M drag + C + F + wheel"] = (
		after.x > 1.2
		and after.swatch == 3
		and after.flip
		and after.layer == 5
		and after.uid == item.uid
	)
	InputChecks.press(game, KEY_Z, true)
	result["whole edit undo"] = b.pieces[0] == item
	b.select("tree")
	InputChecks.click(game, at, MOUSE_BUTTON_MIDDLE)
	InputChecks.click(game, at, MOUSE_BUTTON_MIDDLE, false)
	result["middle click samples"] = b.selection == "vend" and b.swatch == 2 and b.layer == 4
	b.select("bush")
	var sample = InputEventMouseButton.new()
	sample.button_index = MOUSE_BUTTON_LEFT
	sample.position = at
	sample.alt_pressed = true
	sample.pressed = true
	game._input(sample)
	result["Alt click copies without stamping"] = (
		b.selection == "vend" and b.swatch == 2 and b.pieces.size() == 1
	)
	b.select("fence")
	InputChecks.click(game, Vector2(379, 610), MOUSE_BUTTON_LEFT)
	drag.position = Vector2(1084, 610)
	game._input(drag)
	InputChecks.click(game, drag.position, MOUSE_BUTTON_LEFT, false)
	result["fence stroke interpolated"] = b.pieces.size() >= 4 and b.brush.is_empty()
	InputChecks.press(game, KEY_Z, true)
	result["fence stroke undo"] = b.pieces.size() == 1
	game.testing = true
	b.apply(original)
	b.select("sakura")
	b.past.clear()
	b.future.clear()
	game.cursor = Vector2(-1, -1)
	game.hud.pointer = game.cursor
	game.hud.category = 4
	game.hud.page = 0
	game.hud.guide = false
	game.hud.toast_time = 0.
	return result
