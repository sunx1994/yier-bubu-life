extends "res://tests/morning_gifts.gd"
## W4 wrap checks. Isolated checkpoint, album and stills only.
## Headless by default. Windowed stills stay outside the project.

func bedside():
	var c = trial()
	c.album = folder
	c.slot.path = path
	c.memories.restore(folder)
	check(c.life.place == "bed", "restart at bedside")
	return c

func wait_shop(c) -> bool:
	for i in 200:
		if c.excursion and c.excursion.phase == "gifts" and c.express and c.express.shop:
			return true
		tick(c, 1)
	check(false, "shop did not open")
	return false

func enter_shop(c) -> bool:
	key(c, KEY_G)
	tick(c, 36)
	check(c.excursion != null and c.excursion.phase == "gifts", "G opens shop")
	return wait_shop(c)

func leave_shop(c) -> void:
	for i in 3:
		if c.excursion and c.excursion.phase == "shore":
			break
		key(c, KEY_K)
		tick(c, 20)
	check(c.excursion != null and c.excursion.phase == "shore", "K leaves shop")

func arrive(sunday: bool, lead_bubu := false):
	var c = sunday_pair() if sunday else saturday_pair()
	if lead_bubu:
		key(c, KEY_TAB)
		check(c.bubu_first(), "Bubu leads")
	if not pair_metro_plaza(c) or not ride_to_shore(c):
		c.free()
		return null
	return c

func pick_one(c, index: int) -> void:
	if not enter_beach(c):
		check(false, "enter beach")
		return
	pick_find(c, index)
	leave_beach(c)

func buy_gift(c, kind: int) -> void:
	key(c, KEY_1 + kind)
	tick(c, 8)
	key(c, KEY_E)
	tick(c, 8)
	check(c.excursion != null and c.excursion.counter.mode == "confirm", "confirm gift " + str(kind))

func confirm_buy(c) -> void:
	tick(c, 24)
	key(c, KEY_E)
	tick(c, 24)
	check(c.excursion != null and c.excursion.counter.mode == "wrapped", "gift wrapped")

func post_card(c, view: int) -> void:
	key(c, KEY_P)
	tick(c, 8)
	check(c.excursion.counter.mode == "write", "write card")
	key(c, KEY_1 + view)
	tick(c, 6)
	key(c, KEY_E)
	tick(c, 110)
	check(c.excursion.counter.mode == "post", "card posted")

func plant_cards(c, count: int, day: int) -> void:
	var data := Book.read(c.life)
	data.cards.clear()
	for i in count:
		data.cards.append({"kind": i % 3, "day": day, "trip": day * 1440 + 80 + i, "seen": true})
	c.life.souvenirs.qinghai = data

func one_shell_and_zero_mail() -> void:
	var c = arrive(false)
	if c == null:
		return
	var day: int = c.life.day
	pick_one(c, 1)
	check(Book.read(c.life).shells == [0, day, 0], "only one shell recorded")
	check(enter_shop(c), "shop after one shell")
	var other: int = c.shift.money
	c.life.coins = 0
	key(c, KEY_1)
	tick(c, 8)
	key(c, KEY_E)
	tick(c, 16)
	check(c.excursion.counter.mode == "pick" and c.life.coins == 0 and Book.read(c.life).gifts.is_empty(), "zero coins cannot buy")
	post_card(c, 2)
	check(Book.read(c.life).cards.size() == 1 and c.life.coins == 0 and c.shift.money == other, "zero coins still mail once")
	leave_shop(c)
	check(enter_shop(c), "reenter shop")
	key(c, KEY_P)
	key(c, KEY_E)
	tick(c, 20)
	check(Book.read(c.life).cards.size() == 1, "same trip cannot mail twice")
	leave_shop(c)
	finish_trip(c)
	c.free()

func exact_three_and_second_trip() -> void:
	var c = arrive(false, true)
	if c == null:
		return
	var other: int = c.shift.money
	var lead: bool = c.bubu_first()
	check(enter_shop(c), "first trip shop")
	c.life.coins = 3
	buy_gift(c, 0)
	key(c, KEY_E)
	tick(c, 8)
	check(c.life.coins == 3 and c.excursion.counter.mode == "confirm", "rapid second E does not pay yet")
	key(c, KEY_K)
	tick(c, 12)
	check(c.excursion.counter.mode == "pick" and c.life.coins == 3, "cancel purchase")
	buy_gift(c, 0)
	confirm_buy(c)
	key(c, KEY_E)
	tick(c, 12)
	check(c.life.coins == 0 and Book.read(c.life).gifts.size() == 1 and c.shift.money == other, "exact 3 buys lighthouse once")
	leave_shop(c)
	check(finish_trip(c), "return first trip")
	check(c.bubu_first() == lead, "leader kept after first trip")
	c.life.coins = 40
	check(ride_to_shore(c), "same day second trip")
	check(enter_shop(c), "second trip shop")
	c.life.coins = 4
	buy_gift(c, 1)
	confirm_buy(c)
	check(c.life.coins == 0 and Book.read(c.life).gifts.size() == 2, "exact 4 buys sail on second trip")
	leave_shop(c)
	check(finish_trip(c), "return second trip")
	c.life.coins = 40
	check(ride_to_shore(c), "same day third trip")
	check(enter_shop(c), "third trip shop")
	c.life.coins = 5
	buy_gift(c, 2)
	confirm_buy(c)
	check(c.life.coins == 0 and Book.read(c.life).gifts.size() == 3, "exact 5 buys chime")
	leave_shop(c)
	finish_trip(c)
	c.free()

func thirteenth_card() -> void:
	var c = arrive(false)
	if c == null:
		return
	check(enter_shop(c), "shop for thirteenth card")
	plant_cards(c, 12, c.life.day)
	c.excursion.counter.data = Book.read(c.life)
	var oldest: int = Book.read(c.life).cards[-1].trip
	key(c, KEY_P)
	tick(c, 10)
	check(c.excursion.counter.mode == "write" and Book.read(c.life).cards.size() == 12, "twelfth card still held")
	check(Book.read(c.life).cards.size() >= Book.LIMIT, "replace hint ready")
	if graphical:
		c.set_process(true)
		await shot(c, "replace_1120")
		c.set_process(false)
	key(c, KEY_E)
	tick(c, 110)
	var cards: Array = Book.read(c.life).cards
	check(cards.size() == 12 and cards[0].trip != oldest and cards[-1].trip != oldest, "thirteenth card replaces oldest")
	leave_shop(c)
	finish_trip(c)
	c.free()

func saturday_hotel_sunday() -> void:
	var c = arrive(false)
	if c == null:
		return
	var day: int = c.life.day
	var other: int = c.shift.money
	pick_one(c, 0)
	check(enter_shop(c), "Saturday shop")
	c.life.coins = 3
	buy_gift(c, 0)
	confirm_buy(c)
	post_card(c, 0)
	leave_shop(c)
	c.life.coins = 12
	hotel_key(c, KEY_J, "desk")
	hotel_key(c, KEY_E, "preview")
	hotel_key(c, KEY_E, "room")
	key(c, KEY_F2)
	check(c.slot.snapshot(c).v == 2, "hotel F2 after gifts")
	var saved := Book.read(c.life)
	var coins: int = c.life.coins
	c.free()
	c = bedside()
	key(c, KEY_F3)
	tick(c, 4)
	if not wait_phase(c, "hotel"):
		c.free()
		return
	check(Book.read(c.life) == saved and c.life.coins == coins, "new process F3 keeps gifts")
	hotel_key(c, KEY_E, "sunset")
	hotel_key(c, KEY_K, "night")
	hotel_key(c, KEY_E, "sleep")
	tick(c, 530)
	hotel_key(c, KEY_E, "morning")
	hotel_key(c, KEY_E, "out")
	check(c.life.day == day + 1, "Sunday checkout")
	pick_one(c, 2)
	check(Book.read(c.life).shells == [day, 0, day + 1], "first shell date kept")
	check(enter_shop(c), "Sunday shop after checkout")
	var budget: int = c.life.coins
	var kept := Book.read(c.life)
	key(c, KEY_2)
	key(c, KEY_E)
	tick(c, 20)
	key(c, KEY_E)
	key(c, KEY_P)
	key(c, KEY_E)
	tick(c, 20)
	check(c.life.coins == budget and Book.read(c.life) == kept, "hotel stay still one trip")
	leave_shop(c)
	if finish_trip(c):
		check(c.on_date() and c.life.minutes == 510, "Sunday date resumes")
		if venue(c, "sat_home", "night"):
			tick(c, 80)
			key(c, KEY_G)
			check(c.showcase != null, "Sunday home opens case")
			key(c, KEY_K)
			check(c.shift.money == other, "Bubu wallet unchanged")
	c.free()

func sunday_monday() -> void:
	var c = arrive(true, true)
	if c == null:
		return
	var other: int = c.shift.money
	check(enter_shop(c), "Sunday shop")
	c.life.coins = 5
	buy_gift(c, 2)
	confirm_buy(c)
	post_card(c, 1)
	leave_shop(c)
	c.life.coins = 18
	hotel_key(c, KEY_J, "desk")
	hotel_key(c, KEY_E, "preview")
	key(c, KEY_2)
	tick(c, 8)
	hotel_key(c, KEY_E, "room")
	key(c, KEY_F2)
	c.free()
	c = bedside()
	key(c, KEY_F3)
	tick(c, 4)
	if not wait_phase(c, "hotel"):
		c.free()
		return
	check(Book.read(c.life).gifts.size() == 1 and c.bubu_first(), "Monday F3 keeps gift and leader")
	hotel_key(c, KEY_E, "sunset")
	hotel_key(c, KEY_K, "night")
	hotel_key(c, KEY_E, "sleep")
	tick(c, 530)
	hotel_key(c, KEY_E, "morning")
	hotel_key(c, KEY_E, "out")
	key(c, KEY_K)
	if wait_street(c):
		check(c.life.place == "home" and c.life.minutes == 455, "Monday home after gifts")
		tick(c, 80)
		key(c, KEY_G)
		check(c.showcase != null, "Monday home opens case")
		key(c, KEY_E)
		tick(c, 80)
		key(c, KEY_K)
		act(c, "wash")
		check(c.offer_bento(), "Monday bento after gifts")
		check(c.shift.money == other, "Bubu wallet unchanged Monday")
	c.free()

func cross_week() -> void:
	var c = arrive(false)
	if c == null:
		return
	pick_one(c, 0)
	check(enter_shop(c), "week one shop")
	c.life.coins = 3
	buy_gift(c, 0)
	confirm_buy(c)
	post_card(c, 0)
	leave_shop(c)
	if not finish_trip(c) or not venue(c, "sat_home", "night"):
		c.free()
		return
	tick(c, 80)
	key(c, KEY_F2)
	var saved := Book.read(c.life)
	c.free()
	c = bedside()
	key(c, KEY_F3)
	tick(c, 20)
	check(c.life.place == "night" and Book.read(c.life) == saved, "cross-save keeps first finds")
	c.life.day = 13
	c.life.flags = {"bubu_date": true, "off": true, "weekend": true}
	c.life.place = "street"
	c.life.minutes = 500
	c.life.position = c.City.GATES[5]
	c.life.coins = 40
	c.sync_camera()
	check(ride_to_shore(c), "next week train")
	pick_one(c, 1)
	pick_one(c, 2)
	check(Book.read(c.life).shells == [6, 13, 13], "later finds keep first dates")
	check(enter_shop(c), "next week shop")
	c.life.coins = 4
	buy_gift(c, 1)
	confirm_buy(c)
	check(Book.read(c.life).gifts.size() == 2 and Book.read(c.life).shells.count(0) == 0, "cross-week fills collection")
	leave_shop(c)
	finish_trip(c)
	c.free()

func home_inputs() -> void:
	var c = arrive(false)
	if c == null:
		return
	pick_one(c, 0)
	check(enter_shop(c), "home input shop")
	c.life.coins = 3
	buy_gift(c, 0)
	confirm_buy(c)
	post_card(c, 2)
	leave_shop(c)
	if not finish_trip(c):
		c.free()
		return
	key(c, KEY_G)
	tick(c, 20)
	check(c.life.panel == "swing" and not c.showcase, "street G opens swing")
	key(c, KEY_K)
	tick(c, 20)
	if not venue(c, "sat_home", "night"):
		c.free()
		return
	tick(c, 120)
	key(c, KEY_P)
	check(c.phone.page != "" and not c.showcase, "album opens without case")
	key(c, KEY_P)
	key(c, KEY_J)
	tick(c, 20)
	check(c.life.panel == "diary" and not c.showcase, "diary opens without case")
	key(c, KEY_J)
	tick(c, 12)
	key(c, KEY_I)
	tick(c, 12)
	check(c.closet != null and not c.showcase, "closet opens without case")
	key(c, KEY_ESCAPE)
	tick(c, 12)
	key(c, KEY_F6)
	tick(c, 8)
	check(c.flat.expanded, "expanded home")
	key(c, KEY_F7)
	tick(c, 8)
	check(c.flat.close, "expanded close-up")
	key(c, KEY_G)
	check(c.showcase != null and c.life.panel == "keepsakes", "expanded G opens case")
	key(c, KEY_3)
	key(c, KEY_E)
	tick(c, 20)
	key(c, KEY_K)
	check(c.showcase == null, "expanded case closes")
	key(c, KEY_F6)
	tick(c, 8)
	check(not c.flat.expanded, "original layout")
	key(c, KEY_G)
	check(c.showcase != null, "original G opens case")
	key(c, KEY_3)
	check(c.showcase.page == 2 and c.phone.page == "" and c.life.panel == "keepsakes", "postcard page stays in case")
	key(c, KEY_P)
	key(c, KEY_J)
	key(c, KEY_I)
	check(c.showcase != null and c.phone.page == "" and c.closet == null, "case blocks album diary closet")
	key(c, KEY_K)
	key(c, KEY_F6)
	tick(c, 8)
	check(c.flat.expanded, "expanded for balcony")
	c.target_floor(Vector2(17.125, 7.125))
	tick(c, 12)
	key(c, KEY_G)
	check(c.showcase == null, "walking balcony does not open case")
	tick(c, 390)
	check(c.room_pos.distance_to(Vector2(17.125, 7.125)) < 0.4, "stand on balcony")
	key(c, KEY_P)
	check(c.phone.page != "" and not c.showcase, "balcony album")
	key(c, KEY_P)
	key(c, KEY_J)
	tick(c, 12)
	check(c.life.panel == "diary" and not c.showcase, "balcony diary")
	key(c, KEY_J)
	tick(c, 12)
	key(c, KEY_I)
	tick(c, 12)
	check(c.closet != null and not c.showcase, "balcony closet")
	key(c, KEY_ESCAPE)
	tick(c, 12)
	key(c, KEY_F7)
	tick(c, 8)
	check(c.flat.close, "balcony close-up")
	key(c, KEY_G)
	check(c.showcase != null, "balcony G opens case")
	key(c, KEY_K)
	check(c.showcase == null and c.flat.expanded, "balcony case closes")
	key(c, KEY_F2)
	check(c.slot.exists() and c.slot.snapshot(c).v == 1, "home F2 stays v1")
	c.free()

func launcher_switch() -> void:
	var scratch := folder.path_join("launcher")
	DirAccess.make_dir_recursive_absolute(scratch)
	var app = load("res://launcher.tscn").instantiate()
	app.get_node("Session").child_entered_tree.connect(func(game):
		if game.scene_file_path == "res://morning.tscn":
			game.slot.path = scratch.path_join("pair.bin")
			game.album = scratch
		elif game.scene_file_path == "res://main.tscn":
			game.save_path = scratch.path_join("classic.bin")
	)
	root.add_child(app)
	await process_frame
	await process_frame
	var enter := InputEventKey.new()
	enter.keycode = KEY_1
	enter.pressed = true
	root.push_input(enter, true)
	enter.pressed = false
	root.push_input(enter, true)
	var deadline := Time.get_ticks_msec() + 15000
	while app.morning == null and Time.get_ticks_msec() < deadline:
		await process_frame
	var duo = app.morning
	check(duo != null, "launcher opens the pair")
	if duo == null:
		app.free()
		return
	duo.testing = true
	duo.set_process(false)
	duo.slot.path = scratch.path_join("pair.bin")
	duo.album = scratch
	for id in ["sat_start", "wash", "out", "leave_pair"]:
		act(duo, id)
	if pair_metro_plaza(duo) and ride_to_shore(duo) and enter_shop(duo):
		duo.life.coins = 3
		buy_gift(duo, 0)
		confirm_buy(duo)
		var coins: int = duo.life.coins
		var gifts: int = Book.read(duo.life).gifts.size()
		var f1 := InputEventKey.new()
		f1.keycode = KEY_F1
		f1.pressed = true
		root.push_input(f1, true)
		f1.pressed = false
		root.push_input(f1, true)
		await process_frame
		await process_frame
		check(app.active == -1 and not duo.is_inside_tree(), "F1 leaves shop to chooser")
		var resume := InputEventKey.new()
		resume.keycode = KEY_1
		resume.pressed = true
		root.push_input(resume, true)
		resume.pressed = false
		root.push_input(resume, true)
		await process_frame
		await process_frame
		check(app.morning == duo and duo.excursion != null and duo.life.coins == coins and Book.read(duo.life).gifts.size() == gifts, "F1 return keeps one purchase")
	app.free()

func click_route() -> void:
	var c = saturday_pair()
	c.set_process(true)
	if not pair_metro_plaza(c) or not ride_to_shore(c):
		c.free()
		return
	tick(c, 40)
	await shot(c, "shore_1120")
	check(await tap(c, "rail_gifts"), "click 小铺")
	check(wait_shop(c), "click opens shop")
	tick(c, 40)
	await shot(c, "shop_1120")
	check(await tap(c, "rail_a"), "click 小灯塔")
	check(await tap(c, "rail_go"), "click 选这件")
	tick(c, 24)
	await shot(c, "confirm_1120")
	check(await tap(c, "rail_back"), "click 再想想")
	tick(c, 16)
	check(c.excursion.counter.mode == "pick", "click cancel purchase")
	check(await tap(c, "rail_go"), "click 选这件 again")
	tick(c, 24)
	var coins: int = c.life.coins
	check(await tap(c, "rail_go"), "click 确认购买")
	tick(c, 24)
	check(c.life.coins == coins - 3 and Book.read(c.life).gifts.size() == 1, "click buys once")
	await shot(c, "wrapped_1120")
	check(await tap(c, "rail_write"), "click 寄明信片")
	tick(c, 12)
	check(await tap(c, "rail_c"), "click 晚霞沙滩")
	check(await tap(c, "rail_hand"), "click 读背面")
	await shot(c, "card_1120")
	check(await tap(c, "rail_go"), "click 投进邮筒")
	tick(c, 110)
	check(Book.read(c.life).cards.size() == 1, "click posts once")
	check(await tap(c, "rail_go"), "click 回栈桥")
	check(wait_phase(c, "shore"), "click back to pier")
	tick(c, 40)
	check(await tap(c, "rail_back"), "click 乘车返程")
	check(wait_street(c), "click return plaza")
	await shot(c, "plaza_1120")
	key(c, KEY_G)
	tick(c, 20)
	check(c.life.panel == "swing" and not c.showcase, "click plaza G opens swing")
	key(c, KEY_K)
	tick(c, 20)
	check(await tap(c, "sat_home"), "click 带礼物回家")
	tick(c, 1450)
	check(c.life.place == "night", "click home")
	tick(c, 160)
	check(c.can_unpack(), "home ready for case")
	await shot(c, "home_1120")
	check(await tap(c, "case_open"), "click 晴海礼物")
	tick(c, 20)
	check(c.showcase != null, "click opens case")
	await shot(c, "case_1120")
	check(await tap(c, "case_do"), "click 一起拆礼物")
	tick(c, 80)
	await shot(c, "unwrap_1120")
	check(await tap(c, "case_card"), "click 明信片")
	check(await tap(c, "case_do"), "click 一起读信")
	tick(c, 40)
	await shot(c, "letter_1120")
	check(await tap(c, "case_close"), "click 收好")
	check(c.showcase == null, "click closes case")
	check(await tap(c, "terrace_swap"), "click 扩建房")
	tick(c, 12)
	check(c.flat.expanded, "click expanded")
	check(await tap(c, "terrace_camera"), "click 近景")
	tick(c, 20)
	await shot(c, "expanded_1120")
	check(await tap(c, "case_open"), "click expanded case")
	check(c.showcase != null, "expanded case opens")
	await shot(c, "expanded_case_1120")
	check(await tap(c, "case_close"), "click expanded close")
	check(await tap(c, "terrace_swap"), "click 原户型")
	tick(c, 12)
	check(not c.flat.expanded, "click original layout")
	await shot(c, "original_1120")
	check(await tap(c, "case_open"), "click original case")
	check(c.showcase != null, "original case opens")
	await shot(c, "original_case_1120")
	check(await tap(c, "case_close"), "click original close")
	key(c, KEY_P)
	tick(c, 12)
	check(c.phone.page != "" and not c.showcase, "click album after case")
	await shot(c, "album_1120")
	key(c, KEY_P)
	key(c, KEY_J)
	tick(c, 12)
	check(c.life.panel == "diary" and not c.showcase, "click diary after case")
	key(c, KEY_J)
	tick(c, 12)
	key(c, KEY_I)
	tick(c, 12)
	check(c.closet != null and not c.showcase, "click closet after case")
	key(c, KEY_ESCAPE)
	tick(c, 12)
	check(await tap(c, "terrace_swap"), "click 扩建房 again")
	tick(c, 12)
	check(await tap(c, "terrace_camera"), "click 近景 again")
	tick(c, 20)
	c.target_floor(Vector2(17.125, 7.125))
	for i in 420:
		tick(c, 1)
		if c.room_pos.distance_to(Vector2(17.125, 7.125)) < 0.4:
			break
	check(c.room_pos.distance_to(Vector2(17.125, 7.125)) < 0.4, "click walk balcony")
	await shot(c, "balcony_1120")
	check(await tap(c, "case_open"), "click balcony case")
	check(c.showcase != null, "balcony case opens")
	await shot(c, "balcony_case_1120")
	check(await tap(c, "case_close"), "click balcony close")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("gifts-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	one_shell_and_zero_mail()
	exact_three_and_second_trip()
	await thirteenth_card()
	saturday_hotel_sunday()
	sunday_monday()
	cross_week()
	home_inputs()
	await launcher_switch()
	if graphical:
		await click_route()

	print("GIFTS WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
