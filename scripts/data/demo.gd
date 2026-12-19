extends RefCounted

# A walk from the old bathhouse to the station. Every address is editable.
var layout = []


func put(id, x, y = 0., layer = 4, swatch = 0, flip = false, turn = 0., stretch = 1.):
	layout.append(
		{
			"id": id,
			"x": float(x),
			"y": float(y),
			"layer": layer,
			"flip": flip,
			"swatch": swatch,
			"turn": turn,
			"stretch": stretch,
			"uid": layout.size() + 1
		}
	)


func noodle_house():
	var x = -3.13
	put("shop", x, 0, 3, 0)
	put("plaster", x, 1.68, 3, 0)
	put("hip", x, 3.318, 4, 0)
	put("steam", x + .368, 4.138, 2)
	put("window", x - .688, 2.023, 4, 1)
	put("window", x + .635, 2.023, 4, 0)
	put("balcony", x - .248, 1.734, 5, 1)
	put("ivy", x - .935, 2.603, 4, 0, false, -.04)
	put("door", x - .267, .039, 4, 1)
	put("step", x - .176, 0, 5)
	put("porch", x, 1.278, 4, 1)
	put("cloth", x - .232, .803, 5)
	put("neon", x + 1.32, 1.408, 5)
	put("swing", x - 1.227, .746, 5)
	put("lamp", x + .805, .792, 5)
	put("vend", x + 1.899, 0, 5, 0, false, -.099)
	put("pot", x - 1.151, 0, 6, 0)
	put("pot", x + .753, 0, 5, 2)
	put("bush", x + 1.24, 0, 6, 2, false, .293, .895)


func tea_room():
	# Low eaves open a wedge of sky. The branches overhang the east corner.
	var x = 5.162
	put("shop", x, 0., 3, 2, false, 0., 1.161)
	put("gable", x, 1.907, 4, 1)
	put("door", x - .346, 0, 4, 0)
	put("step", x - .341, 0, 5, 0, false, 0., .667)
	put("cafe", x - .126, 1.339, 5, 1)
	put("noren", x - .349, .716, 5)
	put("swing", x + 1.127, .746, 5, 0)
	put("pot", x - 1.172, 0, 5, 0)
	put("ivy", x + 1.193, 1.324, 4, 0, true, .12, .921)
	put("post", x - 1.768, 0, 5, 0, false, .109)
	put("bush", x + 1.167, 0, 6, 3, false, -.078, .866)
	put("bush", x + .567, 0, 6, 1, true, .424, 1.244)


func lane(x, variant):
	put("narrow", x, 0, 3, variant)
	put("narrow", x, 1.68, 3, (variant + 1) % 4)
	put("lane_roof", x, 3.29, 4, variant)
	put("door", x - .086, 0, 4, 1)
	put("pot", x + .531, 0, 5, variant)
	put("lamp", x - .59, .97, 5, variant)


func make():
	layout = []
	put("rail", 0, 0, 0)
	for p in [
		[-21.2, 0],
		[-14.9, 2],
		[-8.22, 1],
		[-7.294, 0],
		[6.825, 0],
		[10.095, 3],
		[13.3, 0],
		[20.128, 1]
	]:
		put("tree", p[0], 0, 1, p[1], false, .081, 1.076)
	# Western bathhouse, footbridge and winding alley
	put("arch", -20.57, 0, 3, 3)
	put("tile", -20.57, 1.68, 3, 1)
	put("peak", -20.57, 3.32, 4, 2)
	put("sign", -21.511, 1.034, 4, 1)
	put("port", -20.57, 2.16, 4)
	put("steam", -19.862, 3.487, 2)
	put("stairs", -18.376, 0, 5, 1)
	put("bench", -16.455, 0, 5)
	put("sakura", -15.057, 0, 2, 1)
	put("shop", -12.183, 0, 3, 3)
	put("wood", -12.183, 1.68, 3, 0)
	put("red", -12.183, 3.306, 4)
	put("window", -12.837, 2.05, 4)
	put("ac", -11.636, 1.905, 4)
	put("wash", -11.91, 2.006, 5)
	put("door", -12.993, .016, 4, 3)
	put("awning", -11.573, 1.184, 5, 2)
	put("vend", -10.227, 0, 5, 1)
	put("vend", -9.387, 0, 5, 2)
	lane(-7.821, 2)
	put("sakura", -5.965, 0, 2, 0, false, -.34, 1.065)
	put("street", -5.133, 0, 5, 0, false, 0., .947)
	put("bench", -6.286, 0, 4)
	noodle_house()
	# The sea and the passing train stay visible between the shops.
	put("street", 2.98, 0, 5)
	put("cycle", .266, 0, 6, 0, false, -.214)
	put("bench", 1.869, 0, 4, 0, false, .144)
	put("bush", 2.596, 0, 6, 0, true, -.252, .93)
	put("bush", -.967, 0, 6, 1, true, -.19, .618)
	tea_room()
	put("sign", -19.221, 1.283, 5, 1)
	put("ac", 10.594, .021, 4)
	put("shop", 8.416, 0, 3, 1)
	put("auto", 8.281, 0, 4)
	put("mart", 8.318, 1.202, 5)
	put("terrace", 8.416, 1.589, 4)
	put("ac", 9.225, 1.72, 3)
	put("ac", 8.299, 1.72, 3)
	put("pot", 7.083, 0, 5, 3)
	lane(11.622, 0)
	put("shop", 15.044, 0, 3, 1)
	put("concrete", 15.044, 1.68, 3, 2)
	put("blue", 15.044, 3.289, 4, 2)
	put("wave", 14.622, 1.237, 4)
	put("door", 14.315, .013, 4)
	put("glass", 15.857, 1.802, 4)
	put("port", 14.386, 2.044, 4)
	put("stairs", 16.218, 0, 5, 0, true)
	put("neon", 13.552, 1.316, 5, 2)
	put("bench", 18.31, 0, 5)
	put("sakura", 19.151, 0, 2, 2)
	lane(21.471, 3)
	for x in [
		-21.435,
		-18.869,
		-15.63,
		-12.726,
		-9.42,
		-6.326,
		-1.643,
		3.156,
		8.408,
		9.719,
		12.593,
		16.919,
		19.763,
		21.864
	]:
		var stretch = .674 if x == 3.156 else .867 + .132 * sin(5 * x)
		put("bush", x, 0, 6, int(abs(x) * 4) % 4, false, sin(x) * .211, stretch)
	for x in [-18.25, -9.579, 10.428, 17.72]:
		put("street", x, 0, 5)
	for i in range(-4, 4):
		var x = -1.077 + 5.76 * i
		if i > -4:
			put("pole", x, 0, 1)
		if i == 3:
			put("pole", x + 5.76, 0, 1)
		put("wire", x + 2.88, 3.356, 1)
	for x in [
		-21.2,
		-18.8,
		-16.4,
		-13.646,
		-10.498,
		-8.098,
		-5.698,
		.21,
		6.679,
		9.079,
		11.479,
		14.295,
		17.437,
		19.837,
		22.237
	]:
		put("fence", x, 0, 5 if x == .21 else 6)
	return layout
