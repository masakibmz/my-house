extends Node3D

var sky
var water
var rain_glaze
var weather
var env: Environment
var sun: DirectionalLight3D
var fill: DirectionalLight3D
var rim: DirectionalLight3D


func setup(kit):
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("88c0ce")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.095
	env.tonemap_white = 4.4
	env.glow_enabled = true
	env.glow_hdr_threshold = 1.08
	env.glow_bloom = .026
	env.glow_strength = .97
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.ssao_enabled = true
	env.ssao_radius = .477
	env.ssao_intensity = 2.86
	env.ssao_power = 1.57
	env.ssao_detail = .76
	env.ssao_light_affect = .43
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 38
	sun.shadow_bias = .017
	sun.shadow_normal_bias = .66
	sun.light_angular_distance = 1.61
	add_child(sun)
	fill = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-26, -55, 0)
	fill.light_color = Color("91bceb")
	add_child(fill)
	rim = DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-28, 149, 0)
	rim.light_color = Color("ffd391")
	add_child(rim)
	sky = panel("sky", Vector2(148, 55), Vector3(0, -5, -52))
	water = panel("water", Vector2(115, 56), Vector3(0, -.552, -12), true)
	rain_glaze = panel("puddles", Vector2(47., 1.81), Vector3(0, .008, .905), true)
	rain_glaze.render_priority = -4
	weather = panel("weather", Vector2(48, 6.5), Vector3(0, 4.32, 12))
	islands(kit)
	quay(kit)


func focus():
	var lens = CameraAttributesPractical.new()
	lens.dof_blur_far_enabled = true
	lens.dof_blur_far_distance = 23.95
	lens.dof_blur_far_transition = 9.6
	lens.dof_blur_near_enabled = true
	lens.dof_blur_near_distance = 19.36
	lens.dof_blur_near_transition = 4.83
	lens.dof_blur_amount = .061
	return lens


func panel(id, extent, at, horizontal = false):
	var node = MeshInstance3D.new()
	var quad = QuadMesh.new()
	quad.size = extent
	if horizontal:
		quad.subdivide_depth = 55
	var mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/" + id + ".gdshader")
	if id == "weather":
		mat.render_priority = 90
	quad.material = mat
	node.mesh = quad
	node.position = at
	if horizontal:
		node.rotation_degrees.x = -90
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return mat


func quay(k):
	var stone = k.workshop.fetch("revetment")
	if stone:
		for n in range(-2, 3):
			var bank = k.assemble(k.workshop.recipe(k, "revetment", stone), false, false)
			bank.position.x = 10. * n
			add_child(bank)
	for n in range(-5, 6):
		k.reset(846 + n)
		k.box(0, -.397, -.31, 5.017, .661, 4.18, "383735", "stone_wall", "box")
		for row in 10:
			var z = 1.548 - row * .402
			var start = -2.50
			var end = 2.50
			while start < end - .01:
				var w = k.rng.randf_range(.282, .741)
				if start + w > end - .193:
					w = end - start
				var c = k.tint("c3b49e", .143)
				k.box(
					start + w * .5,
					-.049 + k.rng.randf_range(-.006, .006),
					z,
					w - .008,
					.095,
					.395,
					c,
					"paving",
					"soft"
				)
				start += w
		if not stone:
			for j in 22:
				k.box(
					(j - 10.5) * 5. / 22.,
					-.263,
					1.802,
					.224,
					.53,
					.204,
					k.tint("8a836e"),
					"stone_wall",
					"soft"
				)
		# A gravel bed behind the footpath supports the raised train tracks.
		k.box(0, -.256, -3.022, 5.012, .491, 1.57, "524e49", "stone_wall", "box")
		for j in 37:
			k.box(
				(j - 18) * .13515,
				.01,
				-2.419,
				.133,
				.095,
				.307,
				k.tint("797260", .178),
				"stone_wall",
				"soft"
			)
		for j in 247:
			k.ball(
				k.rng.randf_range(-2.5, 2.5),
				.057,
				k.rng.randf_range(-2.847, -2.464),
				.108,
				.105,
				.099,
				k.tint("837970", .279),
				"stone_wall",
				"bud"
			)
		var section = k.assemble(k.bake())
		section.position.x = n * 5.
		add_child(section)


func islands(k):
	# A stone mole and a small white harbour light on the far promontory.
	# Align the foot with the horizon plane used in the water vertex shader.
	k.reset(1837)
	var base = -2.63
	k.box(12.489, base + .071, -28., 14.26, .238, .638, "667272", "stone_wall")
	for i in range(89):
		k.box(
			5.112 + i * .158,
			base + .158,
			-27.75,
			.18,
			k.rng.randf_range(.068, .225),
			.272,
			k.tint("69746a", .146),
			"stone_wall",
			"soft"
		)
	var x = 5.637
	k.pole(x, base + .181, -28., .54, .178, "918b77", "stone_wall")
	k.pole(x, base + .356, -28., .405, .985, "f4e4ca", "plaster", "pot")
	k.pole(x, base + .908, -28., .382, .142, "a23e2e", "paint")
	k.pole(x, base + 1.269, -28., .556, .088, "41444c", "metal")
	k.pole(x, base + 1.35, -28., .305, .226, "fff5c7", "bulb")
	for i in 6:
		k.pole(
			x + cos(TAU * i / 6.) * .166,
			base + 1.35,
			-28. + sin(TAU * i / 6.) * .166,
			.033,
			.221,
			"414048"
		)
	k.pole(x, base + 1.564, -28., .49, .112, "a84531", "paint", "pot")
	k.pole(x, base + 1.67, -28., .032, .196, "453739")
	for i in range(23):
		var bx = 9.157 + i * .432
		var h = k.rng.randf_range(.273, .728)
		var z = -28. - k.rng.randf_range(.6, 2.)
		k.box(bx, base + .132 + h * .5, z, .519, h, .526, k.tint("c7b7a2"), "plaster", "box")
		k.box(bx, base + .165 + h, z, .583, .123, .649, k.tint("6d6862"), "roof_tile")
		k.box(bx, base + .3, z + .27, .171, .086, .014, "d6c49f", "paper")
	var shore = k.assemble(k.bake())
	for child in shore.get_children():
		if child is GeometryInstance3D:
			child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shore)


func tick(phase):
	for material in [water, weather, sky, rain_glaze]:
		material.set_shader_parameter("phase", phase)
