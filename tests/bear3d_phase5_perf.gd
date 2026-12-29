extends SceneTree
## Real-time samples on the actual bridge. Do not pass --fixed-fps.
## Write a log after --. Drive once, then sample; never ride_step while _process also drives.
const Scene = preload("res://bear3d_phase5.tscn")
const Drive = preload("res://scripts/bear3d_lab/car_drive.gd")
var p
var output := ""
var lines: PackedStringArray = []

func _initialize() -> void:
	run.call_deferred()

func log_line(text: String) -> void:
	print(text)
	lines.append(text)

func pixels() -> Vector2i:
	var image := root.get_texture().get_image()
	return image.get_size() if image else root.size

func sample(tag: String, frames := 180, drive := false) -> void:
	var fps_min := 1000.0
	var fps_sum := 0.0
	var msec_max := 0.0
	var calls_max := 0
	var n := 0
	var moved := 0.0
	var origin: Vector3 = p.drive.center
	var mark := Time.get_ticks_usec()
	for i in 45:
		await process_frame
	for i in frames:
		var before: Vector3 = p.drive.center
		var now := Time.get_ticks_usec()
		var dt := clampf(float(now - mark) / 1000000.0, 0.008, 0.05)
		mark = now
		if drive:
			p.ride_step(1, 0, false, dt)
		await process_frame
		moved += before.distance_to(p.drive.center)
		var fps := float(Performance.get_monitor(Performance.TIME_FPS))
		var msec := float(Performance.get_monitor(Performance.TIME_PROCESS)) * 1000.0
		var calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		fps_min = minf(fps_min, fps)
		fps_sum += fps
		msec_max = maxf(msec_max, msec)
		calls_max = maxi(calls_max, calls)
		n += 1
	var avg := fps_sum / float(n)
	var note := "" if fps_min >= 30.0 else "  BELOW_30"
	var px := pixels()
	log_line("%s  px=%dx%d  avg=%.1f  min=%.1f  peak=%.2fms  draws=%d  moved=%.2f  from=%s  to=%s%s" % [
		tag, px.x, px.y, avg, fps_min, msec_max, calls_max, moved, origin, p.drive.center, note])

func look_bridge() -> void:
	p._set_view(2)
	p.camera.camera.make_current()

func go(stop: String) -> void:
	var dest: Vector3 = p.world.get_location(stop).position
	for i in 320:
		if p.drive.center.z - dest.z <= p.drive.speed * p.drive.speed / (2.0 * Drive.BRAKE):
			break
		p.ride_step(1, 0, false, 1.0 / 60.0)
		await process_frame
	for i in 90:
		p.ride_step(0, 0, true, 1.0 / 60.0)
		await process_frame
		if p.drive.speed == 0.0:
			break
	log_line("arrived %s at %s speed=%.3f" % [stop, p.drive.center, p.drive.speed])

func apply_size(size: Vector2i) -> void:
	root.size = size
	DisplayServer.window_set_size(size)
	for i in 8:
		await process_frame

func run() -> void:
	if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().is_empty():
		push_error("Run graphically with -- /absolute/log/path")
		quit(1)
		return
	output = OS.get_cmdline_user_args()[0]
	p = Scene.instantiate()
	root.add_child(p)
	await process_frame
	await process_frame
	p.set_process(false)
	p.city_time.automatic = false
	var vsync := DisplayServer.window_get_vsync_mode()
	log_line("Godot 4.8  renderer=Compatibility  vsync=%s  corrected-bridge-route" % vsync)
	log_line("adapter=%s" % RenderingServer.get_video_adapter_name())
	log_line("host process disabled so ride_step is the only vehicle driver")
	await go("cafe")
	await go("bridge")
	var bridge: Vector3 = p.world.get_location("bridge").position
	log_line("bridge marker %s  car %s  deck_error=%.3f" % [bridge, p.drive.center, p.drive.center.distance_to(bridge)])
	look_bridge()
	for size in [Vector2i(1280, 720), Vector2i(1120, 630)]:
		await apply_size(size)
		for detail in [true, false]:
			p.city_time.set_detail(detail)
			for period in [0, 1, 2]:
				p.city_time.set_phase(float(period))
				look_bridge()
				var px := pixels()
				var tag := "%dx%d %s %s" % [px.x, px.y, ["day", "dusk", "night"][period], "detailed" if detail else "light"]
				await sample(tag)
	await apply_size(Vector2i(1280, 720))
	p.city_time.set_detail(true)
	p.city_time.set_phase(2.0)
	look_bridge()
	var dress = p.get_node("Phase5Dressing")
	dress.weather_on = true
	await sample("%dx%d night detailed weather_on" % [pixels().x, pixels().y])
	dress.weather_on = false
	p.city_time.set_phase(0.0)
	p.city_time.set_detail(true)
	look_bridge()
	await sample("%dx%d day detailed driving" % [pixels().x, pixels().y], 180, true)
	var body := "\n".join(lines) + "\n"
	var f := FileAccess.open(output, FileAccess.WRITE)
	if f:
		f.store_string(body)
		f.close()
		print("WROTE ", output)
	quit(0)
