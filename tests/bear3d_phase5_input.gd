extends SceneTree
## Graphical smoke test. Use --fixed-fps 60 and pass the album after --.
var p
var failed := 0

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

func frames(n: int) -> void:
	for i in n:
		await process_frame

func expect(ok: bool, label: String) -> void:
	print("INPUT5 ", "PASS " if ok else "FAIL ", label)
	if not ok:
		failed += 1

func snapshot() -> Array:
	return [p.city_time.phase, p.drive.center, p.drive.speed, p.camera.camera.global_transform,
		p.route_index, p.controller.lead_id]

func run() -> void:
	if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().is_empty():
		push_error("Run with a graphical display and -- /absolute/album/path")
		quit(1)
		return
	p = preload("res://bear3d_phase5.tscn").instantiate()
	root.add_child(p)
	p.album = OS.get_cmdline_user_args()[0]
	await frames(10)
	expect(p.city_time.phase > 0, "preview clock running")
	tap(KEY_T)
	await frames(3)
	expect(p.city_time.period() == 1 and not p.city_time.automatic, "T dusk")
	tap(KEY_T)
	tap(KEY_Q)
	await frames(3)
	expect(p.city_time.period() == 2 and not p.city_time.detailed, "T night Q light")
	tap(KEY_Y)
	key(KEY_W, true)
	await frames(32)
	var before := snapshot()
	tap(KEY_P)
	await frames(5)
	for code in [KEY_TAB, KEY_F, KEY_R, KEY_V, KEY_E]:
		tap(code)
	await frames(7)
	expect(p.photographing and p.photo.shot == 1 and p.drive.speed > 0, "P in motion and V framing")
	tap(KEY_F8)
	await frames(8)
	var first: String = p.last_photo
	expect(not first.is_empty() and FileAccess.file_exists(first), "F8 shutter")
	key(KEY_W, false)
	tap(KEY_ESCAPE)
	expect(before == snapshot() and not p.photographing and p.camera.camera.current, "Esc restores exact simulation and camera")
	key(KEY_SPACE, true)
	await frames(35)
	key(KEY_SPACE, false)
	tap(KEY_F)
	await frames(5)
	expect(p.riders == null and p.drive.speed == 0, "brake and exit")
	tap(KEY_H)
	tap(KEY_P)
	await frames(2)
	tap(KEY_SPACE)
	await frames(8)
	tap(KEY_P)
	expect(not p.photographing and not p.hud.root.visible and p.ui_hidden, "restore hidden HUD")
	expect(first != p.last_photo and FileAccess.file_exists(p.last_photo), "Space shutter on foot")
	print("INPUT5 failures=",failed)
	quit(failed)
