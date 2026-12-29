extends "res://tests/morning_ride.gd"
## Separate normal-speed keyboard check. No screenshots, fixed FPS or movie writer.
## Both starts are fixtures on the original 2D pavement. Time rendered frames only.
func press(code:Key, down:bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = down
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func tap_key(code:Key) -> void:
	press(code,true)
	press(code,false)

func measure(label:String, done:Callable, timeout_ms:=9000) -> bool:
	var started := Time.get_ticks_usec()
	var prev := started
	var times := []
	while not done.call() and prev-started<timeout_ms*1000:
		await RenderingServer.frame_post_draw
		var t := Time.get_ticks_usec()
		times.append((t-prev)*.001)
		prev = t
	times.sort()
	if times.size()>0:
		print(label," frames=",times.size()," ms=",roundi((prev-started)*.001),
			" fps=",snappedf(times.size()*1e6/(prev-started),.1),
			" p95_ms=",snappedf(times[floori(.95*times.size())],.1)," peak_ms=",snappedf(times.back(),.1))
	check(done.call(),label)
	return done.call()

func manual(home:bool) -> void:
	var c = trial()
	c.life.place = "street"
	c.life.position = Vector2(c.Life.OFFICE if home else c.Life.HOME,334)
	c.shift.active = true
	c.breakfast.accompanied = true
	c.life.minutes = 1050 if home else 490
	if home:
		c.life.work = 3
		c.life.flags = {"paid":100,"off":true}
		c.shift.meet = "met"
	c.sync_camera()
	c.testing = false
	c.life.muted = true
	c.set_process(true)
	print("FIXTURE home=",home," window=",root.size)
	await create_timer(.8).timeout
	tap_key(KEY_R)
	if not await measure("2D to ready",func():return c.stage and c.curtain<=0.): return
	tap_key(KEY_E)
	if not await measure("board",func():return c.ride.mounted and c.curtain<=0.): return
	press(KEY_W,true)
	await process_frame
	print("W down ",Input.is_key_pressed(KEY_W)," focused ",root.has_focus())
	var rolling:bool = await measure("manual W",func():return c.ride.remaining()<2.65,24000)
	press(KEY_W,false)
	press(KEY_SPACE,true)
	await measure("brake",func():return c.ride.drive.speed==0.)
	press(KEY_SPACE,false)
	if not rolling:
		print("stopped at ",c.ride.drive.center," focused ",root.has_focus())
		c.free()
		return
	check(c.ride.ready_to_park() and not c.ride.guided,"manual stop in bay")
	print("manual at ",c.ride.drive.center," min=",c.life.minutes," balance=",c.life.coins)
	tap_key(KEY_E)
	if not await measure("park",func():return c.ride.parked and c.curtain<=0.): return
	tap_key(KEY_E)
	await measure("to original 2D",func():return c.ride==null and c.curtain<=0.)
	check(c.life.place==("night" if home else "lobby"),"original destination")
	c.free()
	await process_frame

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(2)
		return
	await manual(false)
	if not failures: await manual(true)
	print("RIDE DRIVE ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
