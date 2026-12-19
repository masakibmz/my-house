extends RefCounted
# One isolated contact sheet. No auxiliary cameras remain while building.
const CELL = 160
const SIDE = 8
var cache = {}


func generate(scene, k, hud):
	if DisplayServer.get_name() == "headless":
		return
	var viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.size = Vector2i(CELL * SIDE, CELL * SIDE)
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	scene.add_child(viewport)
	var camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = SIDE
	camera.position = Vector3(4, -4, 7)
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("fff4e9")
	camera.environment.ambient_light_energy = .74
	viewport.add_child(camera)
	camera.current = true
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-39, 32, 0)
	sun.light_energy = 1.67
	viewport.add_child(sun)
	var ids = k.catalog.items.keys()
	for i in ids.size():
		var id = "train" if ids[i] == "rail" else ids[i]
		var m = k.make(id, 0, false, false)
		var box = m.get_meta("recipe").bounds
		var basis = Basis.from_euler(Vector3(.239, -.291, 0))
		var region = Transform3D(basis, Vector3.ZERO) * box
		var scale3 = .90 / maxf(region.size.x, region.size.y)
		m.basis = basis.scaled(Vector3.ONE * scale3)
		m.position = (
			Vector3(i % SIDE + .5, -floori(float(i) / SIDE) - .5, 0) - m.basis * box.get_center()
		)
		viewport.add_child(m)
		# Allow the HUD to draw from the live contact sheet during the first frame.
		var cell = AtlasTexture.new()
		cell.atlas = viewport.get_texture()
		cell.region = Rect2(i % SIDE * CELL, int(i / SIDE) * CELL, CELL, CELL)
		cache[ids[i]] = {"albedo": cell}
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var sheet = viewport.get_texture().get_image()
		for i in ids.size():
			var icon = sheet.get_region(Rect2i(i % SIDE * CELL, int(i / SIDE) * CELL, CELL, CELL))
			if not icon.get_used_rect().has_area():
				push_warning("Empty 3D icon: " + ids[i])
			icon.generate_mipmaps()
			cache[ids[i]] = {"albedo": ImageTexture.create_from_image(icon)}
		hud.queue_redraw()
	viewport.queue_free()
