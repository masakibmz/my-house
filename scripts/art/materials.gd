extends RefCounted

# Grain frequency, normal strength, roughness, metallicity, UV repeats per metre.
const SURFACES = {
	"roof_tile": [.032, 2.2, .47, .08, 1.1],
	"stone_wall": [.039, 5.3, .93, 0., .815],
	"plaster": [.13, 2.75, .87, 0., 1.1],
	"wood_plank": [.06, 2.5, .67, 0., .976],
	"metal": [.07, 1.05, .34, .54, 1.5],
	"paint": [.055, 1., .46, .12, 1.6],
	"cloth": [.19, 2., .9, 0., 1.55],
	"leaf": [.06, 3.3, .77, 0., 3.5],
	"paving": [.047, 3.5, .82, .015, 1.6],
	"glass": [0., 0., .13, .14, 1.],
	"bulb": [0., 0., .36, .07, 1.],
	"room": [.08, 1.3, .77, 0., 1.],
	"neon": [0., 0., .25, .12, 1.],
	"lantern": [.118, 1.55, .68, 0., 1.],
	"paper": [.12, 1.6, .67, 0., 1.]
}
const ALIASES = {"bush": "hydrangea", "cafe": "sign_cafe"}
const EMISSION = {
	"lantern": "ff4b19", "bulb": "ffb455", "room": "ff963b", "paper": "ffad68", "neon": "ff496d"
}
var mats = {}
var lanterns = []
var props = {}
var external = []
var power = 0.
var font = SystemFont.new()
var brush = SystemFont.new()
var base_dir = "res://assets/"


func _init(path = "res://assets/"):
	base_dir = path
	font.font_names = PackedStringArray(
		["Yu Mincho", "SimSun", "Microsoft YaHei", "Noto Serif CJK JP"]
	)
	font.font_weight = 700
	font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	font.generate_mipmaps = true
	brush.font_names = PackedStringArray(["KaiTi", "Yu Mincho", "STKaiti", "Noto Serif CJK JP"])
	brush.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	brush.generate_mipmaps = true
	brush.font_weight = 700


func read_image(path):
	if not FileAccess.file_exists(path):
		return null
	var data = FileAccess.get_file_as_bytes(path)
	if data.size() < 24 or data.slice(0, 8) != PackedByteArray([137, 80, 78, 71, 13, 10, 26, 10]):
		return null
	var img = Image.new()
	if img.load_png_from_buffer(data) != OK:
		return null
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	external.append(path)
	return img


func prop(id):
	if props.has(id):
		return props[id]
	var img = read_image(base_dir + "props/" + id + ".png")
	if not img and ALIASES.has(id):
		img = read_image(base_dir + "props/" + ALIASES[id] + ".png")
	if not img:
		props[id] = null
		return null
	var mat = StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = .42
	mat.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .8
	props[id] = [mat, img]
	return props[id]


func material(id):
	if mats.has(id):
		return mats[id]
	var settings = SURFACES[id]
	var m = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = settings[2]
	m.metallic = settings[3]
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * settings[4]
	var path = base_dir + "textures/" + id
	var albedo = read_image(path + ".png")
	var normal = read_image(path + "_normal.png")
	if base_dir == "res://assets/" and not albedo:
		albedo = read_image("res://assets/patina/" + id + ".png")
		if albedo and not normal:
			normal = albedo.duplicate()
			normal.clear_mipmaps()
			normal.bump_map_to_normal_map(settings[1] * 1.62)
			normal.generate_mipmaps(true)
	if settings[0] > 0. and (not albedo or not normal):
		var noise = FastNoiseLite.new()
		noise.seed = int(hash(id) % 100000)
		noise.frequency = settings[0]
		noise.fractal_octaves = 5
		var grain = noise.get_seamless_image(512, 512)
		if id == "wood_plank":
			grain.resize(512, 96, Image.INTERPOLATE_BILINEAR)
			grain.resize(512, 512, Image.INTERPOLATE_CUBIC)
		grain.convert(Image.FORMAT_RGBA8)
		if not normal:
			normal = grain.duplicate()
			normal.bump_map_to_normal_map(settings[1])
			normal.generate_mipmaps(true)
		if not albedo:
			var wash = Image.create_empty(512, 512, false, Image.FORMAT_RGBA8)
			wash.fill(Color(1, 1, 1, .46 if id in ["stone_wall", "wood_plank", "paving"] else .64))
			grain.blend_rect(wash, Rect2i(0, 0, 512, 512), Vector2i.ZERO)
			grain.generate_mipmaps()
			albedo = grain
	if albedo:
		m.albedo_texture = ImageTexture.create_from_image(albedo)
	if normal:
		m.normal_enabled = true
		m.normal_texture = ImageTexture.create_from_image(normal)
		m.normal_scale = .34 if id != "stone_wall" else .67
	if id == "glass":
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(.59, .79, .85, .085)
		m.clearcoat_enabled = true
		m.clearcoat = .82
		m.clearcoat_roughness = .14
	if id in EMISSION:
		m.emission_enabled = true
		m.emission = Color(EMISSION[id])
	mats[id] = m
	illuminate(power)
	return m


func illuminate(p):
	power = p
	if mats.has("lantern"):
		mats.lantern.emission_energy_multiplier = .119 + .84 * p
	for m in lanterns:
		m.emission_energy_multiplier = .14 + .776 * p
	if mats.has("room"):
		mats.room.emission_energy_multiplier = .025 + p * .21
	if mats.has("bulb"):
		mats.bulb.emission_energy_multiplier = .44 + 2.35 * p
	if mats.has("paper"):
		mats.paper.emission_energy_multiplier = .045 + .58 * p
	if mats.has("neon"):
		mats.neon.emission_energy_multiplier = .08 + p * 1.38


func animate(t):
	if mats.has("neon"):
		mats.neon.emission_energy_multiplier = (
			.04
			+ power * (.53 + .091 * sin(TAU * 6 * t) - .32 * pow(maxf(0., cos(TAU * 3 * t)), 52))
		)
	if mats.has("paving"):
		mats.paving.roughness = lerpf(.85, .22, clampf((power - .65) * 1.1, 0, 1))
