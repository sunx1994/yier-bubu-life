extends SceneTree
## Input dispatch across the real window. Run with --fixed-fps 60.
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
	send(k,true)
	send(k,false)

func frames(n: int) -> void:
	for i in n: await process_frame

func verify(ok: bool, title: String) -> void:
	count += 1
	print("INPUT7 ", "PASS " if ok else "FAIL ",title)
	if not ok: failures += 1

func action() -> void:
	tap(KEY_E)
	for i in 720:
		await process_frame
		if c.timer <= 0 and c.room_dest.x < 0: return

func run() -> void:
	c = preload("res://bear3d_phase7.tscn").instantiate()
	var scratch := OS.get_temp_dir().path_join("bear7-input-"+str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	c.checkpoint.directory = scratch
	root.add_child(c)
	await frames(3)
	verify(c.life.place=="bed" and not c.outdoors,"fresh slot")
	await action()
	await action()
	verify(c.life.place=="home" and c.life.flags.has("wash"),"E wake and wash")
	tap(KEY_P)
	tap(KEY_3)
	tap(KEY_2)
	tap(KEY_3)
	tap(KEY_P)
	verify(c.district.life.bubu.order_id=="pine_01" and c.district.day_state.meet_at==21000,"phone dispatch")
	await action()
	verify(c.outdoors and c.life.place=="street","door")
	var ticks: int = c.district.life.ticks
	await frames(60)
	print("CLOCK7 elapsed ticks=",c.district.life.ticks-ticks," remainder=",c.district._remainder," auto=",c.district.is_processing())
	verify(c.district.life.ticks-ticks==40,"one clock at 60 Hz")
	var start: Vector3 = c.district.life.yier.pos
	tap(KEY_M)
	send(KEY_W,true)
	tap(KEY_TAB)
	tap(KEY_F)
	await frames(12)
	tap(KEY_P)
	await frames(12)
	verify(c.phone.page=="" and c.district.life.yier.pos==start and c.district.life.lead_id=="yier","no key bleed on map close")
	send(KEY_W,false)
	await frames(2)
	send(KEY_W,true)
	await frames(23)
	send(KEY_W,false)
	verify(c.district.life.yier.pos.z < start.z-0.35,"manual movement")
	tap(KEY_1)
	await frames(60)
	tap(KEY_F2)
	var foot: Vector3 = c.district.life.yier.pos
	tap(KEY_TAB)
	await frames(14)
	tap(KEY_F3)
	verify(c.district.life.yier.pos==foot and c.district.life.lead_id=="yier","F2/F3 without phase 06 input")
	for i in 850:
		if c.district.life.at_place(c.district.life.yier,"office"): break
		await process_frame
	tap(KEY_E)
	verify(c.life.place=="lobby" and c.timer==0 and not c.outdoors,"one E enters lobby only")
	await action()
	verify(c.life.place=="office" and c.life.work==0,"lift")
	tap(KEY_TAB)
	await frames(12)
	verify(c.outdoors and not c.district.yier.visible,"room actor not duplicated")
	tap(KEY_TAB)
	verify(c.life.place=="office" and not c.outdoors,"back to office")
	DirAccess.remove_absolute(c.checkpoint.path())
	DirAccess.remove_absolute(scratch)
	c.queue_free()
	await frames(3)
	print("INPUT7 failures=",failures," / ",count)
	quit(0 if failures==0 else 1)
