extends RefCounted


# Use the wallpaper viewport at the building camera field of view. This bypasses OS window
# size limits and the entire HUD, even on displays smaller than the gallery.
static func capture(game, dir):
	var out = game.output
	var old_ratio = out.ratio
	var old_portrait = out.portrait
	var mode = game.clock.mode
	var phase = game.clock.phase
	var frozen = game.clock.frozen
	game.clock.frozen = true
	out.portrait = false
	out.ratio = tan(deg_to_rad(22.) * .5) / tan(deg_to_rad(game.cam.fov) * .5)
	out.align()
	out.lens.rotation_degrees.x = -12.
	out.capture.size = Vector2i(3840, 2160)
	var good = true
	for entry in [[0, 5.467, "01-afternoon"], [1, 7.91, "02-dusk"], [2, 6.8, "03-rain-night"]]:
		game.clock.switch(entry[0], true)
		game.clock.seek(entry[1])
		await out.grab()
		var img = await out.grab()
		if (
			not img
			or img.get_size() != out.capture.size
			or img.save_png(dir + entry[2] + ".png") != OK
		):
			good = false
		else:
			print("GALLERY ", entry[2], " ", img.get_size())
	out.capture.render_target_update_mode = SubViewport.UPDATE_DISABLED
	out.portrait = old_portrait
	out.ratio = old_ratio
	out.align()
	game.clock.switch(mode, true)
	game.clock.seek(phase * 12.)
	game.clock.frozen = frozen
	return good
