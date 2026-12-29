extends SceneTree
## Real window input for the house. Run at 1120x630, and once without --fixed-fps.
var c
var failures := 0
var count := 0

func _initialize() -> void:
	run.call_deferred()

func send(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.pressed = down
	e.keycode = k
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func tap(k: Key) -> void:
	send(k, true)
	send(k, false)

func frames(n: int) -> void:
	for i in n:
		await process_frame

func verify(ok: bool, title: String) -> void:
	count += 1
	print("INPUT9 ", "PASS " if ok else "FAIL ", title)
	if not ok:
		failures += 1

func action() -> void:
	tap(KEY_E)
	for i in 720:
		await process_frame
		if c.timer <= 0 and c.room_dest.x < 0:
			return

func run() -> void:
	c = preload("res://bear3d_phase9.tscn").instantiate()
	var scratch := OS.get_temp_dir().path_join("bear9-input-" + str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	c.checkpoint.directory = scratch
	root.add_child(c)
	await frames(4)
	verify(c.life.place == "bed" and not c.in_kitchen, "fresh slot")
	await action()
	await frames(24)
	verify(c.in_kitchen and c.kitchen != null, "wake into house")
	send(KEY_A, true)
	await frames(200)
	send(KEY_A, false)
	await frames(8)
	var k = c.kitchen
	verify(k != null and k.actors[k.lead].position.x < 16.5, "walked into living")
	tap(KEY_V)
	await frames(10)
	verify(k.view == 1, "follow view")
	tap(KEY_V)
	await frames(10)
	verify(k.cam.projection == Camera3D.PROJECTION_ORTHOGONAL, "overview")
	tap(KEY_V)
	await frames(6)
	tap(KEY_TAB)
	await frames(8)
	verify(k.lead == 1, "tab bubu")
	tap(KEY_TAB)
	await frames(6)
	verify(k.lead == 0, "tab yier")
	print("INPUT9 fps=", Engine.get_frames_per_second(), " view=", k.view, " zone=", k.area(k.actors[k.lead].position))
	tap(KEY_SPACE)
	await frames(6)
	var parked: Vector3 = k.actors[k.lead].position
	send(KEY_A, true)
	await frames(18)
	send(KEY_A, false)
	verify(k.actors[k.lead].position == parked, "space pauses")
	tap(KEY_SPACE)
	tap(KEY_P)
	await frames(12)
	tap(KEY_P)
	await frames(8)
	verify(c.in_kitchen and c.phone.page == "", "phone closes in house")
	tap(KEY_K)
	await frames(14)
	verify(not c.in_kitchen and c.life.place == "home", "K to original flat")
	tap(KEY_K)
	await frames(16)
	verify(c.in_kitchen, "K back to 3D")
	DirAccess.remove_absolute(c.save_path)
	DirAccess.remove_absolute(scratch)
	print("INPUT9 failures=", failures, " / ", count)
	quit(0 if failures == 0 else 1)
