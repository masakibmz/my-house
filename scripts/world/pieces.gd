extends Node3D
const HEIGHTS = [-3.34, -2.13, -.93, 0., .134, .545, 1.287]
const MOVING = [
	"steam", "swing", "cloth", "wash", "cat", "girl", "guest", "owner", "reader", "birds", "rail"
]
const ModelPick = preload("res://scripts/world/model_pick.gd")
const CONTACT = {
	"sakura": 1.1,
	"tree": 1.07,
	"bench": 1.67,
	"fence": 2.74,
	"cycle": 1.564,
	"street": .69,
	"pole": .48,
	"pot": .79,
	"bush": 1.53,
	"vend": 1.244,
	"post": .74,
	"step": 1.89,
	"shop": 4.166,
	"wood": 4.01,
	"tile": 4.01,
	"plaster": 4.01,
	"concrete": 4.01,
	"arch": 3.995,
	"narrow": 2.06,
	"stone": 2.62,
	"stairs": 2.49,
	"door": 1.045,
	"owner": .407,
	"reader": .41,
	"guest": .403
}
var contact = QuadMesh.new()
var kit
var nodes = {}
var actions = {}
var power = 0.
var phase = 0.
var plume_shader = preload("res://shaders/steam.gdshader")
var plume = QuadMesh.new()


func setup(source):
	kit = source
	var ink = ShaderMaterial.new()
	ink.shader = load("res://shaders/contact.gdshader")
	ink.render_priority = -5
	contact.material = ink
	plume.size = Vector2(2.17, 1.86)


func illumination(energy):
	power = energy
	kit.library.illuminate(power)
	for root in nodes.values():
		for light in root.get_meta("lights"):
			light.light_energy = light.get_meta("watt") * (.155 + power)


static func depth(layer):
	return HEIGHTS[clampi(layer, 0, 6)]


static func location(d):
	var offset = .0
	if (
		d.id
		in [
			"lamp",
			"swing",
			"bush",
			"pot",
			"street",
			"birds",
			"reader",
			"girl",
			"cat",
			"guest",
			"owner",
			"ac"
		]
	):
		offset = .058
	if d.id in ["sign", "neon", "noren", "cloth", "cafe", "mart", "ivy"]:
		offset = .071
	return Vector3(d.x, d.y, depth(d.layer) + offset + (d.uid % 149) * .000024)


func preview(id, swatch):
	var ghost = Node3D.new()
	var content = kit.make(id, swatch, true)
	ghost.add_child(content)
	return ghost


func pose(root, d):
	root.position = location(d)
	var basis3 = Basis(Vector3.UP, d.get("turn", 0.))
	var flip = d.flip and d.id != "rail"
	root.basis = basis3 * Basis.from_scale(Vector3(-1 if flip else 1, d.get("stretch", 1.), 1))
	for child in root.get_child(0).get_children():
		if child is Label3D:
			child.scale.x = -1. if flip else 1.


func spawn(d, pop):
	var root = Node3D.new()
	var content = kit.make(d.id, d.get("swatch", 0))
	root.name = "Piece" + str(d.uid)
	root.add_child(content)
	root.set_meta("entry", d)
	var lights = []
	for child in content.get_children():
		if child is OmniLight3D:
			lights.append(child)
	root.set_meta("lights", lights)
	if d.y < .015 and d.layer > 0 and CONTACT.has(d.id):
		var foot = MeshInstance3D.new()
		foot.mesh = contact
		foot.position = Vector3(0, .011 - d.y, 0.)
		foot.rotation_degrees.x = -90
		foot.scale = Vector3(CONTACT[d.id], minf(.921, CONTACT[d.id] * .66), 1.)
		foot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(foot)
	nodes[d.uid] = root
	add_child(root)
	pose(root, d)
	if d.id in MOVING:
		actions[d.uid] = [d, root, content]
	if d.id == "steam":
		var wisp = MeshInstance3D.new()
		var fog = ShaderMaterial.new()
		fog.shader = plume_shader
		fog.set_shader_parameter("seed", d.x * 3.17)
		wisp.mesh = plume
		wisp.position = Vector3(.417, .711 + .93, 0)
		wisp.material_override = fog
		wisp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.set_meta("steam", fog)
		root.add_child(wisp)
	elif d.id == "rail":
		for side in [-1, 1]:
			var car = kit.make("train")
			root.add_child(car)
		for j in range(-10, 11):
			if j == 0:
				continue
			var section = kit.make("rail")
			section.position.x = j * 4.64
			root.add_child(section)
	if pop:
		var resting = root.position
		root.position.y += .224
		var motion = root.create_tween()
		root.set_meta("arrival", motion)
		motion.tween_property(root, "position", resting, .124).set_trans(Tween.TRANS_QUAD).set_ease(
			Tween.EASE_IN
		)
		(
			motion
			. tween_property(root, "position", resting + Vector3.UP * .039, .068)
			. set_trans(Tween.TRANS_QUAD)
			. set_ease(Tween.EASE_OUT)
		)
		(
			motion
			. tween_property(root, "position", resting, .106)
			. set_trans(Tween.TRANS_BOUNCE)
			. set_ease(Tween.EASE_OUT)
		)
	animate_one(d, root, content)


func settle():
	for root in nodes.values():
		if root.has_meta("arrival"):
			var tween = root.get_meta("arrival")
			if tween and tween.is_valid():
				tween.kill()
			root.remove_meta("arrival")
			root.position = location(root.get_meta("entry"))


func remove_piece(uid):
	if nodes.has(uid):
		nodes[uid].hide()
		nodes[uid].queue_free()
		nodes.erase(uid)
		actions.erase(uid)


func clear_all():
	for uid in nodes.keys():
		remove_piece(uid)


func pick(cam, mouse):
	return ModelPick.hit(nodes, cam.project_ray_origin(mouse), cam.project_ray_normal(mouse))


func animate(t):
	phase = t
	kit.library.animate(t)
	for e in actions.values():
		animate_one(e[0], e[1], e[2])


func animate_one(d, root, body):
	var a = TAU * phase
	var beat = sin(a * 3 + d.x)
	match d.id:
		"swing", "cloth", "wash":
			var pivot = Vector3.UP * (.901 if d.id == "swing" else .664)
			body.rotation.z = beat * (.105 if d.id == "swing" else .023)
			body.position = pivot - body.basis * pivot
		"cat", "reader", "owner", "girl", "guest", "birds":
			body.scale.y = 1. + beat * (.064 if d.id == "cat" else .019)
			if d.id == "birds":
				body.position.y = pow(maxf(0., cos(4 * a)), 18) * .09
			if d.id in ["guest", "reader"]:
				body.rotation.z = .036 * sin(2 * a)
		"rail":
			for i in 2:
				var train = root.get_child(1 + i)
				train.position = Vector3(
					(phase - .5) * 68. * (-1 if d.flip else 1) - d.x + (i - .5) * 4.76, .253, 0
				)
		"steam":
			var fog = root.get_meta("steam")
			fog.set_shader_parameter("phase", phase)
			fog.set_shader_parameter("night", clampf(power * .671, 0., 1.))
