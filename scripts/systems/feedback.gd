extends Node3D

var players = []
var stage


func setup(s):
	stage = s
	for hz in [448, 768, 926, 356]:
		var player = AudioStreamPlayer.new()
		var wav = AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = 22050
		var data = PackedByteArray()
		data.resize(6000)
		var rng = RandomNumberGenerator.new()
		rng.seed = hz
		for j in 3000:
			var t = float(j) / wav.mix_rate
			var x = TAU * hz * t
			var v = (
				(.56 * sin(x) + .22 * sin(1.97 * x) + .12 * sin(.51 * x))
				* exp((-30. if hz == 768 else -43.) * t)
			)
			v += rng.randf_range(-.41, .41) * exp(-490 * t)
			data.encode_s16(j * 2, int(clampf(v, -1., 1.) * 20000))
		wav.data = data
		player.stream = wav
		player.max_polyphony = 6
		player.volume_db = -9
		add_child(player)
		players.append(player)


func tap(at, family):
	var delay = create_tween()
	delay.tween_interval(.12)
	delay.tween_callback(impact.bind(at, family))


func impact(at, family):
	if not visible:
		return
	var player = players[family]
	player.pitch_scale = randf_range(.956, 1.048)
	player.play()
	var powder = SphereMesh.new()
	powder.radial_segments = 7
	powder.rings = 3
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(.99, .854, .684, .48)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	powder.material = mat
	for i in 16:
		var a = TAU * i / 16. + randf_range(-.1, .1)
		var dir = Vector3(cos(a), 0, sin(a) * .61)
		var dust = MeshInstance3D.new()
		dust.mesh = powder
		dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(dust)
		dust.position = at + dir * .18 + Vector3.UP * .026
		dust.scale = Vector3.ONE * randf_range(.036, .072)
		var tw = dust.create_tween().set_parallel()
		var target = (
			dust.position + dir * randf_range(.15, .39) + Vector3.UP * randf_range(.044, .13)
		)
		tw.tween_property(dust, "position", target, .34).set_trans(Tween.TRANS_SINE).set_ease(
			Tween.EASE_OUT
		)
		tw.tween_property(dust, "transparency", 1., .35)
		tw.chain().tween_callback(dust.queue_free)
