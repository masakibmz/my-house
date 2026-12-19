extends RefCounted


static func press(game, code, ctrl = false):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	e.ctrl_pressed = ctrl
	game._input(e)


static func click(game, at, button, down = true):
	var e = InputEventMouseButton.new()
	e.button_index = button
	e.position = at
	e.pressed = down
	game._input(e)


static func run(game):
	var n = game.builder.pieces.size()
	var b = game.builder
	game.testing = false
	var checks = []
	press(game, KEY_W)
	checks.append(b.layer == 6)
	click(game, Vector2(700, 390), MOUSE_BUTTON_WHEEL_DOWN)
	checks.append(b.layer == 5)
	press(game, KEY_F)
	checks.append(b.flip)
	press(game, KEY_R)
	checks.append(b.selection != "sakura" and b.layer == 5)
	game.action("item/pot")
	click(game, Vector2(630, 214), MOUSE_BUTTON_LEFT)
	checks.append(b.pieces.size() == n + 1 and b.pieces.back().flip)
	press(game, KEY_Z, true)
	checks.append(b.pieces.size() == n)
	press(game, KEY_Y, true)
	checks.append(b.pieces.size() == n + 1)
	press(game, KEY_Z, true)
	click(game, Vector2(600, 290), MOUSE_BUTTON_RIGHT)
	var motion = InputEventMouseMotion.new()
	motion.position = Vector2(690, 290)
	game._input(motion)
	click(game, motion.position, MOUSE_BUTTON_RIGHT, false)
	checks.append(game.goal_x < 0 and b.pieces.size() == n)
	game.goal_x = 0.
	game.action("train")
	checks.append(b.pieces.size() == n - 1)
	press(game, KEY_Z, true)
	checks.append(b.pieces.size() == n)
	press(game, KEY_S, true)
	checks.append(game.hud.slots)
	press(game, KEY_ESCAPE)
	game.action("photo")
	game.action("portrait")
	game.action("fps60")
	var ratio = game.output.ratio
	click(game, Vector2(720, 410), MOUSE_BUTTON_WHEEL_UP)
	checks.append(
		(
			game.hud.photo
			and game.output.portrait
			and game.output.fps == 60
			and game.output.ratio < ratio
		)
	)
	game.output.ratio = ratio
	game.action("land")
	game.action("fps30")
	press(game, KEY_ESCAPE)
	checks.append(not game.hud.photo)
	game.action("sky2")
	game.clock._process(.35)
	checks.append(game.clock.blend > 0. and game.clock.blend < 1.)
	game.clock.switch(0, true)
	press(game, KEY_F)
	b.select("sakura")
	game.testing = true
	game.cursor = Vector2(-1, -1)
	game.hud.pointer = game.cursor
	b.ghost.hide()
	game.hud.guide = false
	print("INPUT CHECKS ", checks.count(true), "/", checks.size())
	return not checks.has(false)
