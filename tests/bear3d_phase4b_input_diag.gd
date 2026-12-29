extends SceneTree
## Original 04.b keyboard trip with focus, key, speed and position logs.
## Assertions match tests/bear3d_phase4b_input.gd. Do not teleport.
const Drive = preload("res://scripts/bear3d_lab/car_drive.gd")
var p
var failures := 0
var output := ""
var log_path := ""
var lines: PackedStringArray = []

func _initialize() -> void:
	run.call_deferred()

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	key(code, true)
	key(code, false)

func note(msg: String) -> void:
	var row := "t=%.3f focus=%s W=%s space=%s speed=%.3f pos=%s  %s" % [
		Time.get_ticks_msec() * 0.001,
		DisplayServer.window_is_focused(),
		Input.is_key_pressed(KEY_W),
		Input.is_key_pressed(KEY_SPACE),
		p.drive.speed if p.drive else 0.0,
		str(p.drive.center) if p.drive else "n/a",
		msg]
	print(row)
	lines.append(row)

func verify(ok: bool, msg: String) -> void:
	print("INPUT ", "PASS " if ok else "FAIL ", msg)
	lines.append("ASSERT %s %s" % ["PASS" if ok else "FAIL", msg])
	if not ok:
		failures += 1

func frames(count: int) -> void:
	for i in count:
		await process_frame

func snap(file: String) -> void:
	if not output.is_empty():
		await RenderingServer.frame_post_draw
		verify(not p.screenshot(output.path_join(file + ".png")).is_empty(), "capture " + file)

func trip(stop: String) -> void:
	var dest: Vector3 = p.world.get_location(stop).position
	note("trip start " + stop + " dest " + str(dest))
	key(KEY_W, true)
	for i in 248:
		await process_frame
		if i % 30 == 0:
			note("hold W i=%d" % i)
		if p.drive.center.z - dest.z <= p.drive.speed * p.drive.speed / (2.0 * Drive.BRAKE):
			note("brake trigger i=%d" % i)
			break
	key(KEY_W, false)
	key(KEY_SPACE, true)
	for i in 90:
		await process_frame
		if p.drive.speed == 0:
			note("stopped i=%d" % i)
			break
	key(KEY_SPACE, false)
	tap(KEY_E)
	await frames(2)
	note("arrived candidate " + stop)
	var reached: bool = p.route_index == p.world.route_order.find(stop) + 1
	verify(reached and p.drive.center.distance_to(dest) < 0.2 and p.drive.speed == 0, "arrived " + stop + " at " + str(p.drive.center))

func flush_log() -> void:
	if log_path.is_empty():
		return
	var f := FileAccess.open(log_path, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(lines) + "\n")
		f.close()

func run() -> void:
	if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().is_empty():
		push_error("Need a window and -- /absolute/dir")
		quit(1)
		return
	output = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	log_path = output.path_join("diag.log")
	p = preload("res://bear3d_phase4b.tscn").instantiate()
	root.add_child(p)
	await frames(8)
	note("boot vsync=%s focused=%s" % [DisplayServer.window_get_vsync_mode(), DisplayServer.window_is_focused()])
	key(KEY_W, true)
	await frames(32)
	tap(KEY_F)
	verify(p.riders != null and p.drive.speed > 0, "F denied while moving")
	tap(KEY_TAB)
	await frames(60)
	verify(p.drive.speed == 0 and p.riders.driver == p.bubu and p.controller.lead() == p.yier, "Tab to passenger brakes despite W")
	key(KEY_W, false)
	tap(KEY_R)
	await trip("cafe")
	tap(KEY_F)
	await frames(24)
	verify(not p.riders and p.bubu.slot_on("Pack"), "F off and wardrobe")
	tap(KEY_TAB)
	tap(KEY_F)
	await frames(3)
	verify(p.riders != null and p.riders.driver == p.yier and p.is_driver(), "Yier takes the wheel")
	await trip("bridge")
	tap(KEY_V)
	tap(KEY_V)
	tap(KEY_H)
	await frames(5)
	await snap("input_bridge")
	verify(p.view_index == 2 and not p.hud.root.visible, "V and H")
	tap(KEY_H)
	tap(KEY_V)
	await trip("office")
	tap(KEY_E)
	tap(KEY_F)
	await frames(10)
	await snap("input_office")
	verify(not p.riders and p.route_index == 4, "parked at office")
	var pos: Vector3 = p.controller.lead().position
	key(KEY_W, true)
	await frames(30)
	key(KEY_W, false)
	verify(pos.distance_to(p.controller.lead().position) > 0.3, "walking resumes")
	tap(KEY_R)
	key(KEY_W, true)
	key(KEY_A, true)
	await frames(28)
	verify(p.drive.center.x < 0 and p.drive.steer > 0, "keyboard steering")
	key(KEY_W, false)
	key(KEY_A, false)
	tap(KEY_R)
	verify(p.route_index == 1 and p.riders.driver == p.bubu and p.drive.speed == 0, "reset")
	print("INPUT4B_DIAG failures=", failures)
	flush_log()
	quit(failures)
