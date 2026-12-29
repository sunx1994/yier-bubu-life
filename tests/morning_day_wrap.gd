extends "res://tests/morning_day.gd"
## Stage C wrap checks. Isolated slot only. FIXTURE marks prepared office/time data.
## Headless by default. With a window, pass -- OUTPUT to save wrap stills.
const LifeRules = preload("res://scripts/life.gd")

var folder := ""
var graphical := false
var path := OS.get_temp_dir().path_join("twobears-wrap-%d.bin" % Time.get_ticks_usec())

func trial():
	var c = load("res://morning.tscn").instantiate()
	c.testing = true
	root.add_child(c)
	c.set_process(false)
	c.slot.path = path
	return c

func office(job := 0, minutes := 520):
	var c = trial()
	c.life.place = "office"
	c.life.minutes = minutes
	c.life.job = job
	c.life.flags.wash = true
	c.shift.active = true
	c.sync_camera()
	return c

func lobby_at(job: int, minutes: int):
	var c = trial()
	c.life.place = "lobby"
	c.life.minutes = minutes
	c.life.job = job
	c.life.coins = 50
	c.shift.active = true
	return c

func finish_shift(c) -> void:
	if c.life.work == 0:
		if not reach(c, "work", func(): return c.life.work == 1):
			return
	if not reach(c, "meeting", func(): return c.life.flags.has("meeting")):
		return
	if not reach(c, "lunch", func(): return c.life.flags.has("lunch")):
		return
	if not reach(c, "work", func(): return c.life.work == 2):
		return
	if not reach(c, "director", func(): return c.life.panel == "boss"):
		return
	if not reach(c, "team", func(): return c.life.flags.has("team")):
		return
	if not reach(c, "work", func(): return c.life.work == 3):
		return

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
	print(label, "  fps=", snappedf(count / maxf(elapsed, 0.001), 0.1), "  peak_ms=", snappedf(peak, 0.1), "  frames=", count)

func live():
	var c = trial()
	c.set_process(true)
	return c

func measure(size: Vector2i) -> void:
	root.size = size
	DisplayServer.window_set_size(size)
	var tag := "%dx%d" % [size.x, size.y]
	var boot := Time.get_ticks_usec()
	var app = load("res://launcher.tscn").instantiate()
	root.add_child(app)
	await sample(1.6, "first_load " + tag)
	print("first_load_ready_ms ", tag, " ", snappedf((Time.get_ticks_usec() - boot) * 0.001, 0.1))
	app.free()

	var c = live()
	c.life.place = "office"
	c.life.minutes = 520
	c.life.flags.wash = true
	c.shift.active = true
	c.sync_camera()
	await sample(2.0, "office_idle " + tag)
	var switch_at := Time.get_ticks_usec()
	key(c, KEY_TAB)
	var switch_cpu := (Time.get_ticks_usec() - switch_at) * 0.001
	await process_frame
	await RenderingServer.frame_post_draw
	print("switch_ms ", tag, " cpu=", snappedf(switch_cpu, 0.1),
		" frame=", snappedf((Time.get_ticks_usec() - switch_at) * 0.001, 0.1), " brown=", c.shift.brown)
	c.request("pair_order")
	c.request("pair_pick")
	await sample(2.0, "pickup_walk " + tag)
	c.free()

	c = live()
	c.life.place = "lobby"
	c.life.minutes = 530
	c.shift.active = true
	var enter_at := Time.get_ticks_usec()
	c.request("lift")
	for i in 240:
		await process_frame
		if c.life.place == "office":
			break
	print("office_enter_ms ", tag, " ", snappedf((Time.get_ticks_usec() - enter_at) * 0.001, 0.1), " place=", c.life.place)
	c.free()

	c = live()
	c.life.place = "office"
	c.life.minutes = 700
	c.life.work = 1
	c.life.flags.wash = true
	c.shift.active = true
	c.shift.brown = true
	c.shift.order = "deliver"
	c.shift.order_id = c.shift.JOB.id
	c.shift.accepted = c.life.day
	c.shift.feet = c.shift.CAFE
	c.sync_camera()
	c.request("pair_drop")
	await sample(2.0, "deliver_walk " + tag)
	c.free()

	c = live()
	c.life.work = 3
	c.life.flags.paid = 100
	c.life.flags.off = true
	c.life.minutes = 1050
	c.life.place = "street"
	c.life.position = Vector2(LifeRules.OFFICE, 334)
	c.life.coins = 150
	c.shift.active = true
	c.shift.meet = "met"
	c.shift.order = "paid"
	c.shift.money = 18
	c.breakfast.accompanied = true
	c.sync_camera()
	c.request("guide")
	await sample(2.0, "home_walk " + tag)
	c.free()

func shot(c, label: String, size := Vector2i(1280, 720)) -> void:
	if folder == "" or not graphical:
		return
	root.size = size
	DisplayServer.window_set_size(size)
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png(folder.path_join(label + ".png")) == OK, "shot " + label)

func departments() -> void:
	for job in 3:
		var early = lobby_at(job, 530)
		early.request("lift")
		for i in 1200:
			tick(early, 1)
			if early.life.place == "office":
				break
		check(early.life.place == "office" and not early.life.flags.has("late"),
			"FIXTURE on-time lift job=%d" % job)
		early.free()

		var late = lobby_at(job, 555)
		var coins: int = late.life.coins
		late.request("lift")
		for i in 1200:
			tick(late, 1)
			if late.life.place == "office":
				break
		check(late.life.place == "office" and late.life.flags.has("late"),
			"FIXTURE late lift job=%d" % job)
		check(late.life.coins == coins, "late flag waits for payday job=%d" % job)
		late.free()

		var c = office(job, 540)
		var before: int = c.life.coins
		finish_shift(c)
		check(c.life.work == 3 and c.life.flags.has("paid"), "FIXTURE finish job=%d" % job)
		check(c.shift.end(c.life) == LifeRules.SHIFTS[job].end, "department end job=%d" % job)
		var paid: int = c.life.flags.get("paid", 0)
		check(paid == c.life.salary_base() and c.life.coins == before + paid, "salary recorded job=%d" % job)
		c.free()

func switch_during_work() -> void:
	var c = office()
	var coins: int = c.life.coins
	if not reach(c, "work", func(): return c.animation == "work" and c.duration - c.timer >= 1.):
		c.free()
		return
	check(c.life.work == 0 and c.pending == "work", "close-up still running")
	if not swap(c, true):
		c.free()
		return
	c.request("pair_order")
	c.request("pair_order")
	check(c.shift.order == "pickup", "repeat accept keeps one order")
	for i in 1200:
		tick(c, 1)
		if c.life.work == 1:
			break
	check(c.life.work == 1 and c.life.coins == coins, "background work settles once")
	tick(c, 30)
	check(c.life.work == 1, "no second settlement after switch")
	c.free()

func delivery_edges() -> void:
	var c = office()
	key(c, KEY_TAB)
	c.request("pair_order")
	c.request("pair_pick")
	tick(c, 40)
	var origin: Vector2 = c.shift.feet
	var at: int = c.life.minutes
	key(c, KEY_TAB)
	check(not c.shift.brown and c.shift.order == "pickup" and c.shift.feet == origin,
		"switch away keeps pickup in place")
	key(c, KEY_TAB)
	c.request("pair_pick")
	tick(c, 20)
	origin = c.shift.feet
	at = c.life.minutes
	key(c, KEY_P)
	tick(c, 90)
	check(c.phone.page != "" and c.shift.feet == origin and c.life.minutes == at, "phone freezes delivery")
	key(c, KEY_P)
	key(c, KEY_ESCAPE)
	check(c.shift.target == "" and c.shift.order == "pickup", "Esc stops route, keeps order")
	key(c, KEY_ESCAPE)
	tick(c, 20)
	check(c.paused, "second Esc pauses")
	key(c, KEY_ESCAPE)
	check(not c.paused and c.shift.order == "pickup", "resume keeps order")
	c.request("pair_cancel")
	c.request("pair_cancel")
	c.request("pair_order")
	check(c.shift.order == "cancelled" and c.shift.money == 0, "cancel cannot reissue or pay")
	c.free()

	c = office()
	key(c, KEY_TAB)
	act(c, "pair_order")
	act(c, "pair_pick")
	check(c.shift.order == "deliver", "picked up latte")
	act(c, "pair_drop")
	act(c, "pair_drop")
	c.request("pair_drop")
	check(c.shift.order == "paid" and c.shift.money == 18 and c.life.coins == 50,
		"repeat drop pays Bubu once")
	c.free()

	c = office(1, 520)
	key(c, KEY_TAB)
	c.request("pair_order")
	c.life.minutes = 1051 # FIXTURE design grace ends 17:30
	tick(c, 2)
	check(c.shift.order == "expired" and c.shift.money == 0, "timeout uses current department")
	c.free()

func wallets_and_meet() -> void:
	var c = office()
	var yier: int = c.life.coins
	key(c, KEY_TAB)
	act(c, "pair_order")
	act(c, "pair_pick")
	act(c, "pair_drop")
	check(c.shift.money == 18 and c.life.coins == yier, "delivery does not touch Yier coins")
	c.request("pair_meet")
	c.request("pair_unbook")
	check(c.shift.meet == "cancelled", "cancel appointment separately")
	c.request("pair_meet")
	check(c.shift.meet == "booked", "rebook after cancel")
	key(c, KEY_TAB)
	finish_shift(c)
	check(c.life.coins == yier + c.life.flags.get("paid", 0), "salary stays on Yier")
	check(c.shift.money == 18, "Bubu wallet unchanged by salary")
	c.free()

func arrive_orders() -> void:
	# FIXTURE Yier already off work at the gate. Bubu starts at the cafe.
	var late = office()
	late.life.work = 3
	late.life.flags.paid = 100
	late.life.flags.off = true
	late.life.minutes = 1050
	late.life.coins = 150
	late.shift.meet = "booked"
	late.shift.order = "paid"
	late.shift.money = 18
	late.shift.feet = late.shift.CAFE
	late.life.place = "street"
	late.life.position = Vector2(LifeRules.OFFICE, 334)
	late.shift.brown = false
	late.sync_camera()
	check(late.shift.meet == "booked" and not late.breakfast.accompanied, "Yier first still waits")
	key(late, KEY_TAB)
	act(late, "pair_wait")
	check(late.shift.meet == "met" and late.breakfast.accompanied, "Bubu arrives second")
	late.free()

	var early = office()
	early.life.work = 3
	early.life.flags.paid = 100
	early.life.minutes = 1040
	early.shift.meet = "booked"
	early.shift.feet = early.shift.GATE
	early.shift.brown = true
	check(early.shift.meet == "booked", "Bubu first stays booked")
	early.life.place = "street"
	early.life.flags.off = true
	early.life.position = Vector2(LifeRules.OFFICE, 334)
	early.shift.reconcile(early)
	check(early.shift.meet == "met", "Yier arrives second")
	early.free()

	var both = office()
	both.life.work = 3
	both.life.flags.paid = 100
	both.life.flags.off = true
	both.life.minutes = 1050
	both.life.place = "street"
	both.life.position = Vector2(LifeRules.OFFICE, 334)
	both.shift.meet = "booked"
	both.shift.feet = both.shift.GATE
	both.shift.reconcile(both)
	check(both.shift.meet == "met" and both.breakfast.accompanied, "arrive together")
	both.free()

	var miss = office()
	miss.life.work = 3
	miss.life.flags.paid = 100
	miss.life.minutes = 1050
	miss.shift.meet = "booked"
	miss.shift.feet = miss.shift.CAFE
	if not reach(miss, "leave", func(): return miss.life.place == "street"):
		miss.free()
		return
	check(miss.shift.meet == "booked", "leave alone before grace")
	miss.life.minutes = 1141 # FIXTURE admin grace ends 19:00
	tick(miss, 2)
	check(miss.shift.meet == "missed", "miss after grace")
	miss.free()

func home_and_next() -> void:
	var pair = office()
	pair.life.work = 3
	pair.life.flags.paid = 100
	pair.life.flags.off = true
	pair.life.minutes = 1050
	pair.life.place = "street"
	pair.life.position = Vector2(LifeRules.OFFICE, 334)
	pair.shift.meet = "met"
	pair.shift.order = "paid"
	pair.shift.money = 18
	pair.breakfast.accompanied = true
	pair.life.coins = 150
	act(pair, "guide")
	check(pair.life.place == "night" and pair.shift.meet == "home", "walk home together")
	act(pair, "sleep")
	act(pair, "next")
	check(pair.life.day == 2 and pair.shift.order == "none" and pair.shift.money == 18,
		"next day reopens order and keeps wallet")
	check(pair.life.coins == 150, "Yier coins kept overnight")
	pair.free()

	var solo = office()
	solo.life.work = 3
	solo.life.flags.paid = 100
	solo.life.minutes = 1050
	solo.shift.meet = "none"
	solo.shift.feet = solo.shift.CAFE
	if reach(solo, "leave", func(): return solo.life.place == "street"):
		check(not solo.breakfast.accompanied, "solo leave stays unpaired")
	solo.free()

func saves() -> void:
	var c = office()
	key(c, KEY_TAB)
	act(c, "pair_order")
	act(c, "pair_pick")
	c.request("pair_meet")
	var feet: Vector2 = c.shift.feet
	var at: int = c.life.minutes
	key(c, KEY_F2)
	check(c.slot.exists() and c.shift.order == "deliver", "FIXTURE save while holding coffee")
	c.free()
	c = trial()
	key(c, KEY_F3)
	check(c.shift.brown and c.shift.order == "deliver" and c.shift.feet == feet and c.life.minutes == at,
		"cold restore holding coffee")
	act(c, "pair_drop")
	check(c.shift.money == 18, "pay after restore")
	key(c, KEY_F2)
	c.free()
	c = trial()
	key(c, KEY_F3)
	c.request("pair_drop")
	c.request("pair_order")
	check(c.shift.money == 18 and c.shift.order == "paid" and c.life.coins == 50,
		"paid reload cannot repay")
	c.free()

func weekend_solo() -> void:
	var c = washed_pair()
	c.life.day = 6
	c.life.flags.weekend = true # FIXTURE Saturday after a paired wake
	act(c, "out")
	if c.phase == c.Phase.EXIT:
		act(c, "leave_alone")
	check(c.life.place == "street" and not c.shift.active, "weekend leave stays original solo")
	c.free()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	graphical = DisplayServer.get_name() != "headless"

	departments()
	switch_during_work()
	delivery_edges()
	wallets_and_meet()
	arrive_orders()
	home_and_next()
	saves()
	weekend_solo()

	if graphical and "timing" in args:
		await measure(Vector2i(1280, 720))
		await measure(Vector2i(1120, 630))
	elif graphical:
		root.size = Vector2i(1280, 720)
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var c = office()
		await shot(c, "office_1280")
		if reach(c, "work", func(): return c.animation == "work" and c.duration - c.timer >= 1.):
			await shot(c, "typing_1280")
			key(c, KEY_TAB)
			await shot(c, "order_1280")
			act(c, "pair_order")
			await shot(c, "accepted_1280")
			act(c, "pair_pick")
			await shot(c, "carrying_1280")
			act(c, "pair_drop")
			await shot(c, "paid_1280")
			c.request("pair_meet")
			await shot(c, "booked_1280")
		c.free()

		c = office()
		c.life.work = 3
		c.life.flags.paid = 100
		c.life.flags.off = true
		c.life.minutes = 1050
		c.life.place = "street"
		c.life.position = Vector2(LifeRules.OFFICE, 334)
		c.shift.meet = "met"
		c.shift.order = "paid"
		c.shift.money = 18
		c.breakfast.accompanied = true
		c.life.coins = 150
		c.sync_camera()
		await shot(c, "reunion_1280")
		c.free()

		root.size = Vector2i(1120, 630)
		DisplayServer.window_set_size(Vector2i(1120, 630))
		c = office()
		await shot(c, "office_1120", Vector2i(1120, 630))
		key(c, KEY_TAB)
		await shot(c, "order_1120", Vector2i(1120, 630))
		act(c, "pair_order")
		act(c, "pair_pick")
		await shot(c, "carrying_1120", Vector2i(1120, 630))
		c.free()

	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	print("MORNING_DAY_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
