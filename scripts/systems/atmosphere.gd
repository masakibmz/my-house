extends Node

const PERIOD = 12.0
# Zenith, horizon, sunlight, ambient, water, deep water, glint, clouds, town, sun disk
const COLORS = [
	[
		"73aacb",
		"ffe6ca",
		"ffe7bb",
		"fff3e9",
		"52aba6",
		"114653",
		"fff4ce",
		"fff4e3",
		"ffffff",
		"ffefbb"
	],
	[
		"957fa0",
		"ffb273",
		"ffb16c",
		"e8c6d9",
		"d98a64",
		"563f62",
		"ffdd94",
		"ffb48e",
		"d298a2",
		"ff9f41"
	],
	[
		"0a1126",
		"273964",
		"7993ce",
		"9ebaf6",
		"154479",
		"102543",
		"7298cd",
		"464d75",
		"4b5686",
		"96beea"
	],
	[
		"82c8e6",
		"ffe4da",
		"ffe6d2",
		"fff1fb",
		"79cfca",
		"4196ae",
		"ffdeee",
		"fff0ed",
		"ffe8ef",
		"fff4d5"
	]
]
const POWER = [
	[2.23, 0.392, 0.0, 0.0, 0.0, -36.0, 54.0],
	[1.337, 0.435, 0.695, 0.0, 0.0, -21.0, 65.0],
	[0.19, 0.316, 1.37, 1.0, 0.0, -55.0, 25.0],
	[1.24, 0.67, 0.0, 0.0, 1.0, -44.0, 34.0]
]
var mode = 0
var phase = 0.0
var frozen = false
var coast
var stage
var blend = 1.0
var now = []
var start = []
var goal = []


func setup(c, b):
	coast = c
	stage = b
	switch(0, true)


func switch(index, instant = false):
	mode = index
	goal = []
	for c in COLORS[index]:
		goal.append(Color(c))
	goal.append_array(POWER[index])
	start = goal.duplicate() if now.is_empty() else now.duplicate()
	blend = 1.0 if instant else 0.0
	paint()


func paint():
	var u = smoothstep(0., 1., blend)
	now = []
	for i in goal.size():
		now.append(lerp(start[i], goal[i], u))
	var sky = coast.sky
	sky.set_shader_parameter("high_color", now[0])
	sky.set_shader_parameter("low_color", now[1])
	sky.set_shader_parameter("sun_color", now[9])
	sky.set_shader_parameter("moon", now[13])
	coast.sun.light_color = now[2]
	coast.sun.light_energy = now[10]
	coast.sun.rotation_degrees = Vector3(now[15], now[16], 0)
	coast.env.ambient_light_color = now[3]
	coast.env.ambient_light_energy = now[11]
	coast.env.glow_intensity = 0.12 + now[12] * .265
	coast.water.set_shader_parameter("shallow", now[4])
	coast.water.set_shader_parameter("deep_color", now[5])
	coast.water.set_shader_parameter("spark", now[6])
	coast.water.set_shader_parameter("night", now[13])
	coast.weather.set_shader_parameter("rain", now[13])
	coast.rain_glaze.set_shader_parameter("rain", now[13])
	coast.weather.set_shader_parameter("blossom", now[14])
	sky.set_shader_parameter("cloud_color", now[7])
	coast.fill.light_energy = .125 + .29 * now[13]
	coast.rim.light_energy = .94 - .67 * now[13]
	stage.illumination(now[12])


func seek(seconds):
	phase = fposmod(seconds, PERIOD) / PERIOD
	coast.tick(phase)
	stage.animate(phase)


func _process(delta):
	if frozen:
		return
	if blend < 1.0:
		blend = minf(1., blend + delta * 1.4)
		paint()
	seek(phase * PERIOD + delta)
