extends RefCounted
const HAIR = "3b2823"
const SKIN = "f3bd8e"


static func build(k, id):
	if id == "cat":
		k.ball(.043, .155, 0, .526, .292, .302, "e59241")
		k.ball(-.174, .186, .088, .262, .243, .223, "f3af5d")
		for s in [-1, 1]:
			k.ball(-.174 + s * .074, .305, .087, .067, .116, .071, "ce732c")
			k.ball(-.174 + s * .054, .196, .193, .043, .014, .012, HAIR)
			k.ball(-.074 + s * .125, .069, .132, .174, .078, .105, "ffe9cd")
		k.ball(.253, .088, .111, .196, .103, .143, "f8d291")
		for i in 3:
			k.ball(.015 + i * .071, .254, .052, .029, .079, .157, "ab552a")
		return
	if id == "birds":
		for i in range(-1, 2):
			k.ball(i * .401, .139, 0, .231, .202, .15, "5d4637")
			k.ball(i * .401 + .072, .23, 0, .116, .123, .111, HAIR)
			k.ball(i * .401 + .155, .219, 0, .077, .032, .041, "dc983a")
			k.rod(Vector3(i * .401, 0, 0), Vector3(i * .401, .14, 0), .017, HAIR)
		return
	var small = id == "girl"
	var reader = id == "reader"
	var y = .375 if small else (.86 if reader else 1.059)
	var color = {"girl": "ce6251", "owner": "2b4653", "guest": "488a8a", "reader": "c37243"}[id]
	var h = .28 if small else .566
	k.ball(0, y - .15 - h * .5, 0, .391, h, .274, color, "cloth")
	k.ball(0, y, 0, .367, .396, .337, SKIN)
	k.ball(0, y + .096, -.039, .396, .303, .346, HAIR)
	for sign in [-1, 1]:
		k.ball(sign * .069, y + .006, .156, .021, .043, .023, HAIR)
		k.rod(
			Vector3(sign * .141, y - .213, 0),
			Vector3(sign * .122, y - .346, .162),
			.095,
			color,
			"cloth"
		)
		k.ball(sign * .12, y - .342, .177, .089, .085, .102, SKIN)
		if not small:
			k.rod(
				Vector3(sign * .079, y - .523, 0),
				Vector3(sign * .087, .09, .153 if reader else 0),
				.125,
				"313741",
				"cloth"
			)
			k.ball(sign * .088, .056, .201 if reader else .053, .147, .104, .219, HAIR)
	if small or reader:
		k.pole(0, y + .126, 0, .497, .041, "f5cb83", "cloth")
		k.pole(0, y + .157, 0, .347, .089, "ebc073", "cloth")
	if reader:
		k.box(0, y - .305, .219, .358, .215, .053, "ffe4af", "paper", "edge", Vector3(-.37, 0, 0))
	elif id == "guest":
		k.pole(.109, y - .321, .195, .097, .193, "46a7c3", "metal")
	elif id == "owner":
		k.box(0, y - .467, .114, .229, .356, .08, "e9d8b9", "cloth")
