extends "res://tests/morning_ride.gd"
## Stage D wrap checks. Isolated slot only. FIXTURE marks prepared street data.
## Headless by default. With a window, pass -- OUTPUT [timing] for stills or samples.

var folder := ""
var graphical := false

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

func spam() -> void:
	var c = door()
	step(c, "start")
	step(c, "start")
	check(c.ride != null and c.stage != null, "repeat start keeps one ride")
	step(c, "board")
	step(c, "board")
	check(c.ride.mounted and c.life.coins == 48, "repeat board charges once")
	c.request("ride_guide")
	c.request("ride_guide")
	check(c.ride.guided, "repeat guide stays guided")
	for i in 1300:
		tick(c, 1)
		if c.ride.ready_to_park():
			break
	step(c, "park")
	step(c, "park")
	check(c.ride.parked and c.life.coins == 48, "repeat park does not charge")
	step(c, "board")
	check(c.ride.mounted and c.life.coins == 48, "reboard at bay is free")
	c.free()

func manual_edges() -> void:
	var l := Life.new()
	l.place = "street"
	l.position = Vector2(Life.HOME, 334)
	l.coins = 50
	var r := Route.new(l)
	check(r.board(l) and l.coins == 48, "FIXTURE outbound fare")
	for i in 40:
		r.tick(l, 1. / 60., Vector2.UP, false)
	check(r.drive.speed > 0 and not r.guided, "manual throttle")
	for i in 50:
		r.tick(l, 1. / 60., Vector2.ZERO, true)
	check(r.drive.speed == 0 and not r.guided, "space brake stops")
	for i in 40:
		r.tick(l, 1. / 60., Vector2.DOWN, false)
	check(r.drive.speed < 0, "reverse")
	for i in 40:
		r.tick(l, 1. / 60., Vector2.ZERO, true)
	for i in 80:
		r.tick(l, 1. / 60., Vector2(0.35, -0.25), false)
	check(absf(r.drive.steer) > 0.05, "low speed turn")
	for i in 240:
		r.tick(l, 1. / 60., Vector2(1, -1), false)
	check(r.drive.blocked or r.needs_alignment(), "edge contact asks for help")
	for i in 40:
		r.tick(l, 1. / 60., Vector2.ZERO, true)
	if r.needs_alignment() and r.drive.speed == 0:
		r.align()
		check(not r.needs_alignment() and is_equal_approx(r.drive.center.z, Route.BAY), "align restores lane")
	else:
		check(true, "align not required after this contact")

func leave_and_resume() -> void:
	var c = door()
	c.slot.path = path
	step(c, "start")
	step(c, "board")
	c.request("ride_guide")
	tick(c, 280)
	var at: float = c.ride.street_x()
	key(c, KEY_K)
	tick(c, 120)
	check(c.ride == null and c.stage == null and c.life.coins == 48, "K returns to 2D without refund")
	var old_x: float = c.life.position.x
	for i in 10: c.walk(1./60., Vector2.RIGHT)
	c.walk(1./60.)
	check(c.life.position.x > old_x + 25 and c.offer_ride(), "can ride again after walking in 2D")
	step(c, "start")
	step(c, "board")
	check(c.ride.mounted and c.life.coins == 48, "same day same direction stays free")
	check(absf(c.ride.street_x() - at) < 220, "resume near the previous street progress")
	step(c, "back")
	c.free()

func refusals() -> void:
	var c = door()
	c.life.coins = 1
	step(c, "start")
	step(c, "board")
	check(c.ride != null and not c.ride.mounted and c.life.coins == 1, "short balance cannot board")
	step(c, "back")
	c.free()

	c = washed_pair()
	act(c, "out")
	act(c, "leave_alone")
	check(c.life.place == "street" and not c.offer_ride(), "solo leave stays 2D")
	c.free()

	c = door()
	c.life.flags.off = true
	c.life.position = Vector2(Life.OFFICE, 334)
	c.shift.meet = "booked"
	check(not c.offer_ride(), "booked but unmet cannot ride home")
	c.shift.meet = "missed"
	check(not c.offer_ride(), "missed meeting cannot ride home")
	c.free()

func locks() -> void:
	var c = door()
	c.slot.path = path
	step(c, "start")
	step(c, "board")
	key(c, KEY_TAB)
	key(c, KEY_P)
	key(c, KEY_F2)
	key(c, KEY_F3)
	check(not c.shift.brown and c.phone.page == "" and not c.slot.exists(), "ride blocks switch, phone and slot")
	check(c.ride.hint.contains("2D") or c.ride.hint_time > 0, "blocked actions explain returning to 2D")
	step(c, "back")
	c.free()

func wallets() -> void:
	var c = door()
	leg(c, false)
	if failures:
		c.free()
		return
	check(c.life.place == "lobby" and c.life.coins == 48, "outbound rent only")
	act(c, "lift")
	act(c, "work")
	act(c, "pair_switch")
	act(c, "pair_order")
	act(c, "pair_pick")
	act(c, "pair_drop")
	check(c.shift.money == 18 and c.life.coins == 48, "delivery stays on Bubu")
	act(c, "pair_meet")
	act(c, "pair_switch")
	for id in ["meeting", "lunch", "work", "director", "team", "work", "leave"]:
		act(c, id)
	check(c.life.flags.get("paid") == 100 and c.life.coins == 148 and c.shift.money == 18, "salary stays on Yier")
	check(c.shift.meet == "met", "meetup before return ride")
	leg(c, true)
	check(c.life.coins == 146 and c.shift.money == 18 and c.shift.meet == "home", "return rent separate from delivery")
	c.free()

func original_trips() -> void:
	var c = washed_pair()
	act(c, "out")
	act(c, "leave_alone")
	check(c.life.place == "street" and not c.shift.active, "solo original street")
	var start: Vector2 = c.life.position
	c.request("guide")
	tick(c, 24)
	check(c.has_route and c.life.position.distance_to(start) > 5, "original walk still routes")
	c.free()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	graphical = DisplayServer.get_name() != "headless"

	spam()
	manual_edges()
	leave_and_resume()
	refusals()
	locks()
	wallets()
	original_trips()

	if graphical and "timing" in args:
		var c = door()
		c.set_process(true)
		c.testing = false
		var boot := Time.get_ticks_usec()
		step(c, "start")
		print("first_enter_ms ", snappedf((Time.get_ticks_usec() - boot) * 0.001, 0.1))
		await sample(1.2, "preview")
		step(c, "board")
		c.request("ride_guide")
		await sample(1.6, "ride")
		for i in 900:
			tick(c, 1)
			await process_frame
			if c.ride and absf(c.ride.drive.center.x) < 2.:
				await sample(0.8, "bridge")
				break
		for i in 900:
			tick(c, 1)
			await process_frame
			if c.ride and c.ride.ready_to_park():
				break
		await sample(0.8, "park_ready")
		step(c, "park")
		step(c, "enter")
		await sample(0.8, "back_2d")
		c.free()
	elif graphical:
		var c = door()
		await shot(c, "door")
		step(c, "start")
		await shot(c, "preview")
		step(c, "board")
		await shot(c, "boarded")
		c.request("ride_guide")
		var bridged := false
		for i in 800:
			tick(c, 1)
			if c.ride and not bridged and absf(c.ride.drive.center.x) < 3.:
				await shot(c, "bridge")
				bridged = true
			if c.ride and c.ride.ready_to_park():
				break
		check(bridged, "captured bridge still")
		for i in 900:
			tick(c, 1)
			if c.ride and c.ride.ready_to_park():
				await shot(c, "arrived")
				break
		step(c, "park")
		await shot(c, "parked")
		c.free()

	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	print("MORNING_RIDE_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
