extends "res://tests/morning_rail.gd"
## W1 wrap checks. Isolated checkpoint and album only.
## Headless by default. Windowed stills stay outside the project.

var shots := ""
var graphical := false
const RIVER := "river-2026-04-01T18-29-01-17.png"
const EXPRESS_SHOT := "express-2026-12-30T10-15-10-128-d7-m490.png"
const SEASIDE_SHOT := "seaside-2026-12-30T10-16-11-129-d7-m550.png"
const Catalogue = preload("res://scripts/morning/nest/catalogue.gd")

func shot(c, label: String, size := Vector2i(1120, 630)) -> void:
	if shots == "" or not graphical:
		return
	root.size = size
	DisplayServer.window_set_size(size)
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(shots.path_join(label + ".png")) == OK, "shot " + label)

func isolated():
	var c = trial()
	c.album = folder
	c.slot.path = path
	c.memories.restore(folder)
	return c

func saturday_pair():
	var c = isolated()
	for id in ["sat_start", "wash", "out", "leave_pair"]:
		act(c, id)
	check(c.life.day == 6 and c.on_date() and c.can_transit(), "Saturday pair can ride")
	return c

func sunday_pair():
	var c = isolated()
	act(c, "sun_start")
	c.request("sun_yes")
	for id in ["wash", "out", "leave_pair"]:
		act(c, id)
	check(c.life.day == 7 and c.on_date() and c.cafe_invited() and c.can_transit(), "Sunday pair can ride")
	return c

func weekday_pair():
	var c = isolated()
	for id in ["wake_pair", "wash", "out", "leave_pair"]:
		act(c, id)
	check(c.life.day == 1 and c.life.place == "street" and c.breakfast.accompanied, "weekday pair street")
	return c

func wait_phase(c, phase: String) -> bool:
	for i in 1200:
		if c.express and c.excursion and c.excursion.phase == phase:
			return true
		tick(c, 1)
	check(false, "missing railway phase %s from %s" % [phase, str([c.life.position, c.life.panel, c.note])])
	return false

func wait_street(c) -> bool:
	for i in 1200:
		if not c.excursion and not c.express and c.life.panel == "":
			tick(c, 4)
			return true
		tick(c, 1)
	check(false, "return street timeout")
	return false

func wait_metro(c) -> bool:
	c.request("metro")
	for i in 1400:
		if c.life.panel == "metro":
			return true
		tick(c, 1)
	check(false, "original metro timeout")
	return false

func metro_to(c, stop: int) -> bool:
	var coins: int = c.life.coins
	var other: int = c.shift.money
	var start: int = c.City.nearest(c.life.position)
	if not wait_metro(c):
		return false
	c.request("rail" + str(stop))
	for i in 900:
		if c.life.place == "street" and c.life.panel == "" and c.animation == "" and c.life.position == c.City.GATES[stop]:
			check(c.life.coins == coins - 3 and c.shift.money == other, "original metro fare is separate")
			check(c.life.minutes >= 0 and c.City.nearest(c.life.position) == stop, "original metro reached stop")
			return true
		tick(c, 1)
	check(false, "original metro ride timeout from %d" % start)
	return false

func walk_plaza(c) -> bool:
	var gate: Vector2 = c.City.GATES[5]
	c.route(gate.x, gate.y, "")
	for i in 5000:
		if c.at_terminal() and c.can_transit() and not c.has_route and c.life.position.distance_to(gate) <= 16.:
			return true
		tick(c, 1)
	check(false, "walk to plaza timeout at " + str(c.life.position))
	return false

func pair_metro_plaza(c) -> bool:
	var coins: int = c.life.coins
	var other: int = c.shift.money
	trip(c, true, 5)
	if failures:
		return false
	check(c.at_terminal() and c.life.coins == coins - 3 and c.shift.money == other, "pair metro to plaza costs 3")
	return c.at_terminal()

func enter_hall(c) -> bool:
	key(c, KEY_Y)
	return wait_phase(c, "hall")

func buy_and_board(c, window_bubu: bool) -> bool:
	key(c, KEY_E)
	if not c.excursion or c.excursion.phase != "review":
		check(false, "review after hall")
		return false
	key(c, KEY_2 if window_bubu else KEY_1)
	check(c.excursion.bubu_window == window_bubu, "seat choice sticks")
	key(c, KEY_E)
	var paid: int = c.life.coins
	key(c, KEY_E)
	check(c.excursion.phase == "check" and c.life.coins == paid, "double pay does not charge twice")
	if not wait_phase(c, "ready"):
		return false
	key(c, KEY_E)
	key(c, KEY_E)
	check(c.excursion.phase == "board", "double board stays one boarding")
	return wait_phase(c, "travel")

func finish_leg(c) -> bool:
	key(c, KEY_E)
	if not wait_phase(c, "arrive"):
		return false
	key(c, KEY_E)
	key(c, KEY_E)
	return wait_phase(c, "shore")

func return_home(c) -> bool:
	key(c, KEY_K)
	key(c, KEY_K)
	return wait_street(c)

func cabin_play(c) -> void:
	var start: int = c.excursion.start
	key(c, KEY_H)
	tick(c, 60)
	check(c.express.grip > .97 and c.excursion.hold, "H holds hands")
	key(c, KEY_F)
	tick(c, 82)
	check(c.express.lean > .95 and c.express.lids.visible and c.excursion.resting, "F leans to rest")
	key(c, KEY_D)
	tick(c, 95)
	check(c.excursion.snack > 0. and not c.excursion.hold and not c.express.lids.visible, "D shares rice balls")
	key(c, KEY_V)
	tick(c, 92)
	check(c.express.lens < .01 and c.excursion.clock_minutes() >= start, "V looks out the window")
	key(c, KEY_C)
	tick(c, 2)
	key(c, KEY_P)
	key(c, KEY_F2)
	key(c, KEY_F3)
	check(c.excursion != null and c.phone.page == "" and not c.slot.exists(), "phone and F2/F3 blocked on train")

func shore_play(c) -> void:
	key(c, KEY_E)
	tick(c, 280)
	check(c.excursion.pier and c.express.promenade == 1., "E walks the pier once")
	key(c, KEY_H)
	tick(c, 40)
	check(c.excursion.wave and c.express.greeting > .9, "H waves on the pier")
	key(c, KEY_C)
	tick(c, 2)
	key(c, KEY_E)
	tick(c, 280)
	check(not c.excursion.pier, "E walks back from the pier")

func round_trip(c, window_bubu: bool) -> Dictionary:
	var coins: int = c.life.coins
	var other: int = c.shift.money
	var start: int = c.life.minutes
	var lead: bool = c.bubu_first()
	if not enter_hall(c):
		return {}
	check(c.life.coins == coins, "hall does not charge")
	if not buy_and_board(c, window_bubu):
		return {}
	check(c.life.coins == coins - 20 and c.shift.money == other, "Yier pays 20 once")
	check(c.life.minutes == start, "clock stays until arrival")
	if window_bubu:
		check(c.express.actors[0].actor_id == "bubu", "2 gives Bubu the window")
	else:
		check(c.express.actors[0].actor_id == "yier", "1 gives Yier the window")
	cabin_play(c)
	if not finish_leg(c):
		return {}
	check(c.life.minutes == start + 60 and c.life.coins == coins - 20, "outbound takes 60 minutes")
	shore_play(c)
	if not return_home(c):
		return {}
	check(c.life.minutes == start + 120 and c.life.coins == coins - 20 and c.shift.money == other, "return included, Bubu wallet unchanged")
	check(c.life.position == c.City.GATES[5] and c.on_date() and c.bubu_first() == lead, "back at plaza with same leader")
	return {"coins": coins, "start": start, "other": other}

func rail_barriers() -> void:
	var week = weekday_pair()
	week.life.position = week.City.GATES[5]
	week.sync_camera()
	key(week, KEY_Y)
	week.request("rail_open")
	tick(week, 4)
	check(not week.excursion and week.life.panel != "rail", "weekday Y does not enter station")
	week.free()

	var solo = isolated()
	for id in ["sat_start", "wash", "out", "leave_alone"]:
		act(solo, id)
	solo.life.position = solo.City.GATES[5]
	solo.sync_camera()
	key(solo, KEY_Y)
	solo.request("rail_open")
	tick(solo, 4)
	check(not solo.on_date() and not solo.excursion, "solo Y does not enter station")
	solo.free()

	var classic = load("res://main.tscn").instantiate()
	classic.testing = true
	root.add_child(classic)
	classic.set_process(false)
	key(classic, KEY_E)
	tick(classic, 185)
	classic.life.place = "street"
	classic.life.position = classic.City.GATES[5]
	classic.sync_camera()
	key(classic, KEY_Y)
	tick(classic, 4)
	check(classic.life.panel != "rail" and classic.life.place == "street", "classic 2D Y does not enter station")
	classic.free()

	var c = saturday_pair()
	key(c, KEY_Y)
	check(not c.excursion, "home street Y does not teleport")
	if pair_metro_plaza(c):
		key(c, KEY_P)
		c.request("rail_open")
		check(not c.excursion, "phone blocks station")
		key(c, KEY_P)
		key(c, KEY_ESCAPE)
		c.request("rail_open")
		check(not c.excursion, "pause blocks station")
		key(c, KEY_ESCAPE)
		c.request("sat_go")
		tick(c, 8)
		c.request("rail_open")
		check(not c.excursion, "rush blocks station")
		c.stop_route()
		tick(c, 20)
	c.free()

func exits_and_fares() -> void:
	var c = saturday_pair()
	if not pair_metro_plaza(c):
		c.free()
		return
	var before: Dictionary = c.slot.snapshot(c)
	if enter_hall(c):
		key(c, KEY_K)
		check(not c.excursion and c.slot.snapshot(c) == before, "exit from hall is free")
	if enter_hall(c):
		key(c, KEY_E)
		check(c.excursion.phase == "review", "hall E opens seats")
		key(c, KEY_K)
		check(not c.excursion and c.life.coins == before.game.coins, "exit from review is free")
	var coins: int = c.life.coins
	c.life.coins = 19
	if enter_hall(c):
		key(c, KEY_E)
		key(c, KEY_E)
		check(c.excursion.phase == "review" and c.life.coins == 19, "19 coins cannot buy")
		key(c, KEY_K)
	c.life.coins = 20
	if enter_hall(c) and buy_ready_only(c):
		check(c.life.coins == 0, "exactly 20 coins can buy")
		key(c, KEY_K)
		check(not c.excursion and c.life.coins == 20, "refund restores exactly 20")
	c.life.coins = coins
	var start: int = c.life.minutes
	c.life.minutes = 990
	if enter_hall(c):
		key(c, KEY_E)
		check(c.excursion.phase == "review", "16:30 still sells tickets")
		key(c, KEY_K)
	c.life.minutes = 991
	if enter_hall(c):
		key(c, KEY_E)
		check(c.excursion.phase == "hall", "16:31 is closed")
		key(c, KEY_K)
	c.life.minutes = start
	for phase in ["gate", "check", "approach", "ready"]:
		if not enter_hall(c):
			break
		key(c, KEY_E)
		key(c, KEY_1)
		key(c, KEY_E)
		if phase != "gate":
			key(c, KEY_E)
		if phase in ["approach", "ready"]:
			if not wait_phase(c, phase):
				break
		elif c.excursion:
			check(c.excursion.phase == phase, "reached " + phase)
		var paid: int = c.life.coins
		key(c, KEY_K)
		check(not c.excursion and c.life.coins == paid + 20, "refund before boarding from " + phase)
	c.free()

func buy_ready_only(c) -> bool:
	key(c, KEY_E)
	key(c, KEY_1)
	key(c, KEY_E)
	return c.excursion != null and c.excursion.paid and c.life.coins == 0

func sunday_and_lead() -> void:
	var sun = sunday_pair()
	if pair_metro_plaza(sun):
		var trip_info: Dictionary = round_trip(sun, true)
		check(not trip_info.is_empty() and sun.cafe_invited() and sun.on_date(), "Sunday round trip keeps cafe invite")
	sun.free()

	var lead = saturday_pair()
	key(lead, KEY_TAB)
	check(lead.bubu_first(), "Bubu leads")
	if pair_metro_plaza(lead):
		var led: Dictionary = round_trip(lead, false)
		check(not led.is_empty() and lead.bubu_first(), "Bubu still leads after train")
	lead.free()

func walk_and_old_metro() -> void:
	var walk = saturday_pair()
	var coins: int = walk.life.coins
	var other: int = walk.shift.money
	if walk_plaza(walk):
		check(walk.life.coins == coins and walk.shift.money == other, "walking to plaza costs no fare")
		check(walk.at_terminal() and walk.can_transit(), "walk reaches plaza sidewalk")
		if enter_hall(walk):
			key(walk, KEY_K)
			check(not walk.excursion, "walk-in station can leave")
	walk.free()

	var old = saturday_pair()
	if metro_to(old, 5):
		check(old.at_terminal() and old.on_date(), "original metro reaches plaza")
		key(old, KEY_Y)
		check(wait_phase(old, "hall"), "Y after original metro opens hall")
		if old.excursion:
			key(old, KEY_K)
	old.free()

func second_trip() -> void:
	var c = saturday_pair()
	if not pair_metro_plaza(c):
		c.free()
		return
	var first: Dictionary = round_trip(c, true)
	if first.is_empty():
		c.free()
		return
	var coins: int = c.life.coins
	var other: int = c.shift.money
	if enter_hall(c):
		key(c, KEY_E)
		key(c, KEY_2)
		key(c, KEY_E)
		check(c.life.coins == coins - 20 and c.shift.money == other, "second trip charges another 20")
		key(c, KEY_K)
		check(c.life.coins == coins, "second trip refund before boarding")
	c.free()

func home_save() -> void:
	var c = sunday_pair()
	if not pair_metro_plaza(c):
		c.free()
		return
	var trip_info: Dictionary = round_trip(c, false)
	if trip_info.is_empty():
		c.free()
		return
	if venue(c, "sat_home", "night"):
		key(c, KEY_F2)
		check(c.slot.exists(), "Sunday home F2 after train")
		var coins: int = c.life.coins
		var other: int = c.shift.money
		c.free()
		c = isolated()
		key(c, KEY_F3)
		tick(c, 3)
		check(c.life.place == "night" and c.life.coins == coins and c.shift.money == other, "F3 restores home wallets")
	c.free()

func put_photo(name: String, color: Color) -> void:
	var fixture := Image.create(1280, 720, false, Image.FORMAT_RGB8)
	fixture.fill(color)
	check(fixture.save_png(folder.path_join(name)) == OK, "FIXTURE " + name)

func open_album(c) -> void:
	if c.phone.page == "":
		key(c, KEY_P)
	if c.phone.page != "album":
		key(c, KEY_3)

func pick(c, name: String) -> void:
	open_album(c)
	for i in maxi(1, c.memories.names.size()):
		if c.memories.current() == name:
			return
		c.request("album_next")

func night_home():
	var c = isolated()
	c.life.day = 6
	c.life.place = "night"
	c.life.minutes = 1100
	c.life.flags = {"bubu_date": true, "off": true, "weekend": true}
	c.life.coins = 130
	c.shift.money = 18
	c.bubu = Vector2(5.125, 2.625)
	c.sync_camera()
	c.memories.restore(folder)
	return c

func cycle_pair(c, side: int, name: String) -> void:
	var id := "nest_left" if side == 0 else "nest_right"
	for i in maxi(2, c.draft.gallery.names.size() + 1):
		if c.draft.pair[side] == name:
			return
		c.request(id)

func album_and_frame(express_name: String, seaside_name: String) -> void:
	var album = preload("res://scripts/morning/memory/album.gd").new()
	check(album._valid(express_name) and album.location(express_name) == "海风号列车", "express prefix managed")
	check(album._valid(seaside_name) and album.location(seaside_name) == "晴海市", "seaside prefix managed")
	check(Catalogue.location(express_name).begins_with("海风号列车"), "express double-frame label")

	var c = saturday_pair()
	if not FileAccess.file_exists(folder.path_join(RIVER)):
		put_photo(RIVER, Color("7aa0b8"))
	if not FileAccess.file_exists(folder.path_join(express_name)):
		put_photo(express_name, Color("6aa7c9"))
	if not FileAccess.file_exists(folder.path_join(seaside_name)):
		put_photo(seaside_name, Color("e0a15a"))
	open_album(c)
	check(RIVER in c.memories.names and express_name in c.memories.names and seaside_name in c.memories.names, "mixed album lists old and trip photos")
	pick(c, express_name)
	c.request("album_star")
	c.request("album_frame")
	check(c.memories.framed == express_name, "pin express photo")
	pick(c, seaside_name)
	c.request("album_star")
	c.request("album_frame")
	check(c.memories.framed == seaside_name, "replace with seaside photo")
	pick(c, RIVER)
	check(c.memories.picture != null, "old photo still opens")
	c.request("album_star")
	key(c, KEY_P)
	c.free()

	c = night_home()
	act(c, "nest_open")
	check(c.draft != null, "FIXTURE nest opens")
	if c.draft:
		c.request("nest_photos")
		cycle_pair(c, 0, seaside_name)
		cycle_pair(c, 1, RIVER)
		check(c.draft.pair[0] == seaside_name and c.draft.pair[1] == RIVER, "double frame takes seaside and old photo")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
		check(c.nest.complete() and c.life.coins == 130 and c.shift.money == 18, "framing keeps wallets")
		key(c, KEY_F2)
	c.free()
	c = isolated()
	key(c, KEY_F3)
	tick(c, 3)
	check(c.nest.pair == [seaside_name, RIVER] and c.life.coins == 130 and c.shift.money == 18, "F3 keeps frame and wallets")
	c.free()

func live_photo() -> Array:
	var names := ["", ""]
	if not graphical:
		return names
	var c = saturday_pair()
	c.testing = false
	c.set_process(true)
	if pair_metro_plaza(c) and enter_hall(c) and buy_and_board(c, true):
		await process_frame
		await RenderingServer.frame_post_draw
		var when: int = c.excursion.clock_minutes()
		key(c, KEY_C)
		tick(c, 3)
		for name in DirAccess.get_files_at(folder):
			if name.begins_with("express-") and name.ends_with("-m%d.png" % when):
				names[0] = name
		check(names[0] != "", "live express photo uses cabin clock")
		if finish_leg(c):
			await process_frame
			await RenderingServer.frame_post_draw
			when = c.excursion.clock_minutes()
			key(c, KEY_C)
			tick(c, 3)
			for name in DirAccess.get_files_at(folder):
				if name.begins_with("seaside-") and name.ends_with("-m%d.png" % when):
					names[1] = name
			check(names[1] != "", "live seaside photo uses shore clock")
			return_home(c)
	c.free()
	return names

func button_center(c, id: String) -> Vector2:
	for i in range(c.buttons.size() - 1, -1, -1):
		if c.buttons[i].id == id:
			return c.buttons[i].rect.get_center()
	return Vector2.INF

func tap(c, id: String) -> bool:
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var at := button_center(c, id)
	if not at.is_finite():
		return false
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = at
		e.pressed = pressed
		c._input(e)
	await process_frame
	return true

func click_route() -> void:
	var c = saturday_pair()
	c.set_process(true)
	if not pair_metro_plaza(c):
		c.free()
		return
	await shot(c, "plaza_1120")
	check(await tap(c, "rail_open"), "click 去火车站")
	check(wait_phase(c, "hall"), "click opens hall")
	tick(c, 40)
	await shot(c, "hall_1120")
	check(await tap(c, "rail_go"), "click 选座购票")
	await shot(c, "review_1120")
	check(await tap(c, "rail_b"), "click 布布靠窗")
	check(await tap(c, "rail_go"), "click pay")
	check(await tap(c, "rail_go"), "click 检票进站")
	check(wait_phase(c, "ready"), "click reaches platform")
	await shot(c, "ready_1120")
	check(await tap(c, "rail_go"), "click 一起上车")
	check(wait_phase(c, "travel"), "click boards train")
	tick(c, 40)
	await shot(c, "cabin_1120")
	check(await tap(c, "rail_hand"), "click H")
	check(await tap(c, "rail_rest"), "click F")
	check(await tap(c, "rail_eat"), "click D")
	check(await tap(c, "rail_view"), "click V")
	check(await tap(c, "rail_snap"), "click C")
	check(await tap(c, "rail_go"), "click skip")
	check(wait_phase(c, "arrive"), "click skip arrives")
	check(await tap(c, "rail_go"), "click 一起下车")
	check(wait_phase(c, "shore"), "click reaches shore")
	tick(c, 40)
	await shot(c, "shore_1120")
	check(await tap(c, "rail_go"), "click 沿海走走")
	tick(c, 280)
	check(await tap(c, "rail_hand"), "click wave")
	check(await tap(c, "rail_snap"), "click shore C")
	check(await tap(c, "rail_back"), "click 乘车返程")
	check(wait_street(c), "click return")
	await shot(c, "return_1120")
	open_album(c)
	await shot(c, "album_1120")
	key(c, KEY_P)
	c.free()

	c = sunday_pair()
	c.set_process(true)
	if pair_metro_plaza(c):
		await shot(c, "sunday_plaza_1120")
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
	if pair_metro_plaza(duo) and enter_hall(duo) and buy_and_board(duo, true):
		var coins: int = duo.life.coins
		var phase: String = duo.excursion.phase
		var f1 := InputEventKey.new()
		f1.keycode = KEY_F1
		f1.pressed = true
		root.push_input(f1, true)
		f1.pressed = false
		root.push_input(f1, true)
		await process_frame
		await process_frame
		check(app.active == -1 and not duo.is_inside_tree(), "F1 leaves train to chooser")
		var resume := InputEventKey.new()
		resume.keycode = KEY_1
		resume.pressed = true
		root.push_input(resume, true)
		resume.pressed = false
		root.push_input(resume, true)
		await process_frame
		await process_frame
		check(app.morning == duo and duo.excursion != null and duo.excursion.phase == phase and duo.life.coins == coins, "F1 return keeps unpaid-looking paid trip")
		var f4 := InputEventKey.new()
		f4.keycode = KEY_F4
		f4.pressed = true
		root.push_input(f4, true)
		f4.pressed = false
		root.push_input(f4, true)
		await process_frame
		await process_frame
		check(app.active == 1 and not duo.is_inside_tree(), "F4 leaves train to 3D lab")
		f4.pressed = true
		root.push_input(f4, true)
		f4.pressed = false
		root.push_input(f4, true)
		await process_frame
		await process_frame
		check(app.morning == duo and duo.excursion != null and duo.life.coins == coins, "F4 return keeps the same train trip")
	app.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("rail-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	rail_barriers()
	exits_and_fares()
	sunday_and_lead()
	walk_and_old_metro()
	second_trip()
	home_save()
	await launcher_switch()
	var photos := [EXPRESS_SHOT, SEASIDE_SHOT]
	if graphical:
		var live: Array = await live_photo()
		if live[0] != "":
			photos[0] = live[0]
		if live[1] != "":
			photos[1] = live[1]
		await click_route()
	album_and_frame(photos[0], photos[1])

	print("RAIL WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
