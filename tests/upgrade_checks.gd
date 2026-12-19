extends RefCounted

const Materials = preload("res://scripts/art/materials.gd")


static func run(game, slot):
	var results = {}
	var b = game.builder
	var original = b.pieces
	var location = "user://saves/street_%d.json" % slot
	if FileAccess.file_exists(location):
		return {"test slot available": false}
	var file = FileAccess.open(location, FileAccess.WRITE)
	(
		file
		. store_string(
			'{"format":1,"camera":0,"mode":0,"pieces":[{"id":"vend","uid":24,"x":0,"y":0,"layer":5,"flip":true}]}'
		)
	)
	file.close()
	var old = b.load_slot(slot)
	results["v1 defaults, original ID, layer and orientation"] = (
		not old.is_empty()
		and b.pieces[0].swatch == 0
		and b.pieces[0].stretch == 1.
		and b.pieces[0].turn == 0.
		and b.pieces[0].flip
		and b.pieces[0].layer == 5
	)
	var p = b.pieces[0]
	var mouse = game.cam.unproject_position(game.stage.location(p) + Vector3(0, .72, .194))
	b.toggle_move()
	b.grab(mouse)
	b.move_layer(1)
	b.mirror()
	b.color_next()
	b.preview(mouse + Vector2(114, 0), true)
	b.drop()
	var edit = b.pieces[0]
	results["move, flip, layer and colour preserve identity"] = (
		edit.uid == p.uid and edit.x > .7 and not edit.flip and edit.swatch == 1 and edit.layer == 6
	)
	b.undo()
	results["single undo for entire move"] = b.pieces[0] == p
	b.redo()
	results["redo updates rendered model"] = game.stage.nodes[p.uid].get_meta("entry") == edit
	var at = game.cam.unproject_position(game.stage.location(edit) + Vector3(0, .72, .2))
	results["eyedropper reads pose and palette"] = (
		b.eyedrop(at) and b.selection == "vend" and b.layer == 6 and b.swatch == 1 and not b.flip
	)
	b.select("bush")
	b.color_next(2)
	b.preview(Vector2(405, 601), true)
	var history = b.past.size()
	b.start_stroke()
	b.extend_stroke(Vector2(902, 601))
	var limit = b.pieces.size()
	b.extend_stroke(Vector2(433, 601))
	b.brush.clear()
	results["horizontal brush interpolates and avoids duplicates"] = (
		limit >= 5 and b.pieces.size() == limit and b.past.size() == history + 1
	)
	b.undo()
	results["single undo for entire stroke"] = b.pieces.size() == 1
	b.redo()
	var last = b.pieces.back()
	var wrote = b.save_slot(slot, 1, -.25)
	var fresh = b.load_slot(slot)
	results["v2 colour, turn, stretch and order round trip"] = (
		wrote
		and fresh.get("format") == 2
		and b.pieces.back().swatch == 2
		and is_equal_approx(b.pieces.back().turn, last.turn)
		and is_equal_approx(b.pieces.back().stretch, last.stretch)
		and b.pieces.front().id == "vend"
	)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(location))
	b.apply(original)
	b.past.clear()
	b.future.clear()
	b.select("sakura")
	game.hud.category = 4
	game.hud.page = 0
	results["material and transparent prop PNG slots"] = assets()
	results["MSAA, SSAO and camera focus shared by export"] = (
		game.coast.env.ssao_enabled
		and game.output.capture.msaa_3d == Viewport.MSAA_4X
		and game.cam.attributes == game.output.lens.attributes
	)
	return results


static func assets():
	var dir = "user://slot_check_" + str(Time.get_ticks_usec()) + "/"
	for sub in ["textures", "props"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir + sub))
	var image = Image.create_empty(24, 24, false, Image.FORMAT_RGBA8)
	image.fill(Color(.72, .51, .24, 1))
	image.set_pixel(0, 0, Color.TRANSPARENT)
	var paths = [
		"textures/plaster.png",
		"textures/plaster_normal.png",
		"props/hydrangea.png",
		"props/sign_cafe.png"
	]
	for path in paths:
		image.save_png(dir + path)
	var mats = Materials.new(dir)
	var m = mats.material("plaster")
	var ok = (
		m.albedo_texture.get_width() == 24
		and m.normal_texture.get_width() == 24
		and mats.prop("bush")[1].get_pixel(0, 0).a == 0
		and mats.prop("cafe") != null
		and mats.prop("cat") == null
	)
	for path in paths + ["textures", "props", ""]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + path))
	return ok
