extends RefCounted
const Roof = preload("res://scripts/art/mesh_roofs.gd")
const DARK = "4c3024"
const BASE = "8c8275"
const BRONZE = "443736"


static func build(k, id):
	match id:
		"plaster", "concrete", "wood", "tile", "narrow", "lattice":
			wall(k, id)
		"shop", "arch":
			shop(k, id)
		"window", "glass", "door", "auto", "port":
			sash(k, id)
		"fence", "balcony", "terrace":
			railing(k, id)
		"step", "stone", "stairs":
			masonry(k, id)
		"ac":
			compressor(k)
		_:
			Roof.build(k, id)


static func wall(k, id):
	var w = 1.6 if id == "narrow" else 3.2
	var mat = "wood_plank" if id in ["wood", "lattice"] else "plaster"
	var c = k.ink
	k.box(0, .84, -.91, w - .06, 1.61, 1.66, c, mat)
	k.box(0, .094, -.84, w, .188, 1.76, BASE, "stone_wall")
	for x in [-w * .5 + .065, w * .5 - .065]:
		for z in [-.035, -1.67]:
			k.box(x, .862, z, .14, 1.64, .148, DARK)
			k.box(x, .118, z, .164, .216, .176, "706962", "stone_wall")
		k.box(x, 1.46, .022, .22, .22, .1, "71452e")
		k.box(x, .78, -.83, .13, .07, 1.66, DARK)
	k.box(0, 1.595, -.81, w + .04, .17, 1.79, DARK)
	k.box(0, 1.516, .036, w, .045, .09, "af7447")
	k.box(0, .21, .014, w - .14, .065, .11, DARK)
	if id == "tile":
		for j in range(10):
			for i in range(22):
				k.box(
					(i - 10.5) * .134,
					.304 + j * .125,
					-.045,
					.129,
					.12,
					.078,
					k.tint(c, .072),
					"paint",
					"box"
				)
	elif id in ["lattice", "wood"]:
		for i in range(37):
			k.box(
				(i - 18) * .079,
				.885,
				-.034,
				.041 if id == "lattice" else .076,
				1.265,
				.12,
				k.tint(c, .12)
			)
		for y in [.35, 1.37]:
			k.box(0, y, .04, 3.04, .049, .038, DARK)
	elif id == "narrow":
		sash(k, "window", .38)
	else:
		for j in [-1, 1]:
			var x = j * .71
			k.box(x, .89, -.079, 1.17, 1.13, .04, k.tint(c, .048), "plaster")
			k.box(x, .307, -.018, 1.21, .064, .166, "81523c")
		k.box(0, .875, -.023, .069, 1.27, .08, "976443" if id == "plaster" else "9b9889")
	if id == "concrete":
		for x in [-1.39, -.16, .16, 1.39]:
			for y in [.45, 1.28]:
				k.rod(Vector3(x, y, -.09), Vector3(x, y, -.055), .03, "5d5854")


static func shop(k, id):
	var arch = id == "arch"
	var frame = DARK if arch else k.ink
	k.box(0, .82, -1.67, 3.2, 1.64, .09, "ab7753", "room")
	k.box(0, .047, -.81, 3.21, .094, 1.78, "695145")
	k.box(0, 1.57, -.845, 3.21, .22, 1.81, k.ink, "plaster" if arch else "wood_plank")
	for side in [-1, 1]:
		k.box(1.517 * side, .82, -.88, .161, 1.58, 1.72, k.ink, "plaster" if arch else "wood_plank")
		k.box(1.511 * side, .82, 0, .18, 1.66, .17, frame)
		k.box(1.511 * side, .12, 0, .204, .24, .22, BASE, "stone_wall")
	if arch:
		for side in [-1, 1]:
			k.box(.98 * side, .84, -.71, .97, 1.46, 1.51, k.ink, "plaster")
		for i in 21:
			var a = PI * i / 20.
			k.box(
				.57 * cos(a),
				.985 + .57 * sin(a),
				-.05,
				.137,
				.224,
				.33,
				k.tint("bc9f7b"),
				"stone_wall",
				"edge",
				Vector3(0, 0, a - PI * .5)
			)
		for i in [-1, 1]:
			k.box(i * .57, .51, -.05, .226, 1.02, .33, "bc9f7b", "stone_wall")
		k.lamp(0, 1.14, -.34, 1.55, .85)
		return
	# Real display cavity with a timber bar, bottles, pendant lights and stools.
	k.box(0, .47, -1.03, 2.74, .72, .32, "794831")
	k.box(0, .865, -1.03, 2.86, .08, .51, "cd884e")
	for i in range(17):
		var x = k.rng.randf_range(-1.32, 1.32)
		k.pole(
			x,
			.9,
			-1.12,
			.067,
			k.rng.randf_range(.12, .23),
			["98643a", "33645b", "994435", "f8cb71"][i % 4],
			"paint",
			"rod"
		)
	for x in [-1.04, -.19, .88]:
		k.pole(x, .086, -.556, .058, .44, BRONZE)
		k.pole(x, .493, -.56, .276, .068, "ac643c", "wood_plank")
		k.pole(x, 1.222, -.62, .016, .31, DARK)
		k.pole(x, 1.19, -.62, .226, .13, "a46029", "metal", "pot")
		k.ball(x, 1.137, -.62, .16, .14, .16, "ffdfa6", "bulb")
		k.lamp(x, 1.06, -.46, 1.625, 1.53)
	k.lamp(.101, .915, .147, 1.734, .376, "ff9a4c")
	k.box(0, .798, -.09, 2.94, 1.26, .026, "bbd7d2", "glass", "box")
	for i in range(-5, 6):
		k.box(i * .287, .813, -.02, .038 if i % 2 else .061, 1.41, .084, frame)
	for y in [.142, .335, 1.116, 1.42]:
		k.box(0, y, -.008, 2.93, .061, .083, frame)
	for x in [-1.05, 1.05]:
		k.box(x, .223, .008, .79, .227, .07, frame)


static func sash(k, id, lift = 0.):
	var w = k.catalog.items[id].w * .04
	var h = k.catalog.items[id].h * .04
	var c = k.ink if id in ["window", "door"] else BRONZE
	if id == "port":
		for j in 32:
			var a = TAU * j / 32
			k.box(
				.36 * cos(a),
				.42 + .36 * sin(a),
				.03,
				.082,
				.091,
				.168,
				DARK,
				"wood_plank",
				"edge",
				Vector3(0, 0, a)
			)
		k.rod(Vector3(0, .42, -.08), Vector3(0, .42, 0), .67, "9b7961", "room", "tube")
		k.box(0, .42, .063, .026, .697, .043, DARK)
		k.box(0, .42, .063, .697, .026, .043, DARK)
		return
	var cy = lift + h * .5
	k.box(0, cy, -.116, w - .036, h - .02, .073, "86593b", "room")
	for j in [-1, 1]:
		k.box(j * w * .292, cy - .201, -.034, .131, .187, .051, "a36e48", "wood_plank")
		k.box(j * w * .297, cy - .164, -.004, .093, .029, .022, "473c30", "wood_plank")
		k.lamp(j * w * .25, cy + .186, .014, .512, .251, "ffae59")
	k.box(0, cy, -.017, w - .09, h - .08, .022, "b6d6df", "glass", "box")
	for side in [-1, 1]:
		k.box(side * (w - .07) * .5, cy, .008, .07, h, .202, c)
		k.box(0, cy + side * (h - .06) * .5, .021, w, .066, .23, c)
	k.box(0, cy, .04, .045, h, .106, c)
	if id in ["window", "door"]:
		for i in [-2, -1, 1, 2]:
			k.box(w * i / 6., cy, .04, .024, h - .08, .063, DARK)
		for t in [-.24, .0, .24]:
			k.box(0, cy + h * t, .05, w - .07, .028, .062, DARK)
		if id == "door":
			k.box(0, lift + .198, .067, w - .045, .305, .115, c)
			k.box(-.09, cy, .122, .034, .21, .053, "c49858", "metal")
	else:
		k.box(0, cy + .26, .053, w, .04, .058, BRONZE, "metal")
		for x in [-.08, .08]:
			k.box(x, cy, .098, .026, .237, .037, "c0aa84", "metal")
	for x in [-w * .256, w * .256]:
		k.box(x, cy + .18, -.058, .125, .19, .038, "e7ad64", "paper")
		k.box(x, cy + .291, -.058, .144, .032, .048, DARK)
	k.box(0, lift + .019, .088, w + .058, .066, .19, "604336")


static func railing(k, id):
	var balcony = id == "balcony"
	var w = k.catalog.items[id].w * .04
	var h = k.catalog.items[id].h * .04
	var m = k.ink if balcony else "525253"
	if id != "fence":
		k.box(
			0,
			.057,
			-.163 if balcony else -1.27,
			w,
			.13,
			.586 if balcony else 1.9,
			k.ink,
			"wood_plank" if balcony else "stone_wall"
		)
	var n = roundi(w / .153)
	var z = 0. if id != "terrace" else -.34
	for i in range(n + 1):
		var x = (float(i) / n - .5) * w
		var thick = i == 0 or i == n or i == n / 2
		var d = .066 if thick else .029
		k.box(x, h * .5, z, d, h if thick else .77 * h, d, m, "metal", "soft")
		if thick:
			k.box(x, .08, z, .1, .16, .11, "4c4d48", "metal")
			k.pole(x, h - .015, z, .091, .046, "96816a")
	for y in [.139, h - .075]:
		k.box(0, y, z, w + .048, .055, .076, m, "metal", "soft")
		k.box(0, y + .022, z, w + .04, .016, .078, "998575", "metal")


static func masonry(k, id):
	if id == "stairs":
		for i in range(12):
			var x = -1. + i * .18
			var y = .082 + i * .142
			k.box(x, y, .02, .202, .05, .68, k.ink, "metal")
			if i % 2 == 0:
				k.pole(x, y, .34, .027, .57, k.ink)
		for z in [-.264, .288]:
			k.span(Vector3(-1.06, -.04, z), Vector3(1.06, 1.62, z), .052, .115, k.ink, "metal")
			k.rod(Vector3(-1.06, .597, z), Vector3(1.04, 2.25, z), .047, k.ink)
	elif id == "step":
		for i in 3:
			k.box(
				0,
				.056 + i * .103,
				.236 - i * .17,
				1.44,
				.111,
				.255,
				k.tint("b4aa98"),
				"stone_wall",
				"soft"
			)
	else:
		for j in 4:
			for i in 5:
				k.box(
					(i - 2) * .448,
					.08 + j * .158,
					0,
					.442,
					.157,
					.39,
					k.tint("938577", .17),
					"stone_wall",
					"soft"
				)


static func compressor(k):
	k.box(0, .292, 0, .8, .52, .32, "e3dfce", "paint", "soft")
	for x in [-.28, .28]:
		k.box(x, .035, 0, .09, .07, .36, DARK, "metal")
	k.rod(Vector3(-.097, .29, .13), Vector3(-.097, .29, .178), .429, "555b5a", "metal", "tube")
	for i in range(-6, 7):
		k.box(
			-.097,
			.29 + i * .031,
			.184,
			sqrt(.048 - pow(i * .031, 2)) * 2,
			.011,
			.014,
			"c4c9bd",
			"metal",
			"box"
		)
	k.box(.259, .419, .17, .16, .048, .028, "557784", "paint")
