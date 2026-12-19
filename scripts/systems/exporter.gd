extends Node

signal status(note)
signal refresh
const ROOT = "user://wallpapers/"
const SIZE = Vector2i(1920, 1080)
const DURATION = 12
var capture: SubViewport
var lens: Camera3D
var camera: Camera3D
var clock
var portrait = false
var ratio = .775
var fps = 30
var busy = false
var progress = 0.
var note = ""
var cancel = false
var encoding = false
var fallback = ""
var encoder = ""
var job: Thread
var last_path = ""
var silent = false


func setup(cam, atmos):
	camera = cam
	clock = atmos
	capture = SubViewport.new()
	capture.msaa_3d = Viewport.MSAA_4X
	capture.render_target_update_mode = SubViewport.UPDATE_DISABLED
	capture.world_3d = get_viewport().find_world_3d()
	capture.size = SIZE
	add_child(capture)
	lens = Camera3D.new()
	capture.add_child(lens)
	lens.attributes = camera.attributes
	lens.current = true
	encoder = find_encoder()


func frame():
	var h = 810. * ratio
	var w = h * (9. / 16. if portrait else 16. / 9.)
	return Rect2((1440. - w) * .5, (810. - h) * .5, w, h)


func align():
	capture.size = Vector2i(SIZE.y, SIZE.x) if portrait else SIZE
	lens.global_transform = camera.global_transform
	lens.keep_aspect = Camera3D.KEEP_HEIGHT
	lens.fov = rad_to_deg(2. * atan(tan(deg_to_rad(camera.fov) * .5) * ratio))
	lens.near = camera.near
	lens.far = camera.far
	lens.cull_mask = camera.cull_mask


func find_encoder():
	var win = OS.get_name() == "Windows"
	var exe = "ffmpeg.exe" if win else "ffmpeg"
	var candidates = [OS.get_environment("FFMPEG"), OS.get_environment("FFMPEG_PATH")]
	for folder in OS.get_environment("PATH").split(";" if win else ":", false):
		candidates.append(folder.strip_edges().replace('"', "").path_join(exe))
	candidates.append_array(
		[
			ProjectSettings.globalize_path("res://.local/" + exe),
			OS.get_executable_path().get_base_dir().path_join(exe),
			"C:/ffmpeg/bin/ffmpeg.exe",
			"C:/Program Files/ffmpeg/bin/ffmpeg.exe",
			OS.get_environment("LOCALAPPDATA") + "/Microsoft/WinGet/Links/ffmpeg.exe",
			"/opt/homebrew/bin/ffmpeg",
			"/usr/local/bin/ffmpeg",
			"/usr/bin/ffmpeg"
		]
	)
	for file in candidates:
		if not file.is_empty() and FileAccess.file_exists(file):
			return file
	return ""


func grab():
	capture.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	return capture.get_texture().get_image()


func export_wallpaper(video):
	if busy:
		return
	busy = true
	cancel = false
	progress = 0.
	fallback = ""
	note = "正在准备画面"
	var saved_time = clock.phase * DURATION
	clock.frozen = true
	clock.switch(clock.mode, true)
	align()
	refresh.emit()
	var folder = ProjectSettings.globalize_path(ROOT)
	var tag = (
		Time.get_datetime_string_from_system().replace(":", "-") + "_" + str(Time.get_ticks_msec())
	)
	var base = folder.path_join("Harukawa_" + tag)
	var frames = base + "_frames"
	var destination = frames if video else folder
	if DirAccess.make_dir_recursive_absolute(destination) != OK:
		finish(saved_time, "无法创建壁纸文件夹")
		return
	var total = DURATION * fps if video else 1
	for i in total:
		if cancel:
			clean(frames, i)
			finish(saved_time, "已取消导出")
			return
		if video:
			clock.seek(float(i) / fps)
		note = "绘制画面   %d / %d" % [i + 1, total]
		progress = float(i + 1) / total
		refresh.emit()
		var img = await grab()
		var file = frames.path_join("%05d.png" % i) if video else base + ".png"
		if not img or img.save_png(file) != OK:
			last_path = destination
			finish(saved_time, "无法写入 PNG，请检查磁盘空间")
			return
	if not video:
		last_path = base + ".png"
		finish(saved_time, "高清壁纸已保存", folder)
		return
	capture.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var args = PackedStringArray(
		[
			"-hide_banner",
			"-loglevel",
			"error",
			"-nostdin",
			"-framerate",
			str(fps),
			"-i",
			frames.path_join("%05d.png"),
			"-an",
			"-c:v",
			"libx264",
			"-preset",
			"fast",
			"-crf",
			"16",
			"-pix_fmt",
			"yuv420p",
			"-movflags",
			"+faststart",
			base + ".mp4"
		]
	)
	var code = -1
	if not encoder.is_empty():
		note = "正在合成 H.264 视频"
		encoding = true
		refresh.emit()
		job = Thread.new()
		if job.start(encode.bind(encoder, args)) == OK:
			while job.is_alive():
				await get_tree().process_frame
			code = job.wait_to_finish()
		encoding = false
	if code == 0 and FileAccess.file_exists(base + ".mp4"):
		last_path = base + ".mp4"
		clean(frames, total)
		finish(saved_time, "12 秒动态壁纸已保存", folder)
	else:
		last_path = frames
		fallback = (
			'ffmpeg -framerate %d -i "%s" -c:v libx264 -crf 16 -pix_fmt yuv420p "%s.mp4"'
			% [fps, frames.path_join("%05d.png"), base + "_merged"]
		)
		var text = FileAccess.open(frames.path_join("merge.txt"), FileAccess.WRITE)
		if text:
			text.store_line(fallback)
			text.close()
		finish(saved_time, "FFmpeg 不可用，已保留 PNG 序列与合并命令", frames)


func encode(binary, args):
	return OS.execute(binary, args, [], true, false)


func clean(dir, count):
	for i in count:
		DirAccess.remove_absolute(dir.path_join("%05d.png" % i))
	DirAccess.remove_absolute(dir)


func finish(before, result, open_path = ""):
	capture.render_target_update_mode = SubViewport.UPDATE_DISABLED
	clock.seek(before)
	clock.frozen = false
	busy = false
	refresh.emit()
	status.emit(result)
	if not silent and not open_path.is_empty():
		OS.shell_open(open_path)


func _exit_tree():
	if job and job.is_started():
		job.wait_to_finish()
