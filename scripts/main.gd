extends Node3D

const Catalog = preload("res://scripts/data/catalog.gd")
const Kit = preload("res://scripts/art/mesh_kit.gd")
const Thumbnails = preload("res://scripts/art/thumbnails.gd")
const Coast = preload("res://scripts/world/coast.gd")
const Pieces = preload("res://scripts/world/pieces.gd")
const Builder = preload("res://scripts/world/builder.gd")
const Atmosphere = preload("res://scripts/systems/atmosphere.gd")
const Exporter = preload("res://scripts/systems/exporter.gd")
const Hud = preload("res://scripts/ui/hud.gd")

var catalog = Catalog.new()
var kit = Kit.new()
var atlas = Thumbnails.new()
var coast = Coast.new()
var stage = Pieces.new()
var builder = Builder.new()
var clock = Atmosphere.new()
var output = Exporter.new()
var hud = Hud.new()
var cam = Camera3D.new()
var goal_x = 0.
var drag_key = 0
var drag_at = Vector2.ZERO
var origin_x = 0.
var dragged = false
var cursor = Vector2(-1, -1)
var loaded = false
var testing = false
var previous_window_mode = Window.MODE_WINDOWED


func _ready():
	testing = "--smoke" in OS.get_cmdline_user_args()
	kit.setup(catalog)
	get_viewport().msaa_3d = Viewport.MSAA_4X
	add_child(cam)
	cam.position = Vector3(0, 6.28, 21.3)
	cam.rotation_degrees.x = -12.
	cam.fov = 22.
	cam.far = 140.
	cam.current = true
	add_child(coast)
	coast.setup(kit)
	cam.attributes = coast.focus()
	add_child(stage)
	stage.setup(kit)
	add_child(builder)
	builder.setup(catalog, stage, cam)
	add_child(clock)
	clock.setup(coast, stage)
	add_child(output)
	output.setup(cam, clock)
	var canvas = CanvasLayer.new()
	add_child(canvas)
	canvas.add_child(hud)
	hud.setup(catalog, builder, clock, output, atlas)
	atlas.generate(self, kit, hud)
	builder.demo(false)
	clock.seek(5.45)
	loaded = true
	if not testing:
		cursor = get_viewport().get_mouse_position()
		hud.pointer = cursor


func _process(delta):
	if not loaded or testing or output.busy:
		return
	if not hud.help and not hud.slots:
		var move = (
			int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))
			- int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
		)
		goal_x = clampf(goal_x + move * delta * 5.8, -15., 15.)
	var old = cam.position.x
	cam.position.x = lerp(old, goal_x, 1. - exp(-delta * 13.))
	if abs(cam.position.x - goal_x) < .0003:
		cam.position.x = goal_x
	if (
		cam.position.x != old
		or Input.is_key_pressed(KEY_SHIFT)
		or (not builder.ghost.visible and not hud.photo)
	):
		update_ghost()


func update_ghost():
	var show_piece = (
		not testing
		and not hud.clean
		and not hud.photo
		and not builder.replaying
		and not hud.slots
		and not hud.help
		and not output.busy
		and drag_key == 0
		and (not builder.moving or not builder.held.is_empty())
		and Rect2(0, 0, 1440, 810).has_point(cursor)
		and hud.hit(cursor) == ""
	)
	var was = builder.ghost.visible
	hud.guide = show_piece
	if show_piece:
		builder.preview(cursor, Input.is_key_pressed(KEY_SHIFT))
	else:
		builder.ghost.hide()
	if was or show_piece:
		hud.queue_redraw()


func _input(event):
	if not loaded or testing:
		return
	if event is InputEventKey:
		if event.keycode == KEY_SHIFT:
			update_ghost()
		if not event.pressed or event.echo:
			return
		key(event)
	elif event is InputEventMouseMotion:
		cursor = event.position
		hud.pointer = cursor
		if drag_key:
			if cursor.distance_to(drag_at) > 5.:
				dragged = true
			if dragged:
				goal_x = clampf(origin_x - (cursor.x - drag_at.x) * .0109, -15., 15.)
		var id = hud.hit(cursor)
		if id == "" and not builder.brush.is_empty() and not output.busy:
			builder.extend_stroke(cursor)
		if id != hud.hover:
			hud.hover = id
			hud.queue_redraw()
			Input.set_default_cursor_shape(
				(
					Input.CURSOR_POINTING_HAND
					if not id in ["", "panel", "dismiss"]
					else Input.CURSOR_ARROW
				)
			)
		update_ghost()
	elif event is InputEventMouseButton:
		mouse(event)


func mouse(e):
	cursor = e.position
	var id = hud.hit(cursor)
	if not e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if not builder.held.is_empty():
				if id == "" and not hud.photo and not hud.clean:
					builder.drop()
				else:
					builder.cancel_drag()
			builder.brush.clear()
			update_ghost()
		if e.button_index == drag_key:
			if (
				drag_key == MOUSE_BUTTON_MIDDLE
				and not dragged
				and id == ""
				and not hud.photo
				and not hud.clean
				and not builder.replaying
			):
				sample_piece()
			if (
				drag_key == MOUSE_BUTTON_RIGHT
				and not dragged
				and id == ""
				and not hud.photo
				and not hud.clean
				and not builder.replaying
				and not output.busy
			):
				builder.erase(cursor)
			drag_key = 0
			update_ghost()
		return
	if output.busy:
		if id == "cancel" and not output.encoding:
			output.cancel = true
		return
	if id != "":
		if e.button_index == MOUSE_BUTTON_LEFT and not builder.replaying:
			action(id)
		return
	if (
		e.button_index == MOUSE_BUTTON_LEFT
		and e.alt_pressed
		and not hud.clean
		and not hud.photo
		and not builder.replaying
	):
		sample_piece()
		update_ghost()
		return
	if (
		e.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]
		or (hud.photo and e.button_index == MOUSE_BUTTON_LEFT)
	):
		drag_key = e.button_index
		drag_at = cursor
		origin_x = goal_x
		dragged = false
	elif e.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
		var step = 1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1
		if hud.photo:
			output.ratio = clampf(output.ratio - step * .035, .47, .79)
			hud.queue_redraw()
		elif not hud.clean:
			builder.move_layer(step)
	elif e.button_index == MOUSE_BUTTON_LEFT and not hud.clean and not builder.replaying:
		if builder.moving:
			builder.grab(cursor)
			sync_selection()
		else:
			builder.preview(cursor, e.shift_pressed)
			builder.start_stroke()
	update_ghost()


func sync_selection():
	hud.category = catalog.items[builder.selection].group
	hud.page = int(catalog.available(hud.category).find(builder.selection) / 8.)
	hud.queue_redraw()


func sample_piece():
	if builder.eyedrop(cursor):
		sync_selection()


func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and loaded:
		drag_key = 0
		builder.cancel_drag()


func key(e):
	if output.busy:
		if e.keycode == KEY_ESCAPE and not output.encoding:
			output.cancel = true
		return
	if hud.slots or hud.help:
		if e.keycode == KEY_ESCAPE:
			action("dismiss")
		return
	if e.keycode == KEY_TAB or (hud.clean and e.keycode == KEY_ESCAPE):
		builder.cancel_drag()
		hud.clean = not hud.clean
		if hud.clean:
			previous_window_mode = get_window().mode
			get_window().mode = Window.MODE_FULLSCREEN
		else:
			get_window().mode = previous_window_mode
		hud.queue_redraw()
		update_ghost()
		return
	if hud.clean or builder.replaying:
		return
	if hud.photo:
		if e.keycode == KEY_ESCAPE:
			action("back")
		return
	if e.ctrl_pressed or e.meta_pressed:
		match e.keycode:
			KEY_Z:
				action("redo" if e.shift_pressed else "undo")
			KEY_Y:
				action("redo")
			KEY_S:
				action("files")
		return
	match e.keycode:
		KEY_M:
			action("move")
		KEY_C:
			action("color")
		KEY_W:
			builder.move_layer(1)
		KEY_S:
			builder.move_layer(-1)
		KEY_R:
			action("dice")
		KEY_F:
			action("flip")
		KEY_ESCAPE:
			action("dismiss")
	update_ghost()


func action(id):
	match id:
		"undo":
			builder.undo()
		"redo":
			builder.redo()
		"flip":
			builder.mirror()
		"move":
			builder.toggle_move()
		"color":
			builder.color_next()
		"dice":
			builder.random_piece()
			hud.page = int(catalog.available(hud.category).find(builder.selection) / 8.)
		"files":
			builder.cancel_drag()
			hud.slots = true
		"help":
			hud.help = true
		"dismiss":
			if not hud.slots and not hud.help and builder.moving:
				builder.toggle_move()
			hud.slots = false
			hud.help = false
		"demo":
			builder.demo()
			goal_x = 0.
			hud.notify("已载入海风商店街    ·    可用 Ctrl + Z 撤销")
		"clear":
			builder.cancel_drag()
			builder.focused = -1
			builder.record([])
			hud.slots = false
		"replay":
			builder.replay()
		"train":
			builder.toggle_train()
		"photo", "back":
			builder.cancel_drag()
			hud.photo = id == "photo"
			cam.fov = 24. if hud.photo else 22.
			cam.rotation_degrees.x = -12.7 if hud.photo else -12.
			if hud.photo:
				stage.settle()
			builder.fx.visible = not hud.photo
			output.fallback = ""
		"land", "portrait":
			output.portrait = id == "portrait"
		"fps30", "fps60":
			output.fps = 30 if id == "fps30" else 60
		"png", "mp4":
			goal_x = cam.position.x
			builder.ghost.hide()
			output.export_wallpaper(id == "mp4")
		"copy":
			DisplayServer.clipboard_set(output.fallback)
			hud.notify("已复制合并命令")
		"close_tip":
			output.fallback = ""
		"prev":
			hud.page -= 1
		"next":
			hud.page += 1
		_:
			if id.begins_with("group"):
				hud.category = int(id.right(1))
				hud.page = 0
				builder.select(catalog.groups[hud.category][0])
			elif id.begins_with("item/"):
				builder.select(id.trim_prefix("item/"))
			elif id.begins_with("layer"):
				builder.move_layer(int(id.right(1)) - builder.layer)
			elif id.begins_with("swatch"):
				builder.color_next(int(id.right(1)))
			elif id.begins_with("sky"):
				clock.switch(int(id.right(1)))
			elif id.begins_with("save"):
				if builder.save_slot(int(id.right(1)), clock.mode, cam.position.x):
					hud.slots = false
			elif id.begins_with("load"):
				var data = builder.load_slot(int(id.right(1)))
				if not data.is_empty():
					clock.switch(clampi(int(data.mode), 0, 3))
					goal_x = clampf(float(data.camera), -15., 15.)
					hud.slots = false
	hud.queue_redraw()
	update_ghost()
