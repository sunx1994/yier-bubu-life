extends SceneTree
## Real window input for the kitchen toys. Run at 1120x630 --fixed-fps 60.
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
	print("INPUT8 ", "PASS " if ok else "FAIL ", title)
	if not ok:
		failures += 1

func action() -> void:
	tap(KEY_E)
	for i in 720:
		await process_frame
		if c.timer <= 0 and c.room_dest.x < 0:
			return

func run() -> void:
	c = preload("res://bear3d_phase8.tscn").instantiate()
	var scratch := OS.get_temp_dir().path_join("bear8-input-" + str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	c.checkpoint.directory = scratch
	root.add_child(c)
	await frames(3)
	verify(c.life.place == "bed" and not c.in_kitchen, "fresh slot")
	await action()
	verify(c.life.place == "home", "wake")
	tap(KEY_K)
	await frames(20)
	verify(c.in_kitchen and c.kitchen != null, "enter kitchen")
	send(KEY_D, true)
	await frames(30)
	send(KEY_D, false)
	send(KEY_W, true)
	await frames(62)
	send(KEY_W, false)
	send(KEY_D, true)
	await frames(148)
	send(KEY_D, false)
	await frames(8)
	var extras = c.kitchen.interior.extras
	verify(extras.near_sink(c.kitchen.actors[c.kitchen.lead].position), "walked to sink")
	tap(KEY_R)
	await frames(24)
	verify(extras.tap_on, "faucet on")
	tap(KEY_R)
	await frames(18)
	verify(not extras.tap_on, "faucet off")
	send(KEY_D, true)
	await frames(28)
	send(KEY_D, false)
	await frames(6)
	tap(KEY_C)
	await frames(12)
	verify(extras.cup_held, "cup picked")
	tap(KEY_C)
	await frames(12)
	verify(not extras.cup_held, "cup placed")
	tap(KEY_V)
	await frames(8)
	verify(c.kitchen.view == 1, "follow view")
	print("INPUT8 fps=", Engine.get_frames_per_second(), " view=", c.kitchen.view)
	tap(KEY_SPACE)
	await frames(6)
	var parked: Vector3 = c.kitchen.actors[c.kitchen.lead].position
	send(KEY_A, true)
	await frames(18)
	send(KEY_A, false)
	verify(c.kitchen.actors[c.kitchen.lead].position == parked, "space pauses")
	tap(KEY_SPACE)
	tap(KEY_P)
	await frames(10)
	tap(KEY_P)
	await frames(8)
	verify(c.in_kitchen and c.phone.page == "", "phone closes in kitchen")
	tap(KEY_K)
	await frames(12)
	verify(not c.in_kitchen and c.life.place == "home", "back to living room")
	DirAccess.remove_absolute(c.save_path)
	DirAccess.remove_absolute(scratch)
	print("INPUT8 failures=", failures, " / ", count)
	quit(0 if failures == 0 else 1)
