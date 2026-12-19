extends SceneTree
# Run with --script res://tests/smoke.gd -- --smoke. --review keeps this
# same renderer alive for visual inspection and optional H.264 verification.
const PREVIEW = "res://artifacts/preview/"
const CONTROL = "res://.local/review.txt"
var game
var checking = false
var failed = 0
var review = false
var deadline = 0
var headless = false


func _initialize():
	review = "--review" in OS.get_cmdline_user_args()
	headless = DisplayServer.get_name() == "headless"
	Engine.max_fps = 60
	if not headless:
		DisplayServer.window_set_position(Vector2i(-3200, -2400))
	call_deferred("run_suite")


func _process(_delta):
	if Time.get_ticks_msec() > deadline and deadline > 0:
		print("TIMEOUT")
		quit(2)
	if review and FileAccess.file_exists(CONTROL):
		var op = FileAccess.get_file_as_string(CONTROL).strip_edges()
		if op.is_empty():
			return false
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CONTROL))
		match op:
			"stop":
				quit(1 if failed else 0)
			"render":
				run_suite()
			"movie":
				movie()
			"ui":
				ui_check()
	return false


func expect(ok, desc):
	if not ok:
		failed += 1
	print(("PASS " if ok else "FAIL ") + desc)


func run_suite():
	deadline = Time.get_ticks_msec() + 900000
	checking = true
	failed = 0
	if is_instance_valid(game):
		game.free()
		await process_frame
	var scene = ResourceLoader.load(
		"res://main.tscn", "PackedScene", ResourceLoader.CACHE_MODE_REPLACE_DEEP
	)
	if not scene or not scene.can_instantiate():
		expect(false, "main scene")
		return
	game = scene.instantiate()
	root.add_child(game)
	await process_frame
	if not game.get("loaded"):
		expect(false, "startup")
		if not review:
			quit(1)
		return
	expect(preload("res://tests/input_checks.gd").run(game), "keyboard, mouse and mode switches")
	game.clock.frozen = true
	game.output.silent = true
	print(
		"SMOKE  ",
		RenderingServer.get_current_rendering_method(),
		"  pieces=",
		game.builder.pieces.size()
	)
	var b = game.builder
	var catalog = game.catalog
	var n = b.pieces.size()
	expect(n > 140 and n == game.stage.nodes.size(), "ordered demonstration street")
	if not headless:
		await RenderingServer.frame_post_draw
	var full = true
	var workshop_tests = load("res://tests/workshop_checks.gd").run(game)
	for desc in workshop_tests:
		expect(workshop_tests[desc], desc)
	var gestures = load("res://tests/gesture_checks.gd").run(game)
	for description in gestures:
		expect(gestures[description], description)
	var upgrades = load("res://tests/upgrade_checks.gd").run(
		game, 1360000000 + Time.get_ticks_msec()
	)
	for test_title in upgrades:
		expect(upgrades[test_title], test_title)
	for id in catalog.items:
		full = (
			full
			and game.kit.model(id).bounds.has_volume()
			and (
				headless
				or (
					game.atlas.cache.has(id)
					and game.atlas.cache[id].albedo.get_image().get_used_rect().has_area()
				)
			)
		)
	expect(full and catalog.items.size() == 59, "53 models + 6 residents and generated icons")
	var built = 0
	for id in game.kit.workshop.MODELS:
		var model = game.kit.model(id)
		if model.has("model") and model.model.mesh.get_surface_count() > 0:
			built += 1
	expect(built == game.kit.workshop.MODELS.size(), "18 Blender GLB meshes loaded")
	var paper = game.kit.model("ivy", 0)
	var green = game.kit.model("ivy", 1)
	expect(
		paper.has("model") and green.has("model") and paper.finishes != green.finishes,
		"Blender dye variants"
	)
	var unlocked = catalog.unlocked.duplicate()
	catalog.unlocked.clear()
	for rule in catalog.RULES:
		var one = {"id": rule[0][0], "uid": 1, "x": 0., "y": 0., "layer": 4}
		var two = {"id": rule[1][0], "uid": 2, "x": .8, "y": 0., "layer": 4}
		catalog.discover(two, [one, two])
	expect(catalog.unlocked.size() == 6, "six encounter rules")
	catalog.unlocked = unlocked
	b.select("pot")
	b.preview(Vector2(720, 280), false)
	b.stamp()
	expect(b.pieces.size() == n + 1, "stamp")
	b.undo()
	expect(b.pieces.size() == n, "undo")
	b.redo()
	expect(b.pieces.size() == n + 1, "redo")
	game.stage.settle()
	var location = game.stage.location(b.pieces.back()) + Vector3(0, .2, 0)
	b.erase(game.cam.unproject_position(location))
	expect(b.pieces.size() == n, "3D model erase")
	b.undo()
	b.undo()
	var saves_ok = true
	var slot = 1000000000 + int(Time.get_unix_time_from_system()) % 100000000
	for i in 5:
		var path = "user://saves/street_%d.json" % (slot + i)
		if FileAccess.file_exists(path):
			saves_ok = false
			continue
		saves_ok = b.save_slot(slot + i, 2, 1.25) and saves_ok
		var data = b.load_slot(slot + i)
		saves_ok = (
			saves_ok
			and data.get("mode") == 2
			and data.get("camera") == 1.25
			and b.pieces.size() == n
		)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	expect(saves_ok, "five isolated JSON round trips")
	b.replay()
	b._process(2.5)
	expect(game.stage.nodes.size() == ceili(n * .5), "timelapse midpoint")
	b._process(3.)
	expect(game.stage.nodes.size() == n and not b.replaying, "timelapse complete")
	b.select("sakura")
	game.hud.toast_time = 0.
	game.hud.queue_redraw()
	b.ghost.hide()
	game.hud.clean = true
	await create_timer(.62).timeout
	game.stage.settle()
	if not headless:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PREVIEW))
		game.clock.switch(0, true)
		game.clock.seek(5.45)
		await snap("01-afternoon")
		game.clock.switch(1, true)
		game.clock.seek(7.48)
		await snap("02-dusk")
		game.clock.switch(2, true)
		game.clock.seek(6.76)
		await snap("03-rain-night")
		game.hud.clean = false
		game.action("photo")
		for portrait in [false, true]:
			var out = game.output
			out.portrait = portrait
			out.align()
			var r = out.frame()
			var p = Vector3(1., 2., 0.)
			var src = (game.cam.unproject_position(p) - r.position) / r.size
			var dest = out.lens.unproject_position(p) / Vector2(out.capture.size)
			expect(src.distance_to(dest) < .0001, "framing " + str(out.capture.size))
			game.clock.switch(3 if portrait else 2, true)
			game.clock.seek(0.)
			await out.grab()
			var first = await out.grab()
			game.clock.seek(5.25)
			var mid = await out.grab()
			game.clock.seek(12.)
			var last = await out.grab()
			expect(
				(
					first
					and last
					and first.get_size() == out.capture.size
					and first.get_data() == last.get_data()
					and first.get_data() != mid.get_data()
				),
				"periodic GPU frames " + str(out.capture.size)
			)
		game.output.portrait = false
		if "--gallery" in OS.get_cmdline_user_args():
			var ok_gallery = await preload("res://tests/gallery.gd").capture(game, PREVIEW)
			expect(ok_gallery, "UHD gallery")
		game.clock.switch(1, true)
		game.clock.seek(6.74)
		game.hud.queue_redraw()
	checking = false
	print("SMOKE COMPLETE  failures=", failed)
	if not review:
		quit(1 if failed else 0)
	else:
		Engine.max_fps = 10


func snap(id):
	for i in 5:
		await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	expect(image and image.save_png(PREVIEW + id + ".png") == OK, id + " " + str(image.get_size()))


func movie():
	Engine.max_fps = 120
	deadline = Time.get_ticks_msec() + 1200000
	game.clock.switch(3, true)
	game.clock.seek(5.6)
	game.output.portrait = true
	await game.output.export_wallpaper(false)
	print("PORTRAIT ", game.output.last_path)
	game.output.portrait = false
	game.clock.switch(2, true)
	game.output.fps = 30
	print("VIDEO START  ", game.output.encoder)
	await game.output.export_wallpaper(true)
	print("VIDEO COMPLETE ", game.output.last_path)
	Engine.max_fps = 10


func ui_check():
	game.action("back")
	game.clock.frozen = true
	game.clock.switch(0, true)
	game.clock.seek(5.45)
	game.hud.toast_time = 0.
	game.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img.save_png("res://.local/build.png")
	print("BUILD UI CHECK")
