extends "res://tests/morning_stroll.gd"
## Stage E wrap checks. Isolated slot and album only. FIXTURE marks prepared street data.
## Headless by default. With a window, pass -- OUTPUT [timing] for stills or samples.

var folder := ""
var album := ""
var graphical := false

func enter(c) -> void:
	c.album = album
	c.request("walk_start")
	tick(c, 61)

func shot(c, label: String) -> void:
	if folder == "" or not graphical:
		return
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(folder.path_join(label + ".png")) == OK, "shot " + label)

func sample(seconds: float, label: String) -> void:
	var start := Time.get_ticks_usec()
	var previous := 0
	var peak := 0.0
	var count := 0
	while (Time.get_ticks_usec() - start) * 0.000001 < seconds:
		await process_frame
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if previous:
			peak = maxf(peak, (now - previous) * 0.001)
		previous = now
		count += 1
	var elapsed := (Time.get_ticks_usec() - start) * 0.000001
	print(label, "  fps=", snappedf(count / maxf(elapsed, 0.001), 0.1), "  peak_ms=", snappedf(peak, 0.1))

func closed_doors() -> void:
	var c = meeting()
	for state in ["none", "booked", "cancelled", "missed"]:
		c.shift.meet = state
		check(not c.offer_stroll(), "no stroll for " + state)
		c.request("walk_start")
		check(c.stroll == null, "walk_start ignored for " + state)
	c.shift.meet = "met"
	c.life.day = 6
	c.life.flags.weekend = true
	check(not c.offer_stroll(), "weekend stays closed")
	c.free()

	c = washed_pair()
	act(c, "out")
	act(c, "leave_alone")
	check(c.life.place == "street" and not c.offer_stroll(), "solo leave stays 2D")
	c.free()

func hands_and_walk() -> void:
	var c = meeting()
	enter(c)
	check(c.stroll != null and c.stage != null, "FIXTURE river loaded")
	if failures:
		c.free()
		return
	key(c, KEY_H)
	key(c, KEY_H)
	tick(c, 64)
	check(c.stroll.hand and c.stroll.reach == 1., "repeat hand press does not drop")
	key(c, KEY_H)
	tick(c, 64)
	check(not c.stroll.hand and c.stroll.reach == 0., "release")
	key(c, KEY_H)
	tick(c, 64)
	check(c.stroll.hand, "hold again")
	key(c, KEY_E)
	tick(c, 40)
	check(c.stroll.guide, "guided walk")
	c.stroll.tick(c, 1. / 60., Vector2(0.4, -1))
	check(not c.stroll.guide, "manual input takes over")
	var z0: float = c.stroll.z
	for i in 40:
		c.stroll.tick(c, 1. / 60., Vector2(-0.6, 1))
	check(c.stroll.z < z0, "walk back")
	var lane0: float = c.stroll.lane
	for i in 36:
		c.stroll.tick(c, 1. / 60., Vector2(0.8, 0))
	check(absf(c.stroll.lane - lane0) > 0.08, "sidestep")
	key(c, KEY_ESCAPE)
	tick(c, 20)
	check(is_zero_approx(c.stroll.speed) or not c.stroll.guide, "stop")
	c.free()

func bench_and_photo() -> void:
	var c = meeting()
	enter(c)
	key(c, KEY_H)
	tick(c, 64)
	key(c, KEY_E)
	for i in 900:
		tick(c, 1)
		if c.stroll.near_seat() and not c.stroll.guide:
			break
	check(c.stroll.near_seat(), "arrive at bench")
	key(c, KEY_C)
	tick(c, 2)
	check(c.stroll.photo and c.stroll.sit == 0., "standing photo")
	key(c, KEY_G)
	key(c, KEY_G)
	key(c, KEY_G)
	check(c.stroll.pose == 0, "three poses wrap")
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	c._input(wheel)
	check(c.stroll.zoom < 0., "zoom in")
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.relative = Vector2(-80, 0)
	c._input(drag)
	check(c.stroll.angle != 0., "reframe")
	key(c, KEY_C)
	tick(c, 2)
	check(not c.stroll.photo, "leave standing photo")
	key(c, KEY_E)
	tick(c, 220)
	check(c.stroll.sit == 1., "sit")
	key(c, KEY_E)
	check(c.stroll.talk == 0 and c.stroll.line_time > 0., "first chat")
	key(c, KEY_E)
	check(c.stroll.talk == 1, "second chat")
	var lines = c.WalkUI.LINES
	for i in range(2,lines.size()+1):
		key(c, KEY_E)
		check(c.WalkUI.spoken(c.stroll)==lines[i%lines.size()][0], "chat cycle %d"%i)
		tick(c, 135)
		check(c.WalkUI.spoken(c.stroll)==lines[i%lines.size()][1], "chat reply %d"%i)
	key(c, KEY_C)
	tick(c, 2)
	check(c.stroll.photo and c.stroll.sit == 1., "seated photo")
	if graphical:
		c.request("walk_snap")
		for i in 40:
			await process_frame
			if c.stage.last_photo != "":
				break
		check(c.stage.last_photo.begins_with(album) and FileAccess.file_exists(c.stage.last_photo), "temp album only")
	key(c, KEY_C)
	c.request("walk_up")
	tick(c, 210)
	check(not c.stroll.resting and c.stroll.sit == 0., "stand up")
	key(c, KEY_E)
	tick(c, 220)
	check(c.stroll.sit == 1., "sit again")
	c.free()

func leave_and_continue() -> void:
	var c = meeting()
	c.slot.path = path
	var coins: int = c.life.coins
	var money: int = c.shift.money
	var needs: Array = c.breakfast.needs.duplicate()
	enter(c)
	key(c, KEY_H)
	tick(c, 20)
	key(c, KEY_K)
	tick(c, 60)
	check(c.stroll == null and c.stage == null and c.life.place == "street", "mid exit returns to street")
	check(c.offer_stroll() and c.offer_ride(), "can stroll or ride after return")
	key(c, KEY_P)
	check(c.phone.page != "", "phone works after leaving river")
	c.phone.page = ""
	key(c, KEY_F2)
	check(c.slot.exists(), "save after leaving river")
	var stamp: int = c.life.minutes
	c.free()
	c = trial()
	key(c, KEY_F3)
	check(c.offer_stroll() and c.life.minutes == stamp and c.life.coins == coins and c.shift.money == money, "cold reload")
	check(c.breakfast.needs == needs and c.shift.meet == "met", "needs and meetup survive")
	enter(c)
	c.request("walk_home")
	tick(c, 70)
	check(c.has_route and not c.stroll, "walk home starts 2D route")
	tick(c, 980)
	check(c.life.place == "night" and c.shift.meet == "home" and c.life.coins == 150 and c.shift.money == 18, "home wallets")
	c.free()

func next_day() -> void:
	var c = meeting()
	enter(c)
	c.request("walk_home")
	tick(c, 70)
	tick(c, 980)
	check(c.life.place == "night", "night home")
	act(c, "sleep")
	act(c, "next")
	check(c.life.day == 2 and c.life.coins == 150 and c.shift.money == 18, "balances tomorrow")
	check(not c.offer_stroll(), "new morning has no river door")
	c.free()

func run() -> void:
	path = OS.get_temp_dir().path_join("river-wrap-%d-%d.bin" % [OS.get_process_id(), Time.get_ticks_usec()])
	album = OS.get_temp_dir().path_join("river-wrap-album-%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(album)
	if FileAccess.file_exists(path):
		quit(2)
		return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	graphical = DisplayServer.get_name() != "headless"

	closed_doors()
	hands_and_walk()
	await bench_and_photo()
	leave_and_continue()
	next_day()

	if graphical and "timing" in args:
		var c = meeting()
		c.set_process(true)
		c.testing = false
		c.album = album
		var boot := Time.get_ticks_usec()
		c.request("walk_start")
		for i in 240:
			await process_frame
			if c.stage and c.curtain <= 0.:
				break
		print("first_enter_ms ", snappedf((Time.get_ticks_usec() - boot) * 0.001, 0.1))
		await sample(1.2, "walk")
		key(c, KEY_H)
		await sample(1.0, "hold")
		key(c, KEY_C)
		await sample(0.8, "photo")
		key(c, KEY_C)
		key(c, KEY_K)
		boot = Time.get_ticks_usec()
		for i in 180:
			await process_frame
			if c.stroll == null and c.curtain <= 0.:
				break
		print("back_2d_ms ", snappedf((Time.get_ticks_usec() - boot) * 0.001, 0.1))
		boot = Time.get_ticks_usec()
		c.request("walk_start")
		for i in 240:
			await process_frame
			if c.stage and c.curtain <= 0.:
				break
		print("second_enter_ms ", snappedf((Time.get_ticks_usec() - boot) * 0.001, 0.1))
		c.free()
	elif graphical:
		var c = meeting()
		enter(c)
		await shot(c, "arrive")
		key(c, KEY_H)
		tick(c, 64)
		await shot(c, "hold")
		key(c, KEY_H)
		tick(c, 64)
		await shot(c, "release")
		key(c, KEY_H)
		tick(c, 64)
		key(c, KEY_E)
		tick(c, 180)
		await shot(c, "walk")
		for i in 700:
			tick(c, 1)
			if c.stroll.near_seat() and not c.stroll.guide:
				break
		await shot(c, "bench")
		key(c, KEY_E)
		tick(c, 220)
		await shot(c, "seated")
		key(c, KEY_E)
		await shot(c, "chat")
		key(c, KEY_C)
		tick(c, 8)
		await shot(c, "photo")
		c.request("walk_snap")
		for i in 50:
			await process_frame
			if c.stage.last_photo != "":
				break
		if c.stage.last_photo != "":
			DirAccess.copy_absolute(c.stage.last_photo, folder.path_join("photo_clean.png"))
		key(c, KEY_C)
		c.request("walk_up")
		tick(c, 210)
		key(c, KEY_K)
		tick(c, 60)
		await shot(c, "street")
		c.free()

	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	print("MORNING_STROLL_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
