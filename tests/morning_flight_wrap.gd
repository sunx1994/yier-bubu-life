extends "res://tests/morning_flight.gd"
## X wrap checks. Isolated checkpoint, album and stills only.
## Headless by default. Windowed stills stay outside the project.

const Book = preload("res://scripts/morning/gifts/book.gd")
const Looks = preload("res://scripts/morning/closet/looks.gd")
const HATS := {"yier": [1, 1, 1, 1, 0], "bubu": [2, 2, 2, 2, 0]}

func dress(c) -> void:
	c.life.souvenirs.closet = {"yier": HATS.yier.duplicate(), "bubu": HATS.bubu.duplicate()}

func plant_w4(c) -> void:
	c.life.souvenirs.qinghai = {
		"shells": [6, 0, 0],
		"gifts": [{"kind": 0, "day": 6, "trip": 6 * 1440 + 80, "seen": true}],
		"cards": [{"kind": 2, "day": 6, "trip": 6 * 1440 + 80, "seen": true}]
	}

func hats_on(c) -> bool:
	var looks := Looks.read(c.life)
	return looks.size() == 2 and looks[0][3] == 1 and looks[1][3] == 2

func west_bus(c) -> bool:
	trip(c, false, 0)
	check(c.at_airport() and c.can_transit(), "bus arrives at west alley")
	return c.at_airport()

func west_metro(c) -> bool:
	trip(c, true, 0)
	check(c.at_airport() and c.can_transit(), "metro arrives at west alley")
	return c.at_airport()

func enter_hall(c) -> bool:
	return airport(c)

func leave_air(c) -> void:
	for i in 4:
		if not c.flight:
			break
		key(c, KEY_K)
		tick(c, 20)
	check(not c.flight and not c.skyride, "left airport")

func wait_age(c, seconds: float) -> void:
	for i in 240:
		if c.flight and c.flight.age >= seconds:
			return
		tick(c, 1)

func friday_street():
	var c = isolated()
	for id in ["wake_pair", "wash", "out", "leave_pair"]:
		act(c, id)
	c.life.day = 5
	c.life.flags.erase("weekend")
	c.life.position = c.City.GATES[0]
	c.sync_camera()
	check(c.life.day == 5 and not c.life.weekend() and c.life.place == "street", "Friday street")
	return c

func blocked_entry() -> void:
	var friday = friday_street()
	friday.request("air_open")
	key(friday, KEY_Z)
	check(not friday.flight and not friday.skyride, "Friday movie day cannot enter")
	friday.free()

	var c = saturday_pair()
	if not west_bus(c):
		c.free()
		return
	c.life.flags.bubu_date = false
	c.request("air_open")
	key(c, KEY_Z)
	check(not c.flight, "solo cannot enter")
	c.life.flags.bubu_date = true
	c.life.flags.partner = 1
	c.request("air_open")
	key(c, KEY_Z)
	check(not c.flight, "colleague cannot enter")
	c.life.flags.erase("partner")
	c.life.flags.scooter = true
	c.request("air_open")
	key(c, KEY_Z)
	check(not c.flight, "scooter cannot enter")
	c.life.flags.erase("scooter")
	c.phone.page = "home"
	c.request("air_open")
	key(c, KEY_Z)
	check(not c.flight, "phone cannot enter")
	c.phone.page = ""
	c.paused = true
	c.request("air_open")
	key(c, KEY_Z)
	check(not c.flight, "pause cannot enter")
	c.paused = false
	check(enter_hall(c), "clear west alley can enter")
	leave_air(c)
	c.free()

func planner_and_train() -> void:
	var c = saturday_pair()
	if not west_metro(c):
		c.free()
		return
	key(c, KEY_X)
	check(c.ticket and c.ticket.phase == "plan", "planner open at west alley")
	key(c, KEY_Z)
	check(at_phase(c, "hall"), "planner Z enters airport")
	leave_air(c)
	trip(c, true, 5)
	check(c.at_terminal(), "west alley metro to plaza")
	check(ride_to_shore(c), "plaza Y still takes the train")
	key(c, KEY_K)
	check(wait_street(c) and c.on_date(), "train returns to plaza date")
	c.free()

func clocks_and_wallet() -> void:
	var c = saturday_pair()
	if not west_bus(c):
		c.free()
		return
	var other: int = c.shift.money
	c.life.coins = 29
	c.life.minutes = 930
	check(enter_hall(c) and go(c, "buy"), "15:30 still sells tickets")
	key(c, KEY_E)
	tick(c, 24)
	check(c.flight.phase == "buy" and c.life.coins == 29, "29 coins cannot buy")
	c.life.coins = 30
	key(c, KEY_E)
	tick(c, 24)
	check(c.flight.phase == "check" and c.life.coins == 0 and c.shift.money == other, "exact 30 buys once")
	key(c, KEY_1)
	tick(c, 8)
	check(not c.flight.brown_window, "check-in switches Yier to window")
	key(c, KEY_2)
	tick(c, 8)
	check(c.flight.brown_window, "check-in switches Bubu to window")
	if not go(c, "pass") or not go(c, "gate"):
		c.free()
		return
	check(c.flight.phase == "gate", "reached gate after security")
	leave_air(c)
	check(c.life.coins == 30 and c.shift.money == other, "gate refund restores 30")

	c.life.minutes = 931
	check(enter_hall(c), "15:31 hall opens")
	key(c, KEY_E)
	tick(c, 24)
	check(c.flight.phase == "hall" and c.life.coins == 30, "15:31 cannot buy")
	leave_air(c)
	c.free()

func security_refund_and_board() -> void:
	var c = saturday_pair()
	dress(c)
	plant_w4(c)
	if not west_bus(c):
		c.free()
		return
	var other: int = c.shift.money
	var saved := Book.read(c.life)
	c.life.coins = 40
	check(enter_hall(c) and go(c, "buy") and go(c, "check") and go(c, "pass"), "paid into security")
	key(c, KEY_E)
	tick(c, 20)
	check(c.flight.phase == "scan" and c.life.coins == 10, "security started after fare")
	key(c, KEY_K)
	tick(c, 20)
	check(not c.flight and c.life.coins == 40 and c.shift.money == other, "security refund once")
	check(Book.read(c.life) == saved, "W4 collection unchanged after refund")

	check(enter_hall(c) and go(c, "buy") and go(c, "check") and go(c, "pass") and go(c, "gate"), "second boarding")
	key(c, KEY_E)
	key(c, KEY_E)
	key(c, KEY_K)
	tick(c, 8)
	check(c.flight and c.flight.phase == "board" and c.life.coins == 10, "boarding locks refund")
	check(at_phase(c, "seat"), "boarded with hats")
	check(hats_on(c) and c.skyride.actors[0].actor_id == "yier", "default seat keeps Yier at window")
	key(c, KEY_H)
	tick(c, 51)
	check(c.skyride.grip > .98, "holding hands in hats")
	if not go(c, "cruise"):
		c.free()
		return
	key(c, KEY_F)
	tick(c, 70)
	check(c.skyride.lean > .98, "lean together in hats")
	key(c, KEY_V)
	tick(c, 90)
	key(c, KEY_D)
	tick(c, 76)
	check(c.flight.spotted, "find island in hats")
	key(c, KEY_V)
	tick(c, 40)
	if not go(c, "island"):
		c.free()
		return
	key(c, KEY_E)
	check(at_phase(c, "seat") and c.flight.inbound, "full return boards again")
	if not go(c, "cruise"):
		c.free()
		return
	key(c, KEY_K)
	for i in 1200:
		if not c.flight:
			break
		tick(c, 1)
	check(not c.flight and c.can_transit() and c.on_date(), "full return west alley")
	check(c.life.coins == 10 and c.shift.money == other and hats_on(c), "full return wallets and hats")
	check(Book.read(c.life) == saved, "W4 collection survives full flight")
	c.free()

func sunday_quick() -> void:
	var c = sunday_pair()
	dress(c)
	if not west_bus(c):
		c.free()
		return
	var start: int = c.life.minutes
	var other: int = c.shift.money
	c.life.coins = 30
	check(enter_hall(c) and go(c, "buy"), "Sunday buy")
	key(c, KEY_1)
	tick(c, 8)
	check(not c.flight.brown_window, "Sunday Yier window")
	if not go(c, "check") or not go(c, "pass") or not go(c, "gate"):
		c.free()
		return
	if not go(c, "seat"):
		c.free()
		return
	check(c.skyride.actors[0].actor_id == "yier", "Yier sits window")
	if not go(c, "cruise") or not go(c, "island"):
		c.free()
		return
	check(c.life.minutes == start + 90 and c.life.coins == 0, "Sunday outbound settled")
	key(c, KEY_K)
	for i in 1200:
		if not c.flight:
			break
		tick(c, 1)
	check(not c.flight and c.on_date() and c.cafe_invited(), "Sunday quick return keeps cafe")
	check(c.life.minutes == start + 180 and c.life.coins == 0 and c.shift.money == other, "Sunday quick return wallets")
	check(c.life.day == 7 and hats_on(c), "Sunday date and hats kept")
	c.free()

func rapid_switch() -> void:
	var c = saturday_pair()
	plant_w4(c)
	if not west_bus(c):
		c.free()
		return
	var coins: int = c.life.coins
	var other: int = c.shift.money
	var saved := Book.read(c.life)
	var kids: int = c.get_child_count()
	for i in 5:
		check(enter_hall(c), "reenter hall " + str(i))
		key(c, KEY_1)
		key(c, KEY_2)
		key(c, KEY_V)
		key(c, KEY_P)
		key(c, KEY_F2)
		check(c.flight and c.life.panel == "flight" and c.phone.page == "", "flight keeps input " + str(i))
		leave_air(c)
		check(not c.skyride and c.get_child_count() <= kids + 1, "skyride released " + str(i))
	check(c.life.coins == coins and c.shift.money == other and Book.read(c.life) == saved, "rapid switch keeps wallets and W4")
	c.free()

func old_save() -> void:
	var c = saturday_pair()
	plant_w4(c)
	if not venue(c, "sat_home", "night"):
		c.free()
		return
	tick(c, 80)
	key(c, KEY_F2)
	check(c.slot.exists() and c.slot.snapshot(c).v == 1, "old home save is v1")
	var saved := Book.read(c.life)
	c.free()
	c = isolated()
	key(c, KEY_F3)
	tick(c, 20)
	check(c.life.place == "night" and Book.read(c.life) == saved, "F3 reads old save and W4")
	c.free()

func live_name(prefix: String) -> String:
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(prefix) and file.ends_with(".png"):
			return file
	return ""

func snap_now(c, prefix: String) -> String:
	wait_age(c, .56)
	if graphical:
		c.queue_redraw()
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
	key(c, KEY_C)
	tick(c, 4)
	if graphical:
		await process_frame
		await RenderingServer.frame_post_draw
	var name := live_name(prefix)
	check(name != "", "live " + prefix + " photo")
	if name != "":
		var image := Image.new()
		check(image.load(folder.path_join(name)) == OK and image.get_size() == Vector2i(1280, 720), prefix + " is 1280x720")
	return name

func live_swing(c) -> String:
	c.life.position = c.City.GATES[5]
	c.sync_camera()
	key(c, KEY_G)
	tick(c, 80)
	if not c.park_visit:
		check(false, "swing open for old photo")
		return ""
	wait_age_park(c)
	if graphical:
		await process_frame
		await RenderingServer.frame_post_draw
	key(c, KEY_C)
	tick(c, 4)
	if graphical:
		await process_frame
		await RenderingServer.frame_post_draw
	var name := live_name("swing-")
	check(name != "", "live swing photo")
	key(c, KEY_K)
	tick(c, 20)
	return name

func wait_age_park(c) -> void:
	for i in 80:
		if c.park_visit and c.park_visit.age > .52:
			return
		tick(c, 1)

func live_album() -> void:
	if not graphical:
		check(true, "headless skips live photos")
		return
	var c = saturday_pair()
	dress(c)
	c.testing = false
	c.set_process(true)
	if graphical:
		root.size = Vector2i(1280, 720)
		DisplayServer.window_set_size(Vector2i(1280, 720))
	if not west_bus(c) or not enter_hall(c) or not go(c, "buy") or not go(c, "check") or not go(c, "pass") or not go(c, "gate"):
		c.free()
		return
	var air := await snap_now(c, "air-")
	if not go(c, "seat") or not go(c, "cruise"):
		c.free()
		return
	key(c, KEY_V)
	tick(c, 90)
	key(c, KEY_D)
	tick(c, 76)
	var wing := await snap_now(c, "air-")
	if not go(c, "island"):
		c.free()
		return
	var island := await snap_now(c, "island-")
	key(c, KEY_K)
	for i in 1200:
		if not c.flight:
			break
		tick(c, 1)
	check(not c.flight, "photo trip returned")
	c.testing = true
	c.set_process(false)
	if graphical:
		root.size = Vector2i(1120, 630)
		DisplayServer.window_set_size(Vector2i(1120, 630))
	c.free()

	c = saturday_pair()
	c.testing = false
	c.set_process(true)
	var old := await live_swing(c)
	c.testing = true
	c.set_process(false)
	c.free()

	var album = preload("res://scripts/morning/memory/album.gd").new()
	if air != "":
		check(album._valid(air) and album.location(air) == "松果航空", "air prefix managed")
		check(Catalogue.location(air).begins_with("松果航空"), "air double-frame label")
	if island != "":
		check(album._valid(island) and album.location(island) == "云朵岛", "island prefix managed")
	c = saturday_pair()
	c.memories.restore(folder)
	open_album(c)
	if air != "":
		check(air in c.memories.names, "album lists live air photo")
		pick(c, air)
		c.request("album_star")
		check(c.memories.stars.has(air), "star live air photo")
	if island != "":
		check(island in c.memories.names, "album lists live island photo")
	if old != "":
		check(old in c.memories.names, "album lists live old photo")
		pick(c, old)
		check(c.memories.picture != null, "old photo still opens")
	key(c, KEY_P)
	c.free()

	if air != "" and island != "":
		c = night_home()
		act(c, "nest_open")
		check(c.draft != null, "nest opens for live photos")
		if c.draft:
			c.request("nest_photos")
			cycle_pair(c, 0, air)
			cycle_pair(c, 1, island)
			check(c.draft.pair[0] == air and c.draft.pair[1] == island, "double frame takes live air and island")
			c.request("nest_put_window")
			c.request("nest_review")
			c.request("nest_yes")
			c.request("nest_back")
			check(c.nest.pair == [air, island], "framed live flight photos")
			key(c, KEY_F2)
		c.free()
		c = isolated()
		key(c, KEY_F3)
		tick(c, 4)
		check(c.nest.pair == [air, island], "F3 keeps live flight frame")
		c.free()
	if wing != "":
		check(wing.begins_with("air-"), "window photo stays air-")

func click_route() -> void:
	var c = saturday_pair()
	dress(c)
	c.set_process(true)
	if not west_bus(c):
		c.free()
		return
	tick(c, 40)
	await shot(c, "west_1120")
	check(await tap(c, "air_open"), "click 去机场")
	check(at_phase(c, "hall"), "click opens hall")
	tick(c, 40)
	await shot(c, "hall_1120")
	check(await tap(c, "air_go"), "click 选座购票")
	check(at_phase(c, "buy"), "click buy page")
	check(await tap(c, "air_b"), "click 布布靠窗")
	await shot(c, "buy_1120")
	var coins: int = c.life.coins
	check(await tap(c, "air_go"), "click 支付")
	tick(c, 24)
	check(c.flight.phase == "check" and c.life.coins == coins - 30, "click pays once")
	check(await tap(c, "air_a"), "click 一二靠窗")
	check(await tap(c, "air_go"), "click 双人值机")
	check(at_phase(c, "pass"), "click printed passes")
	await shot(c, "pass_1120")
	check(await tap(c, "air_go"), "click 一起过安检")
	check(at_phase(c, "gate"), "click reached gate")
	await shot(c, "gate_1120")
	check(await tap(c, "air_go"), "click 一起登机")
	check(at_phase(c, "seat"), "click seated")
	await shot(c, "seat_1120")
	check(await tap(c, "air_hand"), "click 牵手")
	check(await tap(c, "air_go"), "click 系好安全带")
	check(at_phase(c, "cruise"), "click cruise")
	check(await tap(c, "air_rest"), "click 依偎")
	check(await tap(c, "air_view"), "click 看窗外")
	tick(c, 90)
	check(await tap(c, "air_find"), "click 找小岛")
	tick(c, 76)
	await shot(c, "island_find_1120")
	check(await tap(c, "air_view"), "click 看双熊")
	check(await tap(c, "air_go"), "click 准备降落")
	check(at_phase(c, "island"), "click island")
	await shot(c, "island_1120")
	check(await tap(c, "air_hand"), "click 挥挥手")
	check(await tap(c, "air_back"), "click 快速返程")
	for i in 1200:
		if not c.flight:
			break
		tick(c, 1)
	check(not c.flight and c.at_airport() and c.on_date(), "click return west alley")
	await shot(c, "back_1120")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("flight-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	blocked_entry()
	planner_and_train()
	clocks_and_wallet()
	security_refund_and_board()
	sunday_quick()
	rapid_switch()
	old_save()
	await live_album()
	if graphical:
		await click_route()

	print("FLIGHT WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
