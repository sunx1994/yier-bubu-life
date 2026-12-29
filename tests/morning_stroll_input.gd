extends "res://tests/morning_ride_drive.gd"
## Real-time keyboard and render test, isolated after-work fixture, no video I/O.
func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(2)
		return
	var c = trial()
	c.life.place = "street"
	c.life.position = Vector2(Life.OFFICE,334)
	c.shift.active = true
	c.breakfast.accompanied = true
	c.life.minutes = 1050
	c.life.work = 3
	c.life.flags = {"paid":100,"off":true}
	c.shift.meet = "met"
	c.sync_camera()
	c.testing = false
	c.life.muted = true
	c.set_process(true)
	print("FIXTURE after-work walk ",root.size)
	await create_timer(.8).timeout
	for n in 2:
		tap_key(KEY_H)
		if not await measure("load "+str(n+1),func():return c.stage and c.curtain<=0.,16000): break
		tap_key(KEY_H)
		if not await measure("take hands",func():return c.stroll.reach>=1.): break
		if n==0:
			press(KEY_W,true)
			press(KEY_D,true)
			var ok:bool = await measure("W+D",func():return c.stroll.z>=20.,8500)
			press(KEY_D,false)
			if ok: await measure("hand walk",func():return c.stroll.z>=29.,12000)
			press(KEY_W,false)
			check(c.stroll.lane>.45 and c.stage.duet.palm_span<.135,"turned without losing contact")
			tap_key(KEY_H)
			await measure("release",func():return c.stroll.reach==0.)
			press(KEY_S,true)
			await measure("walk back",func():return c.stroll.z<26.)
			press(KEY_S,false)
		tap_key(KEY_K)
		await measure("2D street",func():return not c.stage and c.curtain<=0.)
		check(c.shift.meet=="met" and c.life.place=="street","safe street")
	c.free()
	print("STROLL INPUT ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
