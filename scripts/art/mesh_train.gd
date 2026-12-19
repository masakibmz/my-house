extends RefCounted

const IRON = "333738"
const GREEN = "245445"
const CREAM = "eed6a8"


static func build(k, id):
	if id == "rail":
		k.box(0, .016, 0, 4.64, .152, 1.08, "736b61", "stone_wall")
		for i in 16:
			k.box((i - 7.5) * .29, .123, 0, .135, .102, 1.04, k.tint("705441"), "wood_plank")
		for z in [-.353, .353]:
			k.box(0, .205, z, 4.64, .111, .047, IRON, "metal")
			k.box(0, .248, z, 4.64, .035, .089, "938575", "metal")
		return
	k.box(0, .877, 0, 4.63, 1.191, .973, GREEN, "paint", "soft")
	k.box(0, 1.059, 0, 4.649, .657, .992, CREAM, "paint", "soft")
	k.box(0, 1.505, 0, 4.567, .192, 1.023, "86897e", "metal", "soft")
	k.box(0, .274, 0, 4.23, .172, .78, "202127", "metal")
	k.box(0, .651, 0, 4.637, .043, .996, "db9137", "paint")
	for x in [-1.71, -1.316, 1.316, 1.71]:
		k.rod(Vector3(x, .193, -.423), Vector3(x, .193, .423), .375, IRON, "metal", "tube")
		k.rod(Vector3(x, .193, .421), Vector3(x, .193, .456), .134, "716754", "metal", "tube")
	for i in 10:
		var x = (i - 4.5) * .444
		var door = i in [1, 8]
		if door:
			k.box(x, .913, .499, .483, 1.065, .048, GREEN, "paint")
			k.box(x, .476, .526, .335, .216, .019, "193e38", "paint")
			k.box(x, .33, .532, .476, .038, .113, IRON, "metal")
		k.box(x, 1.047, .535, .371, .478, .051, "4c4239", "metal", "soft")
		k.box(x, 1.057, .563, .318, .396, .019, "5c5546", "room")
		k.box(x, 1.192, .58, .288, .05, .021, "dfc998", "paper")
		if i % 3 == 0:
			k.ball(x + .041, .936, .589, .107, .148, .064, "3c3029")
			k.box(x + .035, .859, .586, .192, .078, .04, "392f29")
		k.box(x, 1.056, .607, .317, .395, .026, "87a6aa", "glass")
		k.box(x, 1.108, .62, .344, .018, .02, "433a32", "metal")
		if door:
			k.box(x, 1.057, .621, .021, .397, .018, IRON, "metal")
	for sign in [-1, 1]:
		k.box(sign * 1.469, .241, .457, .944, .134, .097, IRON, "metal")
		k.box(sign * 2.258, .938, .481, .022, .93, .044, "d8d4bc", "metal")
		k.ball(sign * 2.227, .543, .492, .074, .078, .073, "ffdb90", "bulb")
		k.box(sign * .96, 1.626, 0, .72, .119, .687, "8c9285", "metal")
		for i in 7:
			k.box(sign * .96 + (i - 3) * .087, 1.69, 0, .027, .025, .585, "4b5252", "metal")
		k.rod(Vector3(.352 * sign, 1.61, .06), Vector3(-.16 * sign, 1.888, .06), .033, IRON)
	k.box(0, 1.896, .06, .607, .027, .158, IRON, "metal")
	k.text("晴 川 電 鉄", 0, .488, .509, .107, "f6cf84")
