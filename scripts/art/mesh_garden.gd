extends RefCounted


# Branches are tapered segments. Small overlapping ellipsoids share smooth normals.
static func build(k, id):
	match id:
		"sakura", "tree":
			tree(k, id == "sakura")
		"ivy":
			vines(k)
		"bush", "pot":
			flowers(k, id == "pot")


static func sample_ball(k):
	var v = Vector3(k.rng.randfn(), k.rng.randfn(), k.rng.randfn())
	return v.normalized() * pow(k.rng.randf(), .333)


static func floret(k, at, size, c):
	var s = Vector3(size, size * k.rng.randf_range(.74, 1.135), size * .96)
	k.part("bud", "leaf", c, at, s)


static func tree(k, pink):
	var f = 1. if pink else .829
	var dark = "5b392b"
	var points = [
		Vector3.ZERO,
		Vector3(-.052, .59, 0),
		Vector3(.063, 1.02, .06),
		Vector3(-.035, 1.71, .024),
		Vector3(.203, 2.42, -.07)
	]
	for i in 4:
		k.rod(
			points[i] * f,
			points[i + 1] * f,
			(.234 - .032 * i) * f,
			k.tint(dark),
			"wood_plank",
			"pot"
		)
		k.part("ball", "wood_plank", dark, points[i + 1] * f, Vector3.ONE * (.193 - .031 * i) * f)
	for i in 8:
		var dir = Vector3(cos(i * 2.4), 0, sin(i * 2.4))
		k.rod((dir * .274 + Vector3.UP * .034) * f, Vector3.UP * .33 * f, .095, dark, "wood_plank")
	for j in 32:
		var a = j * 2.39996 + k.rng.randf_range(-.14, .14)
		var t = j / 31.
		var r = (1.36 if pink else 1.031) * sqrt(1. - t) * k.rng.randf_range(.68, 1.1)
		var p = (
			Vector3(
				cos(a) * r, 1.793 + t * 1.874 + k.rng.randf_range(-.219, .189), sin(a) * r * .641
			)
			* f
		)
		var elbow = Vector3(p.x * .69, p.y - .52 * f, p.z * .7)
		var start = points[2 + int(t * 2.)] * f
		k.rod(start, elbow, .084 * f, dark, "wood_plank", "pot")
		k.rod(elbow, p, .052 * f, dark, "wood_plank", "pot")
		var rad = k.rng.randf_range(.407, .642) * f
		var c = k.tint(k.ink, .11)
		k.part("ball", "leaf", Color(c).darkened(.38), p, Vector3(1.13, 1.064, 1.085) * rad)
		for n in 81:
			var v = sample_ball(k).normalized() * k.rng.randf_range(.58, .994)
			var tip = p + v * rad
			var color = k.tint(c, .16).darkened(clampf(-v.y * .22, 0., .23))
			floret(k, tip, k.rng.randf_range(.15, .305) * rad, color.darkened(.186))
			for q in 4:
				var d = sample_ball(k) * .111 * f
				floret(
					k,
					tip + d,
					.052 * f + k.rng.randf() * .065,
					k.tint(color, .13).lightened(.075 if pink else .036)
				)


static func flowers(k, pot):
	var w = .568 if pot else 1.148
	var floor_y = .281 if pot else .063
	if pot:
		k.pole(0, 0, 0, .464, .313, k.ink, "stone_wall", "pot")
		k.pole(0, .259, 0, .509, .076, k.ink, "stone_wall")
		k.pole(0, .332, 0, .426, .016, "422e26", "stone_wall")
		w = .452
	var count = 6 if pot else 13
	for j in count:
		var x = w * ((j + .5) / count - .5)
		var p = Vector3(x, floor_y + k.rng.randf_range(.136, .239), k.rng.randf_range(-.094, .106))
		for i in 17:
			var a = k.rng.randf_range(0., TAU)
			var direction = Vector3(cos(a), k.rng.randf_range(-.81, 1.), sin(a))
			var c = k.tint(["477329", "719137", "365f32", "799638"][i % 4], .079)
			k.part(
				"bud",
				"leaf",
				c,
				p + direction * .156,
				Vector3(.11, .054, .239),
				Basis.from_euler(Vector3(-direction.y, PI * .5 - a, 0))
			)
		var top = p + Vector3(0, k.rng.randf_range(.076, .212), 0)
		var shade = k.tint(k.ink, .154) if not pot else Color(["ffdfaf", "e68867", "fff4d2"][j % 3])
		var radius = k.rng.randf_range(.115, .176) if not pot else .067
		floret(k, top, radius * 1.57, shade.darkened(.16))
		for i in 32:
			var offset = sample_ball(k).normalized() * radius * .92
			floret(k, top + offset, radius * k.rng.randf_range(.28, .54), k.tint(shade, .13))


static func vines(k):
	for i in 17:
		var x = i * .083 - .653
		var previous = Vector3(x, .912, -.016)
		var n = k.rng.randi_range(5, 17)
		for j in n:
			var p = Vector3(
				x + sin(j * .86 + i) * .069, .917 - j * .052, .049 + cos(j * .38) * .041
			)
			k.rod(previous, p, .014, "455325", "wood_plank")
			var c = k.tint(k.ink, .168)
			k.part(
				"bud",
				"leaf",
				c,
				p,
				Vector3(.118, .181, .045),
				Basis.from_euler(Vector3(.23, 0, sin(i + j * 1.72)))
			)
			previous = p
