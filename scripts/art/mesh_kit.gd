extends RefCounted

# A recipe is baked once per model and colour. Each mesh/material pair
# shares one MultiMesh, including thousands of individual leaves and tiles.
const Materials = preload("res://scripts/art/materials.gd")
const Architecture = preload("res://scripts/art/mesh_buildings.gd")
const Props = preload("res://scripts/art/mesh_props.gd")
const Garden = preload("res://scripts/art/mesh_garden.gd")
const Residents = preload("res://scripts/art/mesh_living.gd")
const Transit = preload("res://scripts/art/mesh_train.gd")
const DARK = "302626"
const TIMBER = "815335"
const IRON = "43494b"
var library = Materials.new()
var workshop = preload("res://scripts/art/workshop.gd").new()
var catalog
var cache = {}
var shapes = {}
var batches = {}
var letters = []
var lights = []
var rng = RandomNumberGenerator.new()
var ink = ""
var palette = 0


func setup(book):
	catalog = book
	var cube = BoxMesh.new()
	cube.size = Vector3.ONE
	shapes.box = cube
	shapes.soft = rounded_box(.095)
	shapes.edge = rounded_box(.032)
	for pair in [["ball", 14, 7], ["bud", 7, 3], ["orb", 24, 12]]:
		var m = SphereMesh.new()
		m.radius = .5
		m.height = 1.
		m.radial_segments = pair[1]
		m.rings = pair[2]
		shapes[pair[0]] = m
	for pair in [["rod", 10, .5], ["tube", 22, .5], ["pot", 18, .36]]:
		var m = CylinderMesh.new()
		m.top_radius = .5
		m.bottom_radius = pair[2]
		m.height = 1.
		m.radial_segments = pair[1]
		m.rings = 0
		shapes[pair[0]] = m


func rounded_box(radius):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var unit = .5 - radius
	var guide = [-.5, -unit, unit, .5]
	for n in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]:
		var u = Vector3.RIGHT if abs(n.x) < .5 else Vector3.UP
		var v = u.cross(n)
		for x in 3:
			for y in 3:
				for index in [0, 1, 3, 0, 3, 2]:
					var p = n * .5 + u * guide[x + index % 2] + v * guide[y + int(index / 2)]
					var anchor = p.clamp(-Vector3.ONE * unit, Vector3.ONE * unit)
					var normal = (p - anchor).normalized()
					st.set_normal(normal)
					st.set_uv(Vector2(p.dot(u), p.dot(v)) + Vector2(.5, .5))
					st.add_vertex(anchor + radius * normal)
	st.index()
	st.generate_tangents()
	return st.commit()


func tint(code, delta = .07):
	var c = Color(code) if code is String else code
	var f = rng.randf_range(-delta, delta)
	return c.lightened(f) if f > 0 else c.darkened(-f)


func part(shape, mat, c, pos, size, axes = Basis.IDENTITY):
	var key = shape + "/" + mat
	if not batches.has(key):
		batches[key] = []
	var color = Color(c) if c is String else c
	var tr = Transform3D(axes * Basis.from_scale(size), pos)
	batches[key].append([tr, color.srgb_to_linear()])


func box(x, y, z, w, h, d, c, m = "wood_plank", shape = "edge", rot = Vector3.ZERO):
	part(shape, m, c, Vector3(x, y, z), Vector3(w, h, d), Basis.from_euler(rot))


func ball(x, y, z, w, h, d, c, m = "paint", shape = "ball", rot = Vector3.ZERO):
	part(shape, m, c, Vector3(x, y, z), Vector3(w, h, d), Basis.from_euler(rot))


func span(a, b, w, d, c, m = "wood_plank", shape = "box"):
	var axis = (b - a).normalized()
	var cross_axis = Vector3.RIGHT if abs(axis.x) < .92 else Vector3.BACK
	var side = axis.cross(cross_axis).normalized()
	var axes = Basis(axis.cross(side), axis, side)
	part(shape, m, c, (a + b) * .5, Vector3(w, a.distance_to(b), d), axes)


func rod(a, b, diam, c, m = "metal", shape = "rod"):
	span(a, b, diam, diam, c, m, shape)


func pole(x, y, z, diam, h, c, m = "metal", shape = "tube"):
	part(shape, m, c, Vector3(x, y + h * .5, z), Vector3(diam, h, diam))


func text(words, x, y, z, height, color, vertical = false):
	if vertical:
		var chars = PackedStringArray()
		for ch in words:
			chars.append("｜" if ch == "ー" else ch)
		words = "\n".join(chars)
	letters.append([words, Vector3(x, y, z), height, Color(color)])


func lamp(x, y, z, radius, intensity, color = "ffad55"):
	lights.append([Vector3(x, y, z), radius, intensity, Color(color)])


func reset(seed_value):
	batches = {}
	letters = []
	lights = []
	rng.seed = seed_value


func model(id, swatch = 0):
	var key = id + "_" + str(swatch)
	if cache.has(key):
		return cache[key]
	batches = {}
	letters = []
	lights = []
	palette = swatch
	rng.seed = hash(id)
	ink = catalog.swatch(id, palette)
	var replacement = library.prop(id)
	if not replacement:
		var source = workshop.fetch(id)
		if source:
			cache[key] = workshop.recipe(self, id, source)
			return cache[key]
	if replacement:
		var info = catalog.items.get(id, {"w": 117, "h": 44})
		var quad = QuadMesh.new()
		quad.size = Vector2(1., 1.)
		shapes[key] = quad
		part(
			key,
			"prop",
			"ffffff",
			Vector3(0, info.h * .02, 0),
			Vector3(info.w * .04, info.h * .04, 1)
		)
	elif id == "train" or id == "rail":
		Transit.build(self, id)
	elif id in ["sakura", "tree", "bush", "ivy", "pot"]:
		Garden.build(self, id)
	elif id in ["cat", "owner", "guest", "girl", "reader", "birds"]:
		Residents.build(self, id)
	elif catalog.items[id].group <= 2:
		Architecture.build(self, id)
	else:
		Props.build(self, id)
	var recipe = bake(replacement)
	cache[key] = recipe
	return recipe


func bake(replacement = null):
	var surfaces = []
	var bounds = AABB()
	for key in batches:
		var kind = key.get_slice("/", 0)
		var mat_id = key.get_slice("/", 1)
		var mat = replacement[0] if replacement else library.material(mat_id)
		var group = MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.use_colors = true
		group.mesh = shapes[kind]
		group.instance_count = batches[key].size()
		var boxes = []
		var region = AABB()
		for i in group.instance_count:
			var item = batches[key][i]
			group.set_instance_transform(i, item[0])
			group.set_instance_color(i, item[1])
			var bb = item[0] * group.mesh.get_aabb()
			if replacement:
				bb = bb.grow(.001)
			region = region.merge(bb) if i > 0 else bb
			boxes.append([bb, item[0].affine_inverse()])
		bounds = bounds.merge(region) if surfaces.size() > 0 else region
		group.custom_aabb = region
		surfaces.append([group, mat, region, boxes, kind])
	return {
		"surfaces": surfaces,
		"bounds": bounds,
		"lights": lights,
		"words": letters,
		"override": replacement
	}


func assemble(recipe, ghost = false, with_lights = true):
	var root = Node3D.new()
	root.set_meta("recipe", recipe)
	if recipe.has("model"):
		workshop.mount(root, recipe, ghost)
	for surface in recipe.surfaces:
		var mesh = MultiMeshInstance3D.new()
		mesh.multimesh = surface[0]
		mesh.material_override = surface[1]
		if ghost:
			mesh.transparency = .48
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif recipe.override:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		root.add_child(mesh)
	for txt in recipe.words:
		var label = Label3D.new()
		label.font = library.font
		if recipe.has("model"):
			label.font = library.brush
			label.rotation.z = sin(txt[1].x * 12.4 + txt[1].y * 7.021) * .052
		label.font_size = 144
		label.pixel_size = txt[2] / 144.
		label.outline_size = 0
		label.text = txt[0]
		label.modulate = txt[3]
		label.position = txt[1]
		label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		label.shaded = false
		label.double_sided = true
		if ghost:
			label.modulate.a = .5
		root.add_child(label)
	if not ghost and with_lights:
		for l in recipe.lights:
			var light = OmniLight3D.new()
			light.position = l[0]
			light.omni_range = l[1]
			light.light_color = l[3]
			light.light_energy = l[2] * (.155 + library.power)
			light.set_meta("watt", l[2])
			root.add_child(light)
	return root


func make(id, color = 0, ghost = false, with_lights = true):
	return assemble(model(id, color), ghost, with_lights)
