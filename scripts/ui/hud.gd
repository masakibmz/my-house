extends Control

const PANEL = Color("102333e6")
const LIGHT = Color("fff5de")
const MUTED = Color("afc5ce")
const MINT = Color("a7ead5")
const ORANGE = Color("ffd095")
const DARK = Color("122b38")
const CHIP = Color("e0f4ff14")
var regular: SystemFont
var bold: SystemFont
var book
var builder
var mood
var output
var atlas
var category = 4
var photo = false
var clean = false
var help = false
var slots = false
var page = 0
var zones = []
var pointer = Vector2(-1, -1)
var toast = ""
var toast_time = 0.
var hover = ""
var guide = false


func setup(c, b, atmos, exporter, source):
	book = c
	builder = b
	mood = atmos
	output = exporter
	atlas = source
	regular = SystemFont.new()
	regular.font_names = PackedStringArray(
		["Microsoft YaHei UI", "Microsoft YaHei", "Noto Sans CJK SC", "PingFang SC"]
	)
	bold = regular.duplicate()
	bold.font_weight = 700
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	size = Vector2(1440, 810)
	builder.message.connect(notify)
	builder.changed.connect(queue_redraw)
	output.status.connect(notify)
	output.refresh.connect(queue_redraw)


func notify(note):
	toast = note
	toast_time = 3.25
	queue_redraw()


func _process(delta):
	if toast_time > 0:
		toast_time -= delta
		if toast_time <= 0:
			queue_redraw()


func hit(at):
	if clean:
		return ""
	for z in range(zones.size() - 1, -1, -1):
		if zones[z][0].has_point(at):
			return zones[z][1]
	if slots or help or output.busy:
		return "dismiss"
	return ""


func card(r, color, rounding = 12, edge = Color.TRANSPARENT, shadow = false):
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(rounding)
	if edge.a > 0:
		style.set_border_width_all(1)
		style.border_color = edge
	if shadow:
		style.shadow_color = Color("0b1e324c")
		style.shadow_size = 11
		style.shadow_offset = Vector2(0, 4)
	draw_style_box(style, r)


func panel(x, y, w, h, r = 15):
	var rect = Rect2(x, y, w, h)
	card(rect, PANEL, r, Color("ebf5ff33"), true)
	zones.append([rect, "panel"])


func label(
	content, x, y, w, h, sz = 16, color = LIGHT, strong = false, align = HORIZONTAL_ALIGNMENT_CENTER
):
	var face = bold if strong else regular
	var baseline = y + h * .5 + (face.get_ascent(sz) - face.get_descent(sz)) * .5
	draw_string(face, Vector2(x, round(baseline)), content, align, w, sz, color)


func button(id, content, x, y, w, h, active = false, sz = 16, accent = MINT):
	var r = Rect2(x, y, w, h)
	zones.append([r, id])
	var fill = accent if active else (Color("ffffff2e") if r.has_point(pointer) else CHIP)
	card(r, fill, 9)
	label(content, x, y, w, h, sz, DARK if active else LIGHT, active)


func emblem(x, y):
	var c = Vector2(x, y)
	draw_circle(c, 18, MINT)
	draw_circle(c + Vector2(4, -4), 6, DARK)
	for i in 3:
		draw_line(c + Vector2(-11, 2 + i * 4), c + Vector2(11 - i * 2, 2 + i * 4), DARK, 2)
	draw_polyline(
		PackedVector2Array([c + Vector2(-13, 0), c + Vector2(-6, -7), c + Vector2(1, 0)]),
		DARK,
		2,
		true
	)


func weather_icon(i, c, col):
	match i:
		0, 1:
			draw_circle(c, 5, col)
			for n in 8:
				var v = Vector2.from_angle(n * PI / 4.)
				if i == 0 or v.y <= .01:
					draw_line(c + v * 7, c + v * 10, col, 1.8, true)
			if i == 1:
				draw_line(c + Vector2(-10, 5), c + Vector2(10, 5), col, 1.8)
				draw_line(c + Vector2(-6, 9), c + Vector2(6, 9), col, 1.8)
		2:
			for u in [-5, 0, 5]:
				draw_circle(c + Vector2(u, -2 - 2 * int(u == 0)), 4.5, col)
				draw_line(c + Vector2(u, 4), c + Vector2(u - 2, 8), col, 2, true)
		3:
			for n in 5:
				draw_circle(c + Vector2.from_angle(n * TAU / 5.) * 5, 4, col)
			draw_circle(c, 2, PANEL)


func weather_tabs():
	panel(474, 22, 492, 56)
	for i in 4:
		var x = 482 + i * 120
		var r = Rect2(x, 30, 116, 40)
		var col = [ORANGE, Color("ffb2a0"), Color("abccff"), Color("ffbfce")][i]
		var on = mood.mode == i
		zones.append([r, "sky" + str(i)])
		if on or r.has_point(pointer):
			card(r, col if on else CHIP, 9)
		weather_icon(i, Vector2(x + 21, 50), DARK if on else col)
		label(book.WEATHER[i], x + 35, 30, 75, 40, 16, DARK if on else LIGHT, on)


func camera_icon(cx, cy):
	card(Rect2(cx - 11, cy - 7, 22, 16), DARK, 4)
	card(Rect2(cx - 6, cy - 10, 11, 6), DARK, 2)
	draw_circle(Vector2(cx, cy + 1), 5, MINT)
	draw_circle(Vector2(cx, cy + 1), 3, DARK)


func tools():
	panel(22, 22, 225, 61)
	emblem(55, 52)
	label("晴 川 造 景 盒", 82, 28, 133, 28, 19, LIGHT, true)
	label("H A R U K A W A    /    0.3", 80, 54, 141, 18, 10, MINT, true)
	button("help", "?", 208, 39, 27, 27, false, 17)
	var train_on = builder.without_train().size() < builder.pieces.size()
	panel(259, 25, 117, 54)
	button("train", "电车   开" if train_on else "电车   关", 267, 33, 101, 38, train_on, 15)
	panel(1000, 22, 418, 56)
	button("undo", "撤销", 1008, 30, 55, 40, false, 15)
	button("redo", "重做", 1067, 30, 55, 40, false, 15)
	button("replay", "回放", 1126, 30, 55, 40, false, 15)
	button("files", "存档", 1185, 30, 55, 40, slots, 15)
	button("demo", "演示街景", 1244, 30, 79, 40, false, 15)
	button("photo", "     取景", 1327, 30, 83, 40, true, 16)
	camera_icon(1347, 50)
	palette()
	panel(320, 731, 685, 57)
	button("move", "M   移动", 330, 740, 104, 39, builder.moving, 15)
	var colors = book.shades(builder.selection)
	if not colors.is_empty():
		panel(1013, 731, 157, 57)
		label("C", 1017, 739, 34, 39, 16, MUTED, true)
		for i in colors.size():
			var center = Vector2(1062 + i * 28, 759)
			zones.append([Rect2(center - Vector2(13, 19), Vector2(26, 38)), "swatch" + str(i)])
			if i == builder.swatch:
				draw_circle(center, 12., MINT, true, -1, true)
				draw_circle(center, 10., DARK, true, -1, true)
			draw_circle(center, 8.5, Color(colors[i]), true, -1, true)
	if builder.moving:
		panel(530, 677, 380, 43, 12)
		var hint = "点击并拖动模型    ·    Esc 退出移动"
		if builder.focused >= 0:
			hint = book.items[builder.selection].title + "    ·    滚轮移层   F 镜像   C 配色"
		label(hint, 530, 677, 380, 43, 15, MINT)
	button("flip", "F   镜像", 444, 740, 88, 39, builder.flip, 15)
	button("dice", "⚄   随机", 538, 740, 90, 39, false, 15)
	label("景深", 639, 739, 50, 40, 15, MUTED)
	for i in 7:
		var r = Rect2(698 + i * 28, 741, 24, 37)
		zones.append([r, "layer" + str(i)])
		var on = i == builder.layer
		card(r, MINT if on else (Color("ffffff44") if r.has_point(pointer) else CHIP), 5)
		label(str(i + 1), r.position.x, 741, 24, 37, 14, DARK if on else MUTED, on)
	label(book.DEPTHS[builder.layer], 901, 739, 87, 40, 16, MINT, true)
	panel(1194, 744, 224, 44, 12)
	label("A / D    漫游       Tab    纯享", 1195, 744, 222, 44, 14, MUTED)


func palette():
	var ids = book.available(category)
	var pages = ceili(ids.size() / 8.)
	page = clampi(page, 0, pages - 1)
	var y = 175
	panel(22, y, 67, 450)
	panel(97, y, 186, 450)
	for i in 6:
		var top = y + 8 + i * 72
		var r = Rect2(29, top, 53, 68)
		var on = category == i
		if on or r.has_point(pointer):
			card(r, MINT if on else CHIP, 10)
		zones.append([r, "group" + str(i)])
		var icon_id = ["wood", "gable", "window", "vend", "sakura", "swing"][i]
		thumbnail(icon_id, 55, top + 22, 34, 29)
		label(book.CATEGORIES[i], 29, top + 39, 53, 22, 14, DARK if on else LIGHT, on)
	label(
		book.CATEGORIES[category] + "  /  " + str(ids.size()),
		112,
		y + 6,
		90,
		33,
		15,
		MINT,
		true,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	if pages > 1:
		button("prev", "‹", 211, y + 8, 27, 28)
		button("next", "›", 243, y + 8, 27, 28)
	else:
		label("零 件", 210, y + 6, 57, 33, 13, MUTED)
	for j in range(page * 8, min(ids.size(), page * 8 + 8)):
		var id = ids[j]
		var x = 106 + (j % 2) * 86
		var top = y + 44 + floori((j % 8) / 2.) * 94
		var r = Rect2(x, top, 81, 88)
		var active = builder.selection == id
		card(
			r,
			Color("407268") if active else (Color("ffffff2c") if r.has_point(pointer) else CHIP),
			10,
			MINT if active else Color.TRANSPARENT
		)
		zones.append([r, "item/" + id])
		thumbnail(id, x + 40, top + 32, 68, 51)
		label(book.items[id].title, x, top + 58, 81, 25, 13, MINT if active else LIGHT)
	label(
		"拖动连铺    ·    Shift 微调" if builder.selection in book.BRUSH else "R   随机    ·    Shift   微调",
		102,
		y + 415,
		176,
		26,
		12,
		MUTED
	)


func thumbnail(id, cx, cy, w, h):
	if not atlas.cache.has(id):
		return
	var tex = atlas.cache[id].albedo
	var m = minf(w / float(tex.get_width()), h / float(tex.get_height()))
	var extent = tex.get_size() * m
	draw_texture_rect(tex, Rect2(Vector2(cx, cy) - extent * .5, extent), false)


func viewfinder():
	var r = output.frame()
	var shade = Color("07162699")
	draw_rect(Rect2(0, 0, 1440, r.position.y), shade)
	draw_rect(Rect2(0, r.end.y, 1440, 810 - r.end.y), shade)
	draw_rect(Rect2(0, r.position.y, r.position.x, r.size.y), shade)
	draw_rect(Rect2(r.end.x, r.position.y, 1440 - r.end.x, r.size.y), shade)
	for i in [1, 2]:
		var x = r.position.x + r.size.x * i / 3.
		var y = r.position.y + r.size.y * i / 3.
		draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), Color("fffde682"), 1)
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), Color("fffde682"), 1)
	draw_rect(r, Color("fffbedc4"), false, 1.5)
	for x in [r.position.x, r.end.x]:
		for y in [r.position.y, r.end.y]:
			var point = Vector2(x, y)
			draw_line(point, point + Vector2(30 * sign(720 - x), 0), LIGHT, 4)
			draw_line(point, point + Vector2(0, 30 * sign(405 - y)), LIGHT, 4)
	panel(22, 22, 260, 56)
	button("back", "‹   返回建造", 30, 30, 114, 40)
	label("壁纸取景器", 149, 30, 123, 40, 18, MINT, true)
	panel(1117, 22, 301, 56)
	button("land", "16:9   桌面", 1125, 30, 141, 40, not output.portrait)
	button("portrait", "9:16   手机", 1270, 30, 140, 40, output.portrait)
	panel(228, 732, 984, 58)
	label("1080 × 1920" if output.portrait else "1920 × 1080", 241, 740, 134, 42, 17, LIGHT, true)
	label("拖动画面   ·   滚轮缩放", 378, 740, 187, 42, 15, MUTED)
	button("fps30", "30 fps", 578, 741, 80, 40, output.fps == 30, 15)
	button("fps60", "60 fps", 663, 741, 80, 40, output.fps == 60, 15)
	button("png", "导出静态 PNG", 761, 741, 152, 40)
	button("mp4", "导出动态壁纸    ·    12 s", 921, 741, 281, 40, true, 17)
	if not output.fallback.is_empty():
		panel(467, 638, 506, 56)
		label("已保留 PNG 序列和 merge.txt", 475, 646, 272, 40, 15)
		button("copy", "复制合并命令", 753, 646, 161, 40, true, 15)
		button("close_tip", "×", 923, 646, 42, 40)


func dialog():
	draw_rect(Rect2(0, 0, 1440, 810), Color("0b152670"))
	zones.clear()
	panel(462, 190, 516, 430, 20)
	button("dismiss", "×", 917, 211, 40, 35, false, 22)
	if slots:
		label("我的街景   /   本机存档", 489, 207, 301, 40, 21, MINT, true, HORIZONTAL_ALIGNMENT_LEFT)
		for i in range(1, 6):
			var y = 205 + i * 54
			var exists = FileAccess.file_exists("user://saves/street_%d.json" % i)
			label("作品  %02d" % i, 489, y, 115, 41, 17, LIGHT, true, HORIZONTAL_ALIGNMENT_LEFT)
			label("已保存" if exists else "空白", 594, y, 84, 41, 14, MUTED)
			button("save" + str(i), "覆盖保存" if exists else "保存", 711, y, 113, 41, true)
			button("load" + str(i), "读取", 835, y, 113, 41)
		button("clear", "新建空白街景", 488, 546, 460, 48, false, 16)
	else:
		label("造景手册", 490, 211, 230, 35, 22, MINT, true, HORIZONTAL_ALIGNMENT_LEFT)
		var lines = [
			"左键盖章，右键点按删除，拖动右键或中键平移。",
			"滚轮或 W / S 调整景深，按住 Shift 关闭吸附。",
			"F 镜像，R 随机，Ctrl + Z / Y 撤销与重做。",
			"A / D 或方向键漫游，Tab 隐藏工具，Esc 返回。",
			"M 移动已放模型，C 换色，中键或 Alt + 左键吸取。",
			"护栏等可拖动连铺。搭配相邻零件可发现新居民。",
			"进入取景器，拖动街景并滚动缩放，选好天气。",
			"导出位置   user://wallpapers/   ·   12 秒循环"
		]
		for i in lines.size():
			label(
				lines[i],
				490,
				258 + i * 39,
				464,
				37,
				16,
				LIGHT if i < 4 else MUTED,
				false,
				HORIZONTAL_ALIGNMENT_LEFT
			)


func _draw():
	zones.clear()
	if clean:
		return
	if photo:
		viewfinder()
	else:
		if guide and builder.ghost.visible:
			var a = builder.guide_start
			var b = builder.guide_end
			if a.distance_to(b) > 1:
				draw_dashed_line(a, b, LIGHT, 1.75, 5)
			draw_line(b - Vector2(24, 0), b + Vector2(24, 0), MINT, 3)
			draw_circle(b, 4, LIGHT)
		tools()
	weather_tabs()
	if slots or help:
		dialog()
	if toast_time > 0:
		panel(466, 99, 508, 46, 23)
		label(toast, 466, 99, 508, 46, 16, MINT, true)
	if output.busy:
		draw_rect(Rect2(0, 0, 1440, 810), Color("0a122270"))
		zones.clear()
		panel(476, 321, 488, 168)
		label(output.note, 490, 337, 460, 40, 19, LIGHT, true)
		card(Rect2(514, 391, 412, 6), CHIP, 3)
		card(Rect2(514, 391, maxf(1., 412 * output.progress), 6), MINT, 3)
		if not output.encoding:
			button("cancel", "取消导出", 644, 418, 152, 43)
