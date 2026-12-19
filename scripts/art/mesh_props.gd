extends RefCounted

const DARK = "402b22"
const GOLD = "c5a05b"
const INK = "323638"


static func build(k, id):
	match id:
		"pole", "wire", "wash":
			wires(k, id)
		"steam":
			k.pole(0, 0, 0, .264, .67, "795341", "stone_wall")
			for y in [.12, .39, .601, .723]:
				k.pole(0, y, 0, .325, .037, "775d4d", "metal")
			k.pole(0, .619, 0, .192, .098, INK)
		"street":
			street_lamp(k)
		"lamp", "swing":
			lantern(k, id)
		"sign", "neon", "cafe", "mart", "noren", "cloth":
			signboard(k, id)
		"vend":
			vending(k)
		"post":
			k.pole(0, .013, 0, .118, .474, "963c27")
			k.box(0, .658, 0, .463, .585, .39, "bd2e20", "paint", "soft")
			k.box(0, .918, .019, .497, .077, .444, "d6472d", "paint", "soft")
			k.box(0, .777, .197, .325, .074, .031, INK, "metal")
			k.box(0, .821, .219, .333, .024, .084, "d85435", "metal")
			k.text("〒", 0, .543, .207, .204, "ffefd6")
			k.pole(0, 0, 0, .23, .07, INK)
		"cycle":
			for x in [-.438, .438]:
				for j in range(28):
					var a = TAU * j / 28.
					var b = TAU * (j + 1) / 28.
					var pt = Vector3(x + .256 * cos(a), .268 + .256 * sin(a), 0)
					k.rod(pt, Vector3(x + .256 * cos(b), .268 + .256 * sin(b), 0), .039, INK)
					if j % 2 == 0:
						k.rod(pt, Vector3(x, .268, 0), .007, GOLD)
			for line in [
				[-.438, .268, -.168, .619],
				[-.438, .268, -.052, .238],
				[-.168, .619, -.052, .238],
				[-.052, .238, .31, .618],
				[.438, .268, .241, .813]
			]:
				k.rod(Vector3(line[0], line[1], 0), Vector3(line[2], line[3], 0), .039, k.ink)
			k.box(-.189, .643, 0, .203, .058, .125, DARK)
			k.box(.431, .661, 0, .262, .147, .155, GOLD)
		"bench":
			for i in 4:
				k.box(0, .36, (i - 1.5) * .095, 1.26, .059, .088, k.tint("ad6639"))
			for i in 3:
				k.box(0, .481 + i * .092, -.181, 1.236, .079, .043, k.tint("ae7048"))
			for x in [-.5, .5]:
				for z in [-.146, .146]:
					k.box(x, .169, z, .047, .338, .054, INK, "metal")
				k.box(x, .365, -.211, .051, .728, .046, INK, "metal")
				k.box(x, .312, 0, .088, .058, .441, INK, "metal")


static func wires(k, id):
	if id == "pole":
		k.pole(0, 0, 0, .144, 4.78, "928277", "stone_wall")
		k.pole(0, 0, 0, .177, .966, "5c5754", "metal")
		for i in 4:
			k.pole(0, .14 + i * .195, 0, .184, .078, "df9c35", "paint")
		for pair in [
			[1.83, .44, "f1e7d1"],
			[1.69, .158, "297580"],
			[2.36, .035, INK],
			[3.654, .051, INK],
			[4.704, .045, INK]
		]:
			k.pole(0, pair[0], 0, .163, pair[1], pair[2], "paint")
		for y in [3.86, 4.37, 4.662]:
			k.box(0, y, .071, .835, .052, .07, "56493f", "metal")
			for x in [-.361, -.14, .14, .361]:
				k.pole(x, y, .071, .037, .127, INK)
				for j in 2:
					k.pole(x, y + .063 + j * .038, .071, .069, .029, "d9c8aa", "paint", "rod")
		for side in [-1, 1]:
			var y = 3.47 if side == 1 else 4.008
			k.pole(side * .23, y, 0, .182, .319, "796d5b")
			k.pole(side * .23, y + .288, 0, .215, .046, "443f3b")
			k.box(side * .12, y, 0, .271, .047, .064, INK, "metal")
		return
	if id == "wire":
		for index in 3:
			var before
			for j in 49:
				var x = -2.88 + 5.76 * j / 48.
				var a = [11.3, 8.6, 7.05][index]
				var y = (
					[.83, .539, .029][index]
					+ a * (cosh(x / a) - 1.)
					+ (7.05 * (cosh(2.88 / 7.05) - 1.))
					- a * (cosh(2.88 / a) - 1.)
				)
				var p = Vector3(x, y, index * .027)
				if j > 0:
					k.rod(before, p, .0155 if index == 0 else .012, "332e2c", "metal")
				if j % 6 == 1:
					k.pole(x, y - .02, index * .027, .023, .037, "615141", "metal", "rod")
				before = p
	else:
		for x in [-1.183, 1.183]:
			k.pole(x, 0, 0, .032, 1.05, "777369")
		k.rod(Vector3(-1.19, .943, 0), Vector3(1.19, .943, 0), .019, INK)
		for i in 4:
			var x = (i - 1.5) * .545
			var c = ["fff5e7", "7e9bad", "cd705b", "ebe1ce"][i]
			k.box(x, .644, 0, .408, .588, .039, c, "cloth", "soft")
			k.box(x, .788, 0, .514, .19, .057, c, "cloth", "soft")
			k.box(x, .937, .013, .031, .075, .049, GOLD)


static func lantern(k, id):
	var y = .412
	var c = k.ink
	k.pole(0, .629, 0, .017, .119 if id == "lamp" else .282, DARK)
	k.ball(0, y, 0, .435, .554, .435, c, "lantern", "orb")
	for i in range(-5, 6):
		var r = .222 * sqrt(1. - pow(i * .046 / .277, 2.))
		k.pole(0, y + i * .046, 0, r * 2, .009, "8e3523", "paint")
	for h in [.107, .658]:
		k.pole(0, h, 0, .265, .061, DARK)
	k.pole(0, .029, 0, .036, .092, "a82f1a", "cloth")
	k.lamp(0, .423, .21, 1.472, .549, "ff782e")


static func street_lamp(k):
	k.pole(0, 0, 0, .089, 1.752, "344044")
	k.pole(0, .012, 0, .165, .472, INK)
	for y in [.012, .426, .514, 1.61, 1.713]:
		k.pole(0, y, 0, .185, .048, "695948")
	k.box(0, 1.935, 0, .266, .414, .266, "ffe9ab", "bulb", "soft")
	for x in [-.143, .143]:
		for z in [-.143, .143]:
			k.pole(x, 1.713, z, .031, .45, INK)
	for y in [1.722, 2.151]:
		k.box(0, y, 0, .384, .047, .384, INK, "metal")
	for j in 6:
		var w = .464 - .063 * j
		k.box(0, 2.18 + .018 * j, 0, w, .024, w, "424344", "metal")
	k.ball(0, 2.314, 0, .081, .112, .081, GOLD, "metal")
	k.lamp(0, 1.92, .061, 1.88, .69)


static func signboard(k, id):
	var w = k.catalog.items[id].w * .04
	var h = k.catalog.items[id].h * .04
	if id in ["noren", "cloth"]:
		k.rod(Vector3(-w * .526, h - .027, 0), Vector3(w * .526, h - .027, 0), .037, DARK)
		var chars = "ラーメン" if id == "cloth" else "弥生"
		var n = 4 if id == "cloth" else 2
		for j in n:
			var x = ((j + .5) / n - .5) * w
			var oy = k.rng.randf_range(-.017, .017)
			k.box(
				x,
				h * .478 + oy,
				0,
				w / n - .018,
				h * .883,
				.052,
				k.tint(k.ink, .05),
				"cloth",
				"soft"
			)
			for dx in [-.33, .33]:
				k.box(x + w / n * dx, h - .057, 0, .033, .112, .061, k.ink, "cloth")
			k.text(chars[j], x, h * .483 + oy, .033, .283 if n == 4 else .317, "fff0d5")
		return
	if id == "mart":
		k.box(0, h * .5, 0, w, h, .208, "eee6d0", "paper")
		for j in [-1, 1]:
			k.box(
				0,
				h * .5 + j * .146,
				.111,
				w - .04,
				.075,
				.021,
				k.ink if j > 0 else ["21538b", "944026", "443633", "20564d"][k.palette],
				"paint"
			)
		k.box(0, h * .5, .128, .532, .394, .043, "fcf0d6", "paper")
		for i in 2:
			k.box(
				0, h * .5, .161, .092 if i else .312, .312 if i else .092, .032, "c73120", "paint"
			)
		return
	var cafe = id == "cafe"
	k.box(0, h * .5, 0, w, h, .167, k.ink if cafe else DARK)
	k.box(
		0,
		h * .5,
		.094,
		w - .081,
		h - .075,
		.06,
		["ffe1ae", "e3c480", "f6e7c9", "d6dbc3"][k.palette] if cafe else k.ink,
		"paper" if cafe else "paint"
	)
	for side in [-1, 1]:
		k.box(side * (w * .5 - .063), h * .5, .13, .013, h - .123, .017, GOLD, "metal", "box")
		k.box(0, h * .5 + side * (h * .5 - .068), .13, w - .117, .013, .017, GOLD, "metal", "box")
		for sy in [-1, 1]:
			k.ball(
				side * (w * .5 - .056),
				h * .5 + sy * (h * .5 - .054),
				.14,
				.034,
				.034,
				.027,
				GOLD,
				"metal"
			)
	if cafe:
		k.text("海 風 茶 屋", 0, h * .5, .136, .292, "482319")
	elif id == "neon":
		k.box(
			0,
			h * .5,
			.137,
			w - .16,
			h - .182,
			.024,
			["5a1826", "15264c", "6d2141", "0c4641"][k.palette],
			"neon"
		)
		k.text("ラーメン", 0, h * .5, .164, .292, "fff4de", true)
		k.lamp(0, h * .48, .05, 1.36, .41, "ff476c")
	else:
		k.text("湯中", 0, h * .5, .134, .315, "fff2d0", true)
		for y in [.176, h - .176]:
			k.box(0, y, .135, w * .53, .031, .013, "fff1b8", "bulb")


static func vending(k):
	k.box(0, .75, 0, .838, 1.433, .563, k.ink, "paint", "soft")
	k.box(0, 1.032, .285, .746, .691, .041, "c3cccd", "paper", "soft")
	k.box(0, 1.015, .318, .692, .608, .019, "afafae", "room")
	var colors = ["c93c1c", "436f9a", "dbc789", "eee4d1", "769745", "d08c52"]
	for row in 3:
		var y = .74 + row * .204
		for j in 7:
			var x = (j - 3) * .093
			var c = colors[k.rng.randi_range(0, 5)]
			k.pole(x, y, .352, .067, .125, c, "paint", "rod")
			k.pole(x, y + .052, .352, .068, .033, "f4ebda", "paint", "rod")
			k.pole(x, y + .127, .352, .052, .021, "cfc8ad", "metal", "rod")
			k.ball(x, y - .025, .396, .034, .016, .017, "e6dfbd", "bulb", "bud")
		k.box(0, y - .027, .349, .704, .04, .078, INK, "metal")
	k.box(0, 1.019, .405, .718, .638, .014, "d2ebef", "glass")
	k.box(.184, .561, .299, .287, .156, .055, "373435", "metal")
	k.box(.137, .58, .333, .106, .038, .015, "6cdb94", "bulb")
	k.box(0, .242, .283, .592, .147, .084, "272321", "metal")
	k.box(0, .298, .341, .547, .028, .051, "7f7368", "metal")
	k.text("汽 水", -.173, .547, .307, .092, "fffde9")
	k.lamp(0, .878, .472, 1.33, .41, "96ceff")
