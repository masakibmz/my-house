extends Node3D

signal message(note)
signal changed
const Feedback = preload("res://scripts/systems/feedback.gd")
const Demo = preload("res://scripts/data/demo.gd")
const UNIT = .04
var catalog
var stage
var cam: Camera3D
var fx = Feedback.new()
var pieces = []
var past = []
var future = []
var serial = 0
var selection = "sakura"
var layer = 5
var flip = false
var swatch = 0
var moving = false
var held = {}
var focused = -1
var offset = Vector3.ZERO
var grab_point = Vector2.ZERO
var grab_camera_x = 0.
var brush = {}
var ghost
var guide_start = Vector2.ZERO
var guide_end = Vector2.ZERO
var target = {}
var replaying = false
var elapsed = 0.
var count = 0


func setup(c, s, camera):
	catalog = c
	stage = s
	cam = camera
	add_child(fx)
	fx.setup(stage)
	select(selection)
	load_residents()


func refresh_model():
	if is_instance_valid(ghost):
		ghost.hide()
		ghost.queue_free()
	ghost = stage.preview(selection, swatch)
	add_child(ghost)
	ghost.hide()
	changed.emit()


func select(id, reset_layer = true):
	cancel_drag()
	moving = false
	focused = -1
	selection = id
	swatch = 0
	if reset_layer:
		layer = catalog.items[id].layer
	refresh_model()


func toggle_move():
	cancel_drag()
	focused = -1
	moving = not moving
	ghost.hide()
	changed.emit()


func adopt(piece):
	selection = piece.id
	flip = piece.flip
	swatch = piece.get("swatch", 0)
	layer = piece.layer
	refresh_model()


func eyedrop(mouse):
	cancel_drag()
	var piece = stage.pick(cam, mouse)
	if piece != null:
		moving = false
		focused = -1
		adopt(piece)
		message.emit(
			"已吸取   " + catalog.items[selection].title + "    ·    " + catalog.DEPTHS[layer]
		)
		return true
	return false


func grab(mouse):
	cancel_drag()
	stage.settle()
	var piece = stage.pick(cam, mouse)
	focused = -1
	if piece == null:
		changed.emit()
		return
	held = piece
	grab_point = mouse
	grab_camera_x = cam.position.x
	focused = piece.uid
	adopt(piece)
	offset = Vector3(piece.x, piece.y, stage.depth(layer)) - ray_at(mouse, stage.depth(layer))
	stage.nodes[focused].hide()
	target = piece.duplicate()
	preview(mouse, true)


func drop():
	if held.is_empty():
		return
	var previous = held
	held = {}
	ghost.hide()
	stage.nodes[previous.uid].show()
	if previous != target:
		modify(target)
		fx.tap(stage.location(target), catalog.items[target.id].sound)
	changed.emit()


func cancel_drag():
	brush.clear()
	if not held.is_empty():
		if stage.nodes.has(held.uid):
			stage.nodes[held.uid].show()
		held = {}
	if is_instance_valid(ghost):
		ghost.hide()


func modify(piece):
	if stage.nodes.has(piece.uid) and stage.nodes[piece.uid].get_meta("entry") == piece:
		return
	var next = pieces.duplicate()
	for i in next.size():
		if next[i].uid == piece.uid:
			next[i] = piece.duplicate()
			record(next)
			discover(piece)
			return


func edit_focused():
	if moving and held.is_empty() and stage.nodes.has(focused):
		var p = stage.nodes[focused].get_meta("entry").duplicate()
		p.layer = layer
		p.flip = flip
		p.swatch = swatch
		modify(p)
	changed.emit()


func mirror():
	flip = not flip
	edit_focused()


func color_next(index = -1):
	var colors = catalog.shades(selection)
	if colors.is_empty():
		return
	swatch = (swatch + 1) % colors.size() if index < 0 else clampi(index, 0, colors.size() - 1)
	refresh_model()
	edit_focused()


func random_piece():
	var choices = catalog.available(catalog.items[selection].group)
	choices.erase(selection)
	if not choices.is_empty():
		select(choices.pick_random(), false)


func move_layer(delta):
	layer = clampi(layer + delta, 0, 6)
	edit_focused()


func ray_at(mouse, z):
	var origin = cam.project_ray_origin(mouse)
	var ray = cam.project_ray_normal(mouse)
	return origin + ray * ((z - origin.z) / ray.z)


func preview(mouse, freehand):
	var hit = ray_at(mouse, stage.depth(layer))
	var stationary = false
	if not held.is_empty():
		# A click or a colour edit alone must never shift a precisely aligned piece.
		if mouse.distance_to(grab_point) < 3.0 and is_equal_approx(cam.position.x, grab_camera_x):
			stationary = true
			hit = Vector3(held.x, held.y, stage.depth(layer))
			freehand = true
		else:
			hit += offset
	var x = clampf(hit.x, -22.5, 22.5)
	var y = clampf(hit.y, 0., 6.5)
	var item = catalog.items[selection]
	if not freehand:
		x = snappedf(x, .08)
		y = snappedf(y, .08)
		if y < .19:
			y = 0.
		var best_x = .072
		var best_y = .1
		for p in pieces:
			if not held.is_empty() and p.uid == held.uid:
				continue
			if abs(p.x - x) > 4.5 or abs(p.layer - layer) > 2:
				continue
			var other = catalog.items[p.id]
			var w = (other.w + item.w) * UNIT * .5
			for pos in [p.x, p.x - w, p.x + w]:
				var gap = abs(pos - hit.x)
				if gap < best_x:
					x = pos
					best_x = gap
			if abs(x - p.x) <= w + .06 and y > 0.:
				for pos in [p.y, p.y + other.h * UNIT, p.y - item.h * UNIT]:
					var gap = abs(pos - hit.y)
					if pos >= 0. and gap < best_y:
						y = pos
						best_y = gap
	target = (
		held.duplicate()
		if not held.is_empty()
		else {"id": selection, "uid": serial + 1, "turn": 0., "stretch": 1.}
	)
	target.x = held.x if stationary else clampf(x, -22.5, 22.5)
	target.y = held.y if stationary else clampf(y, 0., 6.5)
	target.layer = layer
	target.flip = flip
	target.swatch = swatch
	ghost.show()
	stage.pose(ghost, target)
	guide_start = cam.unproject_position(ghost.position)
	guide_end = cam.unproject_position(Vector3(x, 0, ghost.position.z))


func stamp():
	if target.is_empty():
		return
	serial += 1
	var piece = target.duplicate()
	piece.uid = serial
	var previous = without_train() if piece.id == "rail" else pieces
	record(previous + [piece])
	fx.tap(stage.location(piece), catalog.items[piece.id].sound)
	discover(piece)


func start_stroke():
	brush.clear()
	stamp()
	if selection in catalog.BRUSH:
		brush = {
			"anchor": pieces.back(), "last": 0, "filled": {0: true}, "gap": catalog.BRUSH[selection]
		}


func extend_stroke(mouse):
	if brush.is_empty():
		return
	var anchor = brush.anchor
	var hit = ray_at(mouse, stage.depth(anchor.layer))
	var goal = int((clampf(hit.x, -22.5, 22.5) - anchor.x) / brush.gap)
	var direction = signi(goal - brush.last)
	if not direction:
		return
	var added = []
	for i in range(brush.last + direction, goal + direction, direction):
		if brush.filled.has(i):
			continue
		brush.filled[i] = true
		var p = anchor.duplicate()
		serial += 1
		p.uid = serial
		p.x = anchor.x + i * brush.gap
		var organic = p.id not in ["stone", "fence"]
		p.turn = randf_range(-.117, .117) if organic else randf_range(-.009, .009)
		p.stretch = randf_range(.91, 1.089) if organic else randf_range(.993, 1.007)
		added.append(p)
	brush.last = goal
	# The first stamp owns the only history entry of this stroke.
	if not added.is_empty():
		apply(pieces + added, true)
		for p in added:
			fx.tap(stage.location(p), catalog.items[p.id].sound)


func discover(piece):
	var found = catalog.discover(piece, pieces)
	if not found.is_empty():
		save_residents()
		var names = PackedStringArray()
		for id in found:
			names.append(catalog.items[id].title)
		message.emit("发现新居民！  " + " · ".join(names) + "   已加入动态栏")
		changed.emit()


func without_train():
	return pieces.filter(func(p): return p.id != "rail")


func toggle_train():
	var next = without_train()
	if next.size() == pieces.size():
		serial += 1
		next.append({"id": "rail", "x": 0., "y": 0., "layer": 0, "uid": serial, "flip": false})
	record(next)


func erase(mouse):
	var piece = stage.pick(cam, mouse)
	if piece == null:
		return
	var edited = pieces.duplicate()
	edited.erase(piece)
	if piece.uid == focused:
		focused = -1
	record(edited)


# Pieces are immutable. Shallow snapshots share data and preserve the draw order.
func record(next):
	past.append(pieces)
	if past.size() > 160:
		past.pop_front()
	future.clear()
	apply(next)


func apply(next, stroke = false):
	var wanted = {}
	for p in next:
		wanted[p.uid] = true
		serial = maxi(serial, int(p.uid))
	for uid in stage.nodes.keys():
		if not wanted.has(uid):
			stage.remove_piece(uid)
	for p in next:
		if stage.nodes.has(p.uid) and stage.nodes[p.uid].get_meta("entry") != p:
			stage.remove_piece(p.uid)
		if not stage.nodes.has(p.uid):
			stage.spawn(p, stroke or next.size() == pieces.size() + 1)
	pieces = next
	changed.emit()


func undo():
	cancel_drag()
	focused = -1
	if not past.is_empty():
		future.append(pieces)
		apply(past.pop_back())


func redo():
	cancel_drag()
	focused = -1
	if not future.is_empty():
		past.append(pieces)
		apply(future.pop_back())


func replace(data, history = true):
	cancel_drag()
	focused = -1
	var fresh = []
	for p in data:
		serial += 1
		fresh.append(
			{
				"id": p.id,
				"x": float(p.x),
				"y": float(p.y),
				"layer": int(p.layer),
				"flip": bool(p.flip),
				"swatch":
				clampi(int(p.get("swatch", 0)), 0, maxi(0, catalog.shades(p.id).size() - 1)),
				"stretch": clampf(float(p.get("stretch", 1.)), .75, 1.25),
				"turn": clampf(float(p.get("turn", 0.)), -.32, .32),
				"uid": serial
			}
		)
	if history:
		record(fresh)
	else:
		apply(fresh)


func demo(history = true):
	replace(Demo.new().make(), history)


func replay():
	if pieces.is_empty():
		return
	cancel_drag()
	focused = -1
	replaying = true
	ghost.hide()
	stage.clear_all()
	count = 0
	elapsed = 0.
	changed.emit()


func _process(delta):
	if not replaying:
		return
	elapsed += delta
	var n = mini(pieces.size(), ceili(pieces.size() * elapsed / 5.0))
	while count < n:
		stage.spawn(pieces[count], true)
		count += 1
	if elapsed >= 5.38:
		replaying = false
		changed.emit()


func load_residents():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://saves"))
	if FileAccess.file_exists("user://saves/residents.json"):
		var saved = JSON.parse_string(FileAccess.get_file_as_string("user://saves/residents.json"))
		if saved is Array:
			for rule in catalog.RULES:
				if rule[2] in saved:
					catalog.unlocked.append(rule[2])


func save_residents():
	var file = FileAccess.open("user://saves/residents.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(catalog.unlocked))
		file.close()


func save_slot(slot, mode, x):
	var path = "user://saves/street_%d.json" % slot
	var file = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if not file:
		message.emit("无法写入存档")
		return false
	file.store_string(JSON.stringify({"format": 2, "pieces": pieces, "mode": mode, "camera": x}))
	file.flush()
	var ok = file.get_error() == OK
	file.close()
	if ok:
		ok = (
			DirAccess.rename_absolute(
				ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path)
			)
			== OK
		)
	message.emit("已保存至作品 %02d" % slot if ok else "保存失败，请检查磁盘空间")
	return ok


func load_slot(slot):
	var path = "user://saves/street_%d.json" % slot
	if not FileAccess.file_exists(path):
		message.emit("作品 %02d 还是空的" % slot)
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary and data.get("pieces") is Array and data.has_all(["mode", "camera"]):
		for p in data.pieces:
			if (
				not p is Dictionary
				or not p.has_all(["id", "x", "y", "layer", "flip"])
				or not catalog.items.has(p.id)
			):
				message.emit("存档含有未知积木")
				return {}
			if (
				typeof(p.layer) not in [TYPE_INT, TYPE_FLOAT]
				or typeof(p.x) not in [TYPE_INT, TYPE_FLOAT]
				or typeof(p.y) not in [TYPE_INT, TYPE_FLOAT]
				or typeof(p.get("swatch", 0)) not in [TYPE_INT, TYPE_FLOAT]
				or typeof(p.get("stretch", 1.)) not in [TYPE_INT, TYPE_FLOAT]
				or typeof(p.get("turn", 0.)) not in [TYPE_INT, TYPE_FLOAT]
				or p.layer < 0
				or p.layer > 6
				or abs(p.x) > 23
				or abs(p.y) > 7
			):
				message.emit("存档坐标异常")
				return {}
		replace(data.pieces)
		message.emit("已打开作品 %02d" % slot)
		return data
	message.emit("存档格式异常")
	return {}
