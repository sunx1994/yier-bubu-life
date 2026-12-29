extends SceneTree
## Real window input for the office. Run at 1120x630, and once without --fixed-fps.
const OFFICE = preload("res://bear3d_phase10.tscn")
var c
var k
var failures := 0
var count := 0

func _initialize() -> void:
	run.call_deferred()

func send(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.pressed = down
	e.keycode = code
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = code
	c._input(e)

func frames(n: int) -> void:
	for i in n:
		await process_frame

func verify(ok: bool, title: String) -> void:
	count += 1
	print("INPUT10 ", "PASS " if ok else "FAIL ", title)
	if not ok:
		failures += 1

func walk(code: Key, meters: float) -> void:
	send(code, true)
	for i in roundi(meters / 2.9 * 60):
		c._process(1.0 / 60)
	send(code, false)
	c._process(0.05)

func reset_cam() -> void:
	if not k:
		return
	k.yaw = 0
	k.pitch = 0.52
	k.zoom = 1.0
	k.view = 0

func x(goal: float) -> void:
	reset_cam()
	for i in 8:
		if not k:
			return
		var delta: float = goal - k.actors[k.lead].position.x
		if absf(delta) < 0.32:
			return
		walk(KEY_D if delta > 0 else KEY_A, minf(absf(delta), 3.4))

func z(goal: float) -> void:
	reset_cam()
	for i in 8:
		if not k:
			return
		var delta: float = goal - k.actors[k.lead].position.z
		if absf(delta) < 0.32:
			return
		walk(KEY_S if delta > 0 else KEY_W, minf(absf(delta), 3.4))

func settle() -> void:
	for i in 450:
		if c.timer <= 0 and c.room_dest.x < 0:
			return
		c._process(0.08)

func run() -> void:
	c = OFFICE.instantiate()
	var scratch := OS.get_temp_dir().path_join("bear10-input-" + str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	c.checkpoint.directory = scratch
	root.add_child(c)
	c.set_process(false)
	await frames(4)
	verify(c.life.place == "bed" and not c.in_kitchen, "fresh slot")
	tap(KEY_E)
	settle()
	c._process(0.4)
	k = c.kitchen
	verify(c.in_kitchen and k != null, "wake into house")
	if not k:
		print("INPUT10 failures=", failures, " / ", count)
		quit(1)
		return
	x(17.58)
	z(1.04)
	x(7.75)
	z(8.55)
	x(0.33)
	z(7.1)
	tap(KEY_E)
	settle()
	verify(c.life.flags.has("wash"), "wash")
	z(8.55)
	x(7.75)
	z(0)
	x(9.25)
	z(-2.42)
	verify(k != null and k.nearest() == "out", "reach out")
	tap(KEY_P)
	tap(KEY_3)
	tap(KEY_2)
	tap(KEY_3)
	tap(KEY_P)
	tap(KEY_E)
	settle()
	verify(c.outdoors and c.life.place == "street", "leave")
	tap(KEY_1)
	for i in 150:
		c._process(0.1)
	tap(KEY_E)
	verify(c.life.place == "lobby", "lobby")
	tap(KEY_E)
	settle()
	c._process(0.5)
	var r = c.office
	verify(r != null and c.life.place == "office" and r.visible, "lift to office")
	if r:
		tap(KEY_V)
		c._process(0.12)
		verify(r.overview, "office overview")
		tap(KEY_V)
		c._process(0.12)
		verify(not r.overview, "office follow")
		var yaw0: float = r.yaw
		var down := InputEventMouseButton.new()
		down.button_index = MOUSE_BUTTON_RIGHT
		down.pressed = true
		c._input(down)
		var motion := InputEventMouseMotion.new()
		motion.relative = Vector2(90, 12)
		c._input(motion)
		down.pressed = false
		c._input(down)
		verify(not is_equal_approx(r.yaw, yaw0), "orbit")
		var point := Vector2(7.625, 4.75)
		var tap_mouse := InputEventMouseButton.new()
		tap_mouse.button_index = MOUSE_BUTTON_LEFT
		tap_mouse.position = r.cam.unproject_position(r.Floor.world(point))
		tap_mouse.pressed = true
		c._input(tap_mouse)
		settle()
		verify(c.room_pos.distance_to(point) < 0.25, "click floor after orbit")
		var start: Vector2 = c.room_pos
		tap(KEY_K)
		verify(not r.visible, "K to 2D office")
		tap(KEY_K)
		verify(r.visible and c.room_pos == start, "K back to 3D")
		tap(KEY_C)
		verify(c.life.panel == "roster", "roster")
		tap(KEY_ESCAPE)
		verify(c.life.panel == "", "close roster")
		tap(KEY_ESCAPE)
		verify(c.paused, "escape pauses")
		tap(KEY_ESCAPE)
		verify(not c.paused, "resume")
		tap(KEY_P)
		c._process(0.1)
		verify(c.phone.page != "", "phone")
		tap(KEY_P)
		c._process(0.1)
		verify(c.phone.page == "", "phone closes")
		tap(KEY_TAB)
		verify(c.outdoors and r != null and not r.visible, "Tab remote")
		tap(KEY_TAB)
		verify(r.cam.current, "Tab back")
		c.set_process(true)
		await frames(90)
		print("INPUT10 fps=", Engine.get_frames_per_second(), " place=", c.life.place, " overview=", r.overview)
		c.set_process(false)
	DirAccess.remove_absolute(c.save_path)
	DirAccess.remove_absolute(scratch)
	print("INPUT10 failures=", failures, " / ", count)
	quit(0 if failures == 0 else 1)
