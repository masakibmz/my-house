extends RefCounted
const EDGE = "4c3429"


static func build(k, id):
	if id in ["porch", "awning", "wave"]:
		canopy(k, id)
		return
	var metal = id in ["red", "blue"]
	var gable = id == "peak"
	var w = .96 if id == "lane_roof" else 1.82
	var h = .81 if id == "lane_roof" else (1.07 if gable else (.59 if metal else .86))
	var depth = 1.146
	var z = -1.09
	var run = minf(w - .28, 1.16) if not gable else w
	k.box(0, .067, z, 2 * w - .11, .142, 2 * depth - .07, EDGE)
	k.box(0, .139, z, 2 * w, .063, 2 * depth, "896143")
	for i in range(-int(w / .14) + 1, int(w / .14)):
		k.box(i * .14, .027, z + depth - .17, .061, .104, .388, "6b4530")
	for side in [-1, 1]:
		if gable:
			for i in range(28):
				var half = w * (1. - i / 28.)
				k.box(
					0,
					.172 + h * (i + .5) / 28.,
					z,
					half * 1.908,
					h / 28. + .004,
					2 * depth - .267,
					"e6c69b",
					"plaster",
					"box"
				)
			k.span(
				Vector3(0, h + .132, z + depth - .075),
				Vector3(w * side, .112, z + depth - .075),
				.074,
				.128,
				EDGE
			)
			for i in range(-2, 3):
				var len_y = h * (.86 - abs(i) * .168)
				k.box(i * .26, .16 + len_y / 2., z + depth - .091, .054, len_y, .075, EDGE)
			slope(
				k,
				Vector3(side * w, .17, z),
				Vector3(0, .17 + h, z),
				Vector3.BACK,
				depth,
				depth,
				false
			)
		else:
			var top = w - run if not metal else w - .118
			slope(
				k,
				Vector3(0, .17, z + depth * side),
				Vector3(0, .17 + h, z),
				Vector3.RIGHT,
				w,
				top,
				metal
			)
			if not metal:
				slope(
					k,
					Vector3(w * side, .17, z),
					Vector3(top * side, .17 + h, z),
					Vector3.BACK,
					depth,
					.002,
					false
				)
				for end in [-1, 1]:
					k.rod(
						Vector3(w * side, .197, z + depth * end),
						Vector3(top * side, .233 + h, z),
						.14,
						k.ink,
						"roof_tile",
						"tube"
					)
			else:
				for i in 15:
					k.box(
						(w - .19) * side,
						.172 + (i + .5) * h / 15.,
						z,
						.074,
						h / 15. + .01,
						depth * 1.8 * (1. - i / 15.),
						EDGE
					)
	if gable:
		k.rod(
			Vector3(0, .21 + h, z - depth),
			Vector3(0, .21 + h, z + depth),
			.177,
			k.ink,
			"roof_tile",
			"tube"
		)
	else:
		var ridge = w - run + .089 if not metal else w
		k.box(0, .232 + h, z, ridge * 2, .126, .168, k.ink, "roof_tile", "soft")
		k.rod(Vector3(-ridge, .303 + h, z), Vector3(ridge, .303 + h, z), .106, k.ink, "roof_tile")
	if id == "dormer":
		k.box(.02, .647, z + .77, .95, .604, .477, "ccad7f")
		k.box(.02, .68, z + 1.021, .766, .388, .053, "65422e", "room")
		k.box(.02, .526, z + 1.069, .941, .051, .096, EDGE)
		for x in [-.36, -.12, .12, .36]:
			k.box(.02 + x, .68, z + 1.053, .047, .429, .067, EDGE)
		k.box(.02, .94, z + .774, 1.087, .082, .732, k.ink, "roof_tile", "edge", Vector3(.13, 0, 0))
	if id == "hip":
		k.box(0, h + .06, z + .176, 1.07, .288, .126, "c5aa85")
		for i in range(-5, 6):
			k.box(i * .093, h + .06, z + .267, .048, .27, .088, EDGE)


static func slope(k, start, end, lateral, width, ridge, metal):
	var direction = (end - start).normalized()
	var normal = lateral.cross(direction)
	if normal.y < 0:
		normal *= -1
	var cols = ceili(width * 2 / .147)
	var spacing = width * 2. / cols
	var length = start.distance_to(end)
	var material = "metal" if metal else "roof_tile"
	for i in range(cols):
		var x = -width + (i + .5) * spacing
		var fraction = minf(1., (width - abs(x) + spacing * .42) / maxf(.001, width - ridge))
		var base = start + lateral * x
		var top = base + direction * length * fraction
		var axes = Basis(direction.cross(normal), direction, normal)
		k.part(
			"box",
			material,
			k.tint(k.ink, .042),
			(base + top) * .5,
			Vector3(spacing + .002, length * fraction, .052),
			axes
		)
		if metal:
			k.rod(base + normal * .036, top + normal * .036, .033, k.tint(k.ink), "metal")
		else:
			var count = ceili(fraction * 8)
			for j in count:
				var a = base + direction * length * j / 8. + normal * .041
				var b = base + direction * length * minf((j + 1.) / 8., fraction) + normal * .033
				if a.distance_to(b) > .018:
					k.rod(a, b, .096, k.tint(k.ink, .045), "roof_tile")
					k.rod(
						a - direction * .008,
						a + direction * .015,
						.107,
						k.tint(k.ink, .064),
						"roof_tile"
					)


static func canopy(k, id):
	var w = k.catalog.items[id].w * .04
	var stripe = id == "awning"
	var z = .066
	var n = 14 if stripe else 37
	if id == "porch":
		k.box(-.185, .302, .395, 1.946, .348, .087, "442b22")
		k.box(-.185, .302, .447, 1.836, .292, .035, "79432a")
		k.text("中  華  そ  ば", -.185, .30, .484, .22, "ffe6a3")
	var mat = "cloth" if stripe else ("metal" if id == "wave" else "wood_plank")
	for i in n:
		var x = w * ((i + .5) / n - .5)
		var c = "f1e3bf" if stripe and i % 2 else k.ink
		k.box(x, .269, z, w / n + .001, .036, .641, c, mat, "box", Vector3(.425, 0, 0))
		if stripe:
			k.box(x, .088, z + .29, w / n, .122, .036, c, mat)
			k.ball(x, .036, z + .29, w / n, .084, .042, c, mat)
		elif id == "wave":
			k.rod(Vector3(x, .157, z + .3), Vector3(x, .419, z - .29), .046, c, "metal")
		else:
			k.box(x, .087, z + .258, .044, .088, .101, EDGE)
	for side in [-1, 1]:
		k.rod(
			Vector3(.43 * w * side, .068, z - .2),
			Vector3(.43 * w * side, .114, z + .29),
			.037,
			EDGE
		)
