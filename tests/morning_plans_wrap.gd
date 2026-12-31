extends "res://tests/morning_plans.gd"
## AA wrap checks. Isolated checkpoint, album and stills only.
## Headless by default. Windowed stills stay outside the project.

const Register = preload("res://scripts/morning/roastery/ledger.gd")
const Journal = preload("res://scripts/morning/diary/journal.gd")

func plant_stock(c) -> void:
	c.life.souvenirs.roastery = {
		"day": c.life.day, "spent": 12, "stock": [1, 0, 0],
		"scores": [2, 2, 2], "visits": [1, 1, 1]
	}

func stock_of(c) -> Array:
	return Register.new(c.life).stock.duplicate()

func journal_free(c, day: int):
	var book := Journal.book(c.life)
	return book.days.get(day, {}).get("free_day", [])

func wake_home(day := 1):
	var c = isolated()
	c.life.day = day
	act(c, "wake_pair")
	check(c.life.place == "home" and c.plan_available(), "Q after wake")
	return c

func set_layout(c, expanded: bool) -> void:
	if c.flat.expanded != expanded:
		key(c, KEY_F6)
		tick(c, 8)
	check(c.flat.expanded == expanded, "layout " + ("expanded" if expanded else "original"))

func close_closet(c) -> void:
	key(c, KEY_ESCAPE)
	tick(c, 12)
	check(c.closet == null and c.life.panel == "", "closet closes")

func close_nest(c) -> void:
	if c.draft:
		c.request("nest_back")
		tick(c, 8)
	check(c.draft == null and c.life.panel == "", "frame closes")

func wait_order(c, order: String) -> bool:
	for i in 2400:
		if c.shift.order == order:
			return true
		tick(c, 1)
	check(false, "missing order " + order + " from " + c.shift.order)
	return false

func wait_clock_out(c) -> bool:
	for i in 900:
		if c.can_clock_out():
			return true
		tick(c, 1)
	check(false, "clock-out never ready")
	return false

func home_keys() -> void:
	for expanded in [false, true]:
		var c = wake_home()
		plant_stock(c)
		var stock := stock_of(c)
		set_layout(c, expanded)
		key(c, KEY_Q)
		check(c.agenda_page == "choose" and c.life.panel == "agenda", "Q opens planner")
		key(c, KEY_I)
		key(c, KEY_U)
		check(c.closet == null and c.draft == null and c.agenda_page == "choose", "planner blocks closet and frame")
		key(c, KEY_ESCAPE)
		check(c.agenda_page == "" and c.life.panel == "", "Q closes")
		key(c, KEY_I)
		tick(c, 8)
		check(c.closet != null and c.life.panel == "closet", "I opens closet")
		key(c, KEY_Q)
		check(c.closet != null and c.agenda_page == "", "closet blocks Q")
		close_closet(c)
		act(c, "wash")
		check(c.life.flags.has("wash") and c.agenda_page == "", "wash stays separate")
		check(stock_of(c) == stock, "home keys keep shop stock")
		c.free()

	for expanded in [false, true]:
		var c = night_home()
		c.life.souvenirs.daybook = [{"day": 6, "time": 600, "kind": "park"}]
		plant_stock(c)
		var stock := stock_of(c)
		set_layout(c, expanded)
		key(c, KEY_Q)
		check(c.agenda_page == "history" and c.life.panel == "agenda", "night Q opens notes")
		key(c, KEY_I)
		key(c, KEY_U)
		check(c.closet == null and c.draft == null and c.agenda_page == "history", "notes block closet and frame")
		key(c, KEY_Q)
		key(c, KEY_I)
		tick(c, 8)
		check(c.closet != null and c.agenda_page == "", "night closet opens")
		key(c, KEY_Q)
		check(c.closet != null, "night closet blocks Q")
		close_closet(c)
		act(c, "nest_open")
		check(c.draft != null and c.life.panel == "nest", "U opens frame")
		key(c, KEY_Q)
		check(c.draft != null and c.agenda_page == "", "frame blocks Q")
		close_nest(c)
		key(c, KEY_Q)
		check(c.agenda_page == "history", "Q returns after frame")
		key(c, KEY_ESCAPE)
		check(stock_of(c) == stock, "night keys keep shop stock")
		c.free()

func sunday_reorder() -> void:
	var c = sunday_pair()
	plant_stock(c)
	var stock := stock_of(c)
	var coins: int = c.life.coins
	var other: int = c.shift.money
	var start: int = c.life.minutes
	check(c.cafe_invited() and c.life.day == 7, "Sunday coffee invite")
	key(c, KEY_Q)
	check(c.agenda_page == "choose", "Sunday Q after coffee")
	for stop in c.plan_stops.duplicate():
		c.request("plan_" + stop)
	c.request("plan_trip")
	c.request("plan_shop")
	c.request("plan_park")
	check(c.plan_stops == ["trip", "shop", "park"], "Sunday can reorder")
	c.request("plan_save")
	check(Book.route(c.life) == ["trip", "shop", "park"] and c.cafe_invited(), "Sunday save keeps invite")
	check(c.life.coins == coins and c.shift.money == other and c.life.minutes == start, "reorder costs nothing")
	key(c, KEY_Q)
	c.request("plan_edit")
	for stop in c.plan_stops.duplicate():
		c.request("plan_" + stop)
	c.request("plan_park")
	c.request("plan_shop")
	c.request("plan_save")
	check(Book.route(c.life) == ["park", "shop"] and c.cafe_invited(), "Sunday first stop can change")
	check(stock_of(c) == stock and c.life.total_pay() == 0, "Sunday stock and no wage")
	c.free()

func leave_then_work() -> void:
	var c = morning()
	plant_stock(c)
	var stock := stock_of(c)
	key(c, KEY_Q)
	key(c, KEY_2)
	key(c, KEY_E)
	check(c.life.flags.has("agenda") and not c.life.flags.has("pair_leave"), "leave marked before door")
	key(c, KEY_Q)
	c.request("plan_separate")
	check(c.life.flags.get("agenda") == [] and c.life.flags.get("independent") != "", "changed back to work")
	depart(c)
	check(c.life.place == "street" and not c.life.flags.has("pair_leave") and not c.on_date(), "door goes to work")
	check(c.life.weekday() == "周一" and c.life.coins == 50 and stock_of(c) == stock, "Monday wallets and stock")
	c.free()

	c = morning()
	key(c, KEY_Q)
	key(c, KEY_1)
	key(c, KEY_E)
	key(c, KEY_Q)
	c.request("plan_clear")
	check(not c.life.flags.has("agenda"), "clear leave plan")
	depart(c)
	check(not c.on_date() and not c.life.flags.has("pair_leave"), "clear restores commute")
	c.free()

func reload_office(c):
	key(c, KEY_F2)
	check(c.slot.exists(), "office checkpoint")
	c.free()
	c = isolated()
	key(c, KEY_F3)
	tick(c, 8)
	check(c.life.place == "office" and c.shift.active, "F3 restores office")
	return c

func taxi_stall() -> void:
	var c = desk()
	tick(c, 52)
	check(c.shift.order == "pickup", "Bubu starts pickup")
	var stuck := false
	for i in 900:
		tick(c, 1)
		if c.shift.order == "deliver":
			break
		if c.shift.feet.x > 1170. and c.shift.feet.x < 1190. and c.traffic.occupied(Vector2(1184, 334)):
			stuck = true
			tick(c, 240)
			break
	check(c.shift.order == "deliver" and not stuck, "autonomous pickup reaches the cafe; order=%s feet=%s taxi=%.1f occupied=%s" % [c.shift.order, c.shift.feet, c.traffic.taxi_y, c.traffic.occupied(Vector2(1184, 334))])
	c.free()

func coffee_tab() -> void:
	var c = reload_office(desk())
	plant_stock(c)
	var stock := stock_of(c)
	check(wait_order(c, "deliver"), "Bubu picked up coffee")
	var at: Vector2 = c.shift.feet
	var money: int = c.shift.money
	key(c, KEY_TAB)
	tick(c, 40)
	check(c.shift.brown and c.shift.feet == at and not c.life.flags.has("independent"), "Tab takes over after pickup")
	c.request("pair_cancel")
	check(c.shift.order == "cancelled" and c.shift.money == money, "cancel after coffee pays nothing")
	key(c, KEY_TAB)
	tick(c, 20)
	check(not c.shift.brown and c.life.coins == 50 and stock_of(c) == stock, "Tab returns without wage change")
	c.free()

func early_reroute() -> void:
	var c = reload_office(desk())
	act(c, "work")
	tick(c, 330)
	check(c.life.work == 1 and c.shift.order == "paid", "first task and delivery done")
	check(wait_clock_out(c), "ready to leave early")
	var work: int = c.life.work
	var coins: int = c.life.coins
	var other: int = c.shift.money
	key(c, KEY_Q)
	c.request("plan_early")
	c.request("plan_leave")
	tick(c, 3)
	check(c.early_walk and c.life.place == "office", "walking to lift")
	c.stop_route()
	tick(c, 20)
	check(c.can_clock_out() and not c.life.flags.has("pair_early") and not c.early_walk, "reroute cancels early leave")
	check(c.life.work == work and c.life.coins == coins and c.shift.money == other, "reroute keeps work and wallets")
	check(not c.life.flags.has("paid") and c.life.total_pay() > 0, "full wage still possible")
	c.free()

func wait_garden(c) -> bool:
	for i in 600:
		if Book.done(c.life, "garden"):
			return true
		tick(c, 1)
	check(false, "mint never watered")
	return false

func rain_and_meet() -> void:
	var c = desk(true, 2)
	plant_stock(c)
	var stock := stock_of(c)
	check(c.life.day == 2 and c.life.flags.has("rain_day"), "Tuesday rain")
	act(c, "work")
	check(wait_garden(c) and Book.solo(c) == "garden", "rain day cares for mint")
	act(c, "meeting")
	act(c, "work")
	check(c.life.work == 2 and c.rain_contact(), "rain message ready")
	c.request("rain_message")
	key(c, KEY_1)
	key(c, KEY_P)
	check(c.rain_waiting() and not c.can_clock_out(), "rain pickup blocks early leave")
	c.request("pair_meet")
	check(c.shift.meet != "booked" and c.rain_waiting() and not c.can_clock_out(), "rain appointment blocks office meet")
	key(c, KEY_Q)
	c.request("plan_early")
	check(c.agenda_page == "office" and not c.life.flags.has("pair_early"), "Q cannot early-leave in rain")
	key(c, KEY_ESCAPE)
	check(c.life.coins == 50 and c.life.total_pay() > 0, "rain day wage still open")
	check(stock_of(c) == stock and c.life.weekday() == "周二", "rain keeps stock and weekday")
	c.free()

	c = reload_office(desk())
	act(c, "work")
	tick(c, 330)
	check(wait_clock_out(c), "Monday ready")
	c.request("pair_meet")
	check(c.shift.meet == "booked" and c.can_clock_out(), "plain pickup appointment keeps early leave")
	c.free()

func friday_hotel() -> void:
	var c = morning(5)
	plant_stock(c)
	var stock := stock_of(c)
	key(c, KEY_Q)
	c.request("plan_trip")
	c.request("plan_save")
	depart(c)
	check(c.life.day == 5 and c.life.flags.has("pair_leave") and c.life.total_pay() == 0, "Friday leave unpaid")
	if not pair_metro_plaza(c) or not ride_to_shore(c):
		c.free()
		return
	check(Book.done(c.life, "trip") and c.life.coins == 27, "Friday shore after metro and rail")
	hotel_key(c, KEY_J, "desk")
	hotel_key(c, KEY_E, "preview")
	hotel_key(c, KEY_E, "room")
	check(c.life.coins == 15, "Friday hotel bill")
	key(c, KEY_F2)
	c.free()
	c = isolated()
	key(c, KEY_F3)
	if not wait_phase(c, "hotel"):
		c.free()
		return
	check(c.life.day == 5 and c.life.coins == 15, "Friday hotel reload")
	hotel_key(c, KEY_E, "sunset")
	hotel_key(c, KEY_E, "night")
	hotel_key(c, KEY_E, "sleep")
	tick(c, 550)
	key(c, KEY_F2)
	c.free()
	c = isolated()
	key(c, KEY_F3)
	check(c.life.day == 6 and c.life.minutes == 450 and not c.life.flags.has("pair_leave"), "Saturday dawn")
	check(c.life.coins == 15 and Book.recent(c.life) == "trip", "Saturday keeps fare and yesterday")
	check(stock_of(c) == stock and journal_free(c, 5) == ["trip"], "Friday journal and shop stock")
	c.free()

func tea_load(t: int) -> void:
	var c = isolated()
	key(c, KEY_F3)
	tick(c, 8)
	check(c.life.place == "night" and c.life.day == 2 and c.life.minutes == t + 10, "restart keeps tea time")
	check(c.life.flags.has("mint_tea") and Book.done(c.life, "garden"), "restart keeps tea and garden")
	key(c, KEY_Q)
	c.request("plan_tea")
	check(c.life.minutes == t + 10 and c.life.coins == 50, "restart cannot drink again")
	check(journal_free(c, 2) == ["garden"] and c.shift.money == 0, "restart keeps journal and Bubu wallet")
	check(stock_of(c) == [1, 0, 0], "restart keeps shop stock")
	c.free()

func tea_restart() -> void:
	var c = desk(true, 2)
	plant_stock(c)
	var stock := stock_of(c)
	act(c, "work")
	check(wait_garden(c), "mint watered")
	key(c, KEY_Q)
	c.request("plan_early")
	act(c, "plan_leave")
	act(c, "guide")
	check(c.life.place == "night", "rain early home")
	key(c, KEY_Q)
	var t: int = c.life.minutes
	var energy: int = c.life.needs[1]
	c.request("plan_tea")
	check(c.life.flags.has("mint_tea") and c.life.minutes == t + 10, "tea once")
	check(c.life.needs[1] == mini(100, energy + 6) and c.life.coins == 50, "tea restores energy, not coins")
	check(stock_of(c) == stock, "tea keeps shop stock")
	key(c, KEY_Q)
	key(c, KEY_F2)
	check(c.slot.exists(), "saved after tea")
	c.free()
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://tests/morning_plans_wrap.gd", "--", "tea-load", path, folder, str(t)
	]), out, true)
	for line in out:
		print(str(line).strip_edges())
	check(code == 0, "new process reloads tea save")

func old_and_broken() -> void:
	var c = night_home()
	c.life.souvenirs.erase("daybook")
	c.life.flags.erase("agenda")
	plant_stock(c)
	var stock := stock_of(c)
	key(c, KEY_F2)
	check(c.slot.exists(), "old save without daybook")
	c.free()
	c = isolated()
	key(c, KEY_F3)
	tick(c, 8)
	check(c.life.place == "night" and c.life.day == 6, "old save loads")
	check(not c.life.souvenirs.has("daybook") and not c.plan_available(), "old night has no Q notes")
	check(Book.past(c.life).is_empty() and stock_of(c) == stock, "old save keeps shop stock")
	act(c, "sleep")
	act(c, "next")
	act(c, "wake_pair")
	check(c.life.day == 7 and c.life.place == "home", "old save continues Sunday")
	c.free()

	c = night_home()
	c.life.souvenirs.daybook = [null, {}, {"kind": "bad", "day": 1, "time": -1}, {"day": 6, "time": 600, "kind": "park"}]
	check(Book.past(c.life).size() == 1 and Book.past(c.life)[0].kind == "park", "broken notes drop, valid note stays")
	key(c, KEY_Q)
	check(c.agenda_page == "history", "damaged book still opens")
	key(c, KEY_ESCAPE)
	c.life.souvenirs.daybook = "nope"
	check(Book.past(c.life).is_empty(), "non-array daybook ignored")
	c.free()

func click_need(c, id: String, why: String) -> bool:
	var ok: bool = await tap(c, id)
	check(ok, why)
	return ok

func click_home() -> void:
	for expanded in [false, true]:
		var c = wake_home()
		c.set_process(true)
		set_layout(c, expanded)
		await shot(c, ("home_exp_" if expanded else "home_old_") + "1120")
		if not await click_need(c, "plan_open", "click Q invite"):
			c.free()
			return
		check(c.agenda_page == "choose", "click opens planner")
		if not await click_need(c, "plan_close", "click close planner"):
			c.free()
			return
		if not await click_need(c, "style_open", "click closet"):
			c.free()
			return
		check(c.closet != null and c.agenda_page == "", "click closet only")
		key(c, KEY_ESCAPE)
		tick(c, 12)
		if not await click_need(c, "wash", "click wash"):
			c.free()
			return
		for i in 600:
			if c.life.flags.has("wash"):
				break
			tick(c, 1)
			await process_frame
		check(c.life.flags.has("wash") and c.agenda_page == "", "click wash only")
		c.free()

	for expanded in [false, true]:
		var c = night_home()
		c.life.souvenirs.daybook = [{"day": 6, "time": 600, "kind": "shop"}]
		c.set_process(true)
		set_layout(c, expanded)
		await shot(c, ("night_exp_" if expanded else "night_old_") + "1120")
		if not await click_need(c, "plan_open", "click night Q"):
			c.free()
			return
		check(c.agenda_page == "history", "click opens notes")
		if not await click_need(c, "plan_close", "click close notes"):
			c.free()
			return
		if not await click_need(c, "style_open", "click night closet"):
			c.free()
			return
		key(c, KEY_ESCAPE)
		tick(c, 12)
		if not await click_need(c, "nest_open", "click frame"):
			c.free()
			return
		for i in 400:
			if c.draft:
				break
			tick(c, 1)
			await process_frame
		check(c.draft != null and c.agenda_page == "", "click frame only")
		c.request("nest_back")
		tick(c, 8)
		c.free()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 4 and args[0] == "tea-load":
		path = args[1]
		folder = args[2]
		tea_load(int(args[3]))
		print("PLANS TEA LOAD ", checks, " checks, ", failures, " failures.")
		quit(1 if failures else 0)
		return
	folder = OS.get_temp_dir().path_join("plans-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	home_keys()
	sunday_reorder()
	leave_then_work()
	taxi_stall()
	coffee_tab()
	early_reroute()
	rain_and_meet()
	friday_hotel()
	tea_restart()
	old_and_broken()
	if graphical:
		await click_home()

	print("PLANS WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
