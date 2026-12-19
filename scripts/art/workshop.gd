extends RefCounted

# Raw GLBs also load from a clean checkout without editor import metadata.
const ROOT = "res://assets/models/"
const MODELS = [
	"ivy",
	"bush",
	"pot",
	"tree",
	"sakura",
	"shop",
	"plaster",
	"lattice",
	"hip",
	"gable",
	"dormer",
	"cafe",
	"cloth",
	"noren",
	"sign",
	"neon",
	"train",
	"cycle"
]
var sources = {}
var dyes = {}


func fetch(id):
	if id in ["swing", "lamp"]:
		id = "lantern"
	if not id in MODELS and id not in ["lantern", "revetment", "porch"]:
		return null
	if sources.has(id):
		return sources[id]
	sources[id] = null
	var file = ROOT + id + ".glb"
	if not FileAccess.file_exists(file):
		return null
	var state = GLTFState.new()
	var reader = GLTFDocument.new()
	if reader.append_from_buffer(FileAccess.get_file_as_bytes(file), ROOT, state) != OK:
		return null
	var tree = reader.generate_scene(state)
	if not tree:
		return null
	var bodies = tree.find_children("*", "MeshInstance3D", true, false)
	if tree is MeshInstance3D:
		bodies.append(tree)
	if bodies.size() == 1:
		var mesh = bodies[0].mesh
		var tags = []
		for i in mesh.get_surface_count():
			tags.append(mesh.surface_get_material(i).resource_name)
		sources[id] = {"mesh": mesh, "tags": tags, "pick": {}}
	tree.free()
	return sources[id]


func pigment(k, tag):
	var kind = tag.trim_suffix("_dye")
	var tint = k.ink if tag.ends_with("_dye") else ""
	var key = tag + tint
	if dyes.has(key):
		return dyes[key]
	var master = k.library.material(kind)
	# Lighting, window glass and animated neon use the original live materials.
	if tint == "" and kind != "leaf":
		return master
	var m = master.duplicate()
	if tint != "":
		m.albedo_color = Color(tint)
	if kind == "leaf":
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.backlight_enabled = true
		m.backlight = Color(.38, .30, .24)
	if kind == "lantern":
		k.library.lanterns.append(m)
	dyes[key] = m
	return m


func recipe(k, id, source):
	var materials = []
	for tag in source.tags:
		materials.append(pigment(k, tag))
	match id:
		"shop":
			for x in [-1.04, -.19, .88]:
				k.lamp(x, 1.07, -.46, 1.625, 1.53)
			k.lamp(.101, .915, .147, 1.734, .376, "ff9a4c")
		"neon":
			lettering(k, id)
			k.lamp(0, .867, .165, 1.31, .41, "ff476c")
		"lamp", "swing":
			k.lamp(0, .419, .214, 1.41, .571, "ff782e")
			k.text("麺" if id == "lamp" else "酒", 0., .416, .248, .209, "301d17")
		"porch":
			for j in range(4):
				k.text(
					"中華そば"[j],
					-.673 + j * .338,
					.296 + sin(3.4 * j) * .009,
					.509,
					[.227, .239, .209, .224][j],
					"ffe4ad"
				)
			k.text("晴", .718, .269, .51, .092, "ffe3a8")
		"train":
			k.text("晴 川 電 鉄", 0, .486, .532, .097, "f6cf84")
			k.text("1 0 3", 2.012, .486, .534, .069, "fff0bf")
		"cafe", "sign", "cloth", "noren":
			lettering(k, id)
	return {
		"surfaces": [],
		"bounds": source.mesh.get_aabb(),
		"lights": k.lights,
		"words": k.letters,
		"override": null,
		"model": source,
		"finishes": materials
	}


func lettering(k, id):
	match id:
		"cafe":
			for j in 4:
				k.text(
					"海風茶屋"[j],
					-.489 + j * .327,
					.249 + sin(j * 4.2) * .009,
					.144,
					[.29, .308, .277, .303][j],
					"452015"
				)
			k.text("茶", .689, .222, .152, .106, "fff1ce")
		"sign":
			k.text("ゆ", 0, 1.046, .144, .412, "fff1cd")
			k.text("湯 処", 0, .44, .144, .145, "fff1cd")
		"neon":
			for j in 4:
				k.text(
					"ラ｜メン"[j],
					.015 * sin(j * 4.4),
					1.48 - j * .369,
					.169,
					[.326, .31, .36, .341][j],
					"fff3cf"
				)
		"cloth", "noren":
			var chars = "ラーメン" if id == "cloth" else "弥生"
			var w = 1.4 if id == "cloth" else 1.24
			for j in chars.length():
				var x = ((j + .5) / chars.length() - .5) * w
				k.text(
					chars[j],
					x,
					.32 + sin(j * 2.16) * .017,
					.072,
					.286 if id == "cloth" else .342,
					"ffecca"
				)


static func mount(node, recipe, ghost):
	var body = MeshInstance3D.new()
	body.mesh = recipe.model.mesh
	for i in recipe.finishes.size():
		body.set_surface_override_material(i, recipe.finishes[i])
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	if ghost:
		body.transparency = .48
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(body)


# Lazy blocks of consecutive triangles share one bounds test. Leaf gaps remain
# transparent to the eyedropper. The cache is shared across colours and poses.
static func intersect(source, origin, ray):
	var hit = source.pick
	if hit.is_empty():
		var faces = source.mesh.get_faces()
		var boxes: Array[AABB] = []
		for i in range(0, faces.size(), 192):
			var region = AABB(faces[i], Vector3.ZERO)
			for j in range(i + 1, mini(i + 192, faces.size())):
				region = region.expand(faces[j])
			boxes.append(region.grow(.0001))
		hit.faces = faces
		hit.boxes = boxes
	var best = INF
	var tris: PackedVector3Array = hit.faces
	for j in hit.boxes.size():
		if hit.boxes[j].intersects_ray(origin, ray) == null:
			continue
		for i in range(j * 192, mini((j + 1) * 192, tris.size()), 3):
			var p = Geometry3D.ray_intersects_triangle(
				origin, ray, tris[i], tris[i + 1], tris[i + 2]
			)
			if p != null:
				best = minf(best, (p - origin).dot(ray) / ray.length_squared())
	return best
