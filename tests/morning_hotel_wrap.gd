extends "res://tests/morning_hotel.gd"
## W3 wrap checks. Isolated checkpoint, album and stills only.
## Headless by default. Windowed stills stay outside the project.

const HOTEL_SHOT := "hotel-2026-12-30T11-45-10-128-d6-m1065.png"
const Journal = preload("res://scripts/morning/diary/journal.gd")
const Looks = preload("res://scripts/morning/closet/looks.gd")
const HATS := {"yier": [1, 1, 1, 1, 0], "bubu": [2, 2, 2, 2, 0]}

func bedside():
	var c = trial()
	c.album = folder
	c.slot.path = path
	c.memories.restore(folder)
	check(c.life.place == "bed", "restart at bedside")
	return c

func dress(c) -> void:
	c.life.souvenirs.closet = {"yier": HATS.yier.duplicate(), "bubu": HATS.bubu.duplicate()}

func plant_frame(c, left: String, right: String) -> void:
	c.life.souvenirs.nest = {"spot": "window", "pair": [left, right], "toys": {}}
	if c.nest:
		c.nest.restore(c)

func wait_mode(c, mode: String) -> bool:
	for i in 500:
		if c.excursion and c.excursion.phase == "hotel" and c.excursion.stay.mode == mode and c.excursion.stay.elapsed >= .48:
			return true
		tick(c, 1)
	check(false, "hotel settle " + mode)
	return false

func wait_dawn(c) -> bool:
	for i in 900:
		if c.excursion and c.excursion.stay.mode == "dawn":
			return wait_mode(c, "dawn")
		tick(c, 1)
	check(false, "dawn timeout")
	return false

func hats_off(c) -> bool:
	if not c.express or not c.express.inn:
		return false
	for item in c.express.inn.wardrobe:
		if item.visible:
			return false
	return c.express.inn.wardrobe.size() > 0

func stash(name: String) -> void:
	var bytes := FileAccess.get_file_as_bytes(path)
	var file := FileAccess.open(folder.path_join(name), FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()

func unstash(name: String) -> void:
	var bytes := FileAccess.get_file_as_bytes(folder.path_join(name))
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()

func snap_state(c) -> Dictionary:
	return {
		"day": c.life.day,
		"minutes": c.life.minutes,
		"coins": c.life.coins,
		"money": c.shift.money,
		"lease": c.life.lease,
		"lead": c.bubu_first(),
		"looks": Looks.read(c.life),
		"journal": Journal.book(c.life).duplicate(true),
		"nest": c.life.souvenirs.get("nest", {}).duplicate(true),
		"album": c.memories.names.duplicate(),
		"framed": c.memories.framed,
		"room": c.excursion.stay.room if c.excursion else -1,
		"mode": c.excursion.stay.mode if c.excursion else "",
		"booked": c.excursion.stay.booked if c.excursion else 0,
		"paid": c.excursion.paid if c.excursion else false
	}

func same_restore(c, before: Dictionary, mode: String) -> void:
	check(c.life.day == before.day and c.life.minutes == before.minutes, "restore date and clock " + mode)
	check(c.excursion.stay.room == before.room and c.excursion.stay.mode == mode, "restore room and stage " + mode)
	check(c.bubu_first() == before.lead, "restore leader " + mode)
	check(Looks.read(c.life) == before.looks, "restore outfits " + mode)
	check(c.life.lease == before.lease and c.life.coins == before.coins and c.shift.money == before.money, "restore rent and wallets " + mode)
	check(Journal.book(c.life) == before.journal, "restore diary " + mode)
	check(c.life.souvenirs.get("nest", {}) == before.nest, "restore frame " + mode)
	check(c.memories.names == before.album and c.memories.framed == before.framed, "restore album " + mode)
	check(c.excursion.paid and c.excursion.stay.booked == before.booked, "restore return ticket " + mode)

func reach_inn(sunday: bool):
	var c = sunday_pair() if sunday else saturday_pair()
	if sunday:
		key(c, KEY_TAB)
		check(c.bubu_first(), "Sunday Bubu leads")
	dress(c)
	if not FileAccess.file_exists(folder.path_join(RIVER)):
		put_photo(RIVER, Color("7aa0b8"))
	if not FileAccess.file_exists(folder.path_join(HOTEL_SHOT)):
		put_photo(HOTEL_SHOT, Color("d9a066"))
	c.memories.restore(folder)
	plant_frame(c, HOTEL_SHOT, RIVER)
	if not pair_metro_plaza(c):
		c.free()
		return null
	if sunday:
		c.life.minutes = 990
	if not ride_to_shore(c):
		c.free()
		return null
	return c

func enter_desk(c) -> bool:
	key(c, KEY_J)
	tick(c, 38)
	check(c.excursion and c.excursion.phase == "hotel" and c.excursion.stay.mode == "desk", "J opens inn")
	return c.excursion != null and c.excursion.stay.mode == "desk"

func book_room(c, room: int) -> bool:
	key(c, KEY_2 if room == 1 else KEY_1)
	tick(c, 8)
	key(c, KEY_E)
	tick(c, 38)
	check(c.excursion.stay.mode == "preview" and c.excursion.stay.room == room, "preview room " + str(room))
	var coins: int = c.life.coins
	var minutes: int = c.life.minutes
	key(c, KEY_E)
	key(c, KEY_E)
	tick(c, 39)
	var rate: int = 18 if room == 1 else 12
	check(c.life.coins == coins - rate and c.life.minutes == 1065 and c.excursion.stay.mode == "room", "one check-in " + str(rate))
	check(minutes < 1065, "clock moves to evening")
	return c.excursion.stay.mode == "room"

func fare_and_switch() -> void:
	var c = reach_inn(false)
	if c == null:
		return
	var start: int = c.life.minutes
	var other: int = c.shift.money
	if not enter_desk(c):
		c.free()
		return
	c.life.coins = 12
	key(c, KEY_2)
	tick(c, 6)
	c.request("rail_go")
	tick(c, 38)
	check(c.excursion.stay.mode == "preview" and c.life.coins == 12, "preview 502 is free")
	key(c, KEY_E)
	tick(c, 20)
	check(c.excursion.stay.mode == "preview" and c.life.coins == 12, "12 coins cannot take 502")
	key(c, KEY_1)
	tick(c, 6)
	check(c.excursion.stay.room == 0 and c.life.coins == 12, "switch to 301 when short")
	c.request("rail_back")
	tick(c, 38)
	check(c.excursion.stay.mode == "desk" and c.life.coins == 12, "K returns to desk unpaid")
	c.request("rail_back")
	tick(c, 38)
	check(c.excursion.phase == "shore" and c.life.coins == 12 and c.life.minutes == start, "back to pier unpaid")
	check(enter_desk(c), "J returns to desk")
	key(c, KEY_1)
	key(c, KEY_E)
	tick(c, 38)
	key(c, KEY_E)
	key(c, KEY_E)
	tick(c, 39)
	check(c.life.coins == 0 and c.excursion.stay.mode == "room" and c.shift.money == other, "exact 12 books 301 once")
	c.free()

	c = reach_inn(true)
	if c == null:
		return
	other = c.shift.money
	start = c.life.minutes
	if not enter_desk(c):
		c.free()
		return
	c.life.coins = 17
	key(c, KEY_2)
	key(c, KEY_E)
	tick(c, 38)
	key(c, KEY_E)
	tick(c, 20)
	check(c.excursion.stay.mode == "preview" and c.life.coins == 17, "17 coins cannot take 502")
	key(c, KEY_1)
	tick(c, 6)
	check(c.excursion.stay.room == 0, "switch rooms when one coin short")
	key(c, KEY_E)
	key(c, KEY_E)
	tick(c, 39)
	check(c.life.coins == 5 and c.excursion.stay.room == 0 and c.shift.money == other, "short 502 still books 301")
	c.free()

	c = reach_inn(true)
	if c == null:
		return
	other = c.shift.money
	if not enter_desk(c):
		c.free()
		return
	c.life.coins = 18
	key(c, KEY_2)
	c.request("rail_go")
	tick(c, 38)
	check(c.life.coins == 18 and c.excursion.stay.mode == "preview", "preview 502 keeps 18")
	key(c, KEY_E)
	key(c, KEY_E)
	tick(c, 39)
	check(c.life.coins == 0 and c.excursion.stay.room == 1 and c.shift.money == other, "exact 18 books 502 once")
	c.free()

	c = reach_inn(false)
	if c == null:
		return
	if not enter_desk(c):
		c.free()
		return
	c.life.coins = 11
	key(c, KEY_1)
	key(c, KEY_E)
	tick(c, 38)
	key(c, KEY_E)
	tick(c, 16)
	check(c.life.coins == 11 and c.excursion.stay.mode == "preview", "11 coins cannot take 301")
	key(c, KEY_2)
	key(c, KEY_E)
	tick(c, 16)
	check(c.life.coins == 11 and c.excursion.stay.mode == "preview", "11 coins cannot take 502")
	key(c, KEY_K)
	tick(c, 38)
	key(c, KEY_K)
	tick(c, 38)
	check(c.excursion.phase == "shore" and c.life.coins == 11, "short stay returns to pier")
	c.free()

func save_here(c, name: String) -> Dictionary:
	check(wait_mode(c, c.excursion.stay.mode), "stable before " + name)
	key(c, KEY_F2)
	check(c.slot.exists() and c.slot.snapshot(c).v == 2, "F2 writes hotel " + name)
	stash(name)
	return snap_state(c)

func restore_named(name: String, before: Dictionary, mode: String) -> void:
	unstash(name)
	var c = bedside()
	key(c, KEY_F3)
	tick(c, 4)
	if wait_hotel_ready(c, mode):
		same_restore(c, before, mode)
	c.free()

func wait_hotel_ready(c, mode: String) -> bool:
	if not wait_phase(c, "hotel"):
		return false
	return wait_mode(c, mode)

func room_checkpoints(sunday: bool, room: int) -> void:
	var tag := "sun" if sunday else "sat"
	var c = reach_inn(sunday)
	if c == null:
		return
	c.life.lease = true
	if not enter_desk(c) or not book_room(c, room):
		c.free()
		return
	var room_state: Dictionary = save_here(c, tag + "-room.bin")
	hotel_key(c, KEY_E, "sunset")
	check(wait_mode(c, "sunset"), "balcony ready")
	var sunset_state: Dictionary = save_here(c, tag + "-sunset.bin")
	hotel_key(c, KEY_E, "night")
	var night_state: Dictionary = save_here(c, tag + "-night.bin")
	hotel_key(c, KEY_E, "sleep")
	tick(c, 180)
	check(c.express.lids.visible and c.express.inn.white.lids.visible, "both asleep " + tag)
	check(hats_off(c), "hats hidden in bed " + tag)
	var night_bytes := FileAccess.get_file_as_bytes(path)
	key(c, KEY_F2)
	check(FileAccess.get_file_as_bytes(path) == night_bytes, "sleep cannot overwrite " + tag)
	check(wait_dawn(c), "wake " + tag)
	check(Looks.read(c.life) == HATS_LOOK(), "outfits kept after dawn " + tag)
	var dawn_state: Dictionary = save_here(c, tag + "-dawn.bin")
	check(c.life.day == room_state.day + 1 and c.life.coins == maxi(0, room_state.coins - 8), "one rent " + tag)
	c.free()

	restore_named(tag + "-room.bin", room_state, "room")
	restore_named(tag + "-sunset.bin", sunset_state, "sunset")
	restore_named(tag + "-night.bin", night_state, "night")
	restore_named(tag + "-dawn.bin", dawn_state, "dawn")

func HATS_LOOK() -> Array:
	return [HATS.yier.duplicate(), HATS.bubu.duplicate()]

func corrupt_hotel() -> void:
	unstash("sat-sunset.bin")
	var c = bedside()
	key(c, KEY_F3)
	tick(c, 4)
	if not wait_hotel_ready(c, "sunset"):
		c.free()
		return
	var before: Dictionary = snap_state(c)
	var saved: Dictionary = c.slot.snapshot(c)
	var cases := [
		{"hotel": {"booked": saved.hotel.booked + 1}},
		{"hotel": {"room": 2}},
		{"hotel": {"mode": "sleep"}},
		{"hotel": {"elapsed": 0.1}},
		{"hotel": {"hold": 1}},
		{"hotel": {"start": 991}},
		{"v": 1},
		{"drop_hotel": true}
	]
	for item in cases:
		var corrupt: Dictionary = saved.duplicate(true)
		if item.has("drop_hotel"):
			corrupt.erase("hotel")
		elif item.has("v"):
			corrupt.v = item.v
		else:
			for k in item.hotel:
				corrupt.hotel[k] = item.hotel[k]
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_var(corrupt)
		file.close()
		key(c, KEY_F3)
		check(c.life.day == before.day and c.life.coins == before.coins and c.shift.money == before.money, "reject corrupt keeps wallets")
		check(c.excursion != null and c.excursion.stay.mode == before.mode and c.excursion.stay.room == before.room and c.excursion.stay.booked == before.booked, "reject corrupt hotel field")
	c.free()

	var desk = bedside()
	var day: int = desk.life.day
	key(desk, KEY_F3)
	tick(desk, 3)
	check(desk.life.place == "bed" and desk.life.day == day and not desk.excursion, "bedside rejects corrupt hotel")
	desk.free()
	unstash("sat-sunset.bin")

func saturday_sunday() -> void:
	var c = reach_inn(false)
	if c == null:
		return
	var other: int = c.shift.money
	if not enter_desk(c) or not book_room(c, 0):
		c.free()
		return
	hotel_key(c, KEY_E, "sunset")
	hotel_key(c, KEY_E, "night")
	hotel_key(c, KEY_E, "sleep")
	check(wait_dawn(c), "Saturday stay wakes Sunday")
	hotel_key(c, KEY_E, "morning")
	hotel_key(c, KEY_E, "out")
	check(c.excursion.phase == "shore" and c.life.day == 7, "Sunday checkout")
	key(c, KEY_B)
	tick(c, 40)
	check(c.excursion.phase == "beach" and c.express.beach.level == 0, "Sunday beach after hotel")
	key(c, KEY_K)
	tick(c, 8)
	key(c, KEY_K)
	if wait_street(c):
		check(c.life.minutes == 510 and c.life.place == "street" and c.on_date() and c.can_transit(), "Sunday date resumes")
		check(c.shift.money == other, "Bubu wallet unchanged after Saturday stay")
		if venue(c, "sat_home", "night"):
			key(c, KEY_F2)
			check(c.slot.snapshot(c).v == 1, "old pair save after hotel")
			key(c, KEY_F3)
			check(c.life.place == "night" and c.life.day == 7 and not c.excursion, "regular pair save restored")
	c.free()

func sunday_monday() -> void:
	var c = reach_inn(true)
	if c == null:
		return
	var other: int = c.shift.money
	if not enter_desk(c) or not book_room(c, 1):
		c.free()
		return
	hotel_key(c, KEY_E, "sunset")
	hotel_key(c, KEY_E, "night")
	hotel_key(c, KEY_E, "sleep")
	check(wait_dawn(c), "Sunday stay wakes Monday")
	check(c.life.minutes == 390 and not c.life.weekend(), "Monday 06:30 at inn")
	hotel_key(c, KEY_E, "morning")
	hotel_key(c, KEY_E, "out")
	key(c, KEY_K)
	if wait_street(c):
		check(c.life.minutes == 455 and c.life.place == "home" and c.breakfast.active, "Monday morning at home")
		check(c.shift.money == other, "Bubu wallet unchanged after Sunday stay")
		act(c, "wash")
		check(c.life.flags.has("wash"), "Monday wash")
		check(c.offer_bento(), "Monday bento offer")
		c.request("bento_offer")
		key(c, KEY_1)
		key(c, KEY_1)
		tick(c, 690)
		check(c.life.flags.has("bento"), "packed lunch after hotel")
		act(c, "out")
		if reach(c, "leave_pair", func(): return c.life.place == "street") and reach(c, "guide", func(): return c.life.place == "lobby"):
			reach(c, "lift", func(): return c.life.place == "office")
			check(c.life.flags.bento.arrived and c.shift.active and not c.life.flags.has("off"), "Monday commute")
	c.free()

func old_and_classic() -> void:
	var night = night_home()
	key(night, KEY_F2)
	check(night.slot.exists() and night.slot.snapshot(night).v == 1, "write old pair save")
	night.free()
	var loaded = bedside()
	key(loaded, KEY_F3)
	tick(loaded, 3)
	check(loaded.life.place == "night" and loaded.life.day == 6 and not loaded.excursion, "old pair save still loads")
	loaded.free()

	var classic = load("res://main.tscn").instantiate()
	classic.testing = true
	classic.save_path = folder.path_join("classic.cfg")
	root.add_child(classic)
	classic.set_process(false)
	key(classic, KEY_E)
	tick(classic, 185)
	classic.life.place = "street"
	classic.life.position = classic.City.GATES[5]
	classic.sync_camera()
	key(classic, KEY_J)
	key(classic, KEY_Y)
	tick(classic, 4)
	check(classic.life.panel != "rail" and classic.life.place == "street", "classic 2D cannot enter inn")
	classic.free()

func live_balcony() -> String:
	var name := ""
	if not graphical:
		return name
	var c = reach_inn(false)
	if c == null:
		return name
	c.testing = false
	c.set_process(true)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	if enter_desk(c) and book_room(c, 1):
		hotel_key(c, KEY_E, "sunset")
		tick(c, 40)
		await process_frame
		await RenderingServer.frame_post_draw
		var when: int = c.excursion.clock_minutes()
		key(c, KEY_C)
		tick(c, 3)
		for file in DirAccess.get_files_at(folder):
			if file.begins_with("hotel-") and file.ends_with("-m%d.png" % when):
				name = file
		check(name != "", "live hotel photo uses balcony clock")
		if name != "":
			var image := Image.new()
			check(image.load(folder.path_join(name)) == OK and image.get_size() == Vector2i(1280, 720), "hotel photo is 1280x720 without UI")
	c.free()
	root.size = Vector2i(1120, 630)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	return name

func click_route() -> void:
	var c = saturday_pair()
	c.set_process(true)
	dress(c)
	if not pair_metro_plaza(c) or not ride_to_shore(c):
		c.free()
		return
	tick(c, 40)
	await shot(c, "shore_1120")
	check(await tap(c, "rail_inn"), "click 住店")
	check(wait_mode(c, "desk"), "click opens desk")
	await shot(c, "desk_1120")
	check(await tap(c, "rail_b"), "click 502")
	check(await tap(c, "rail_go"), "click 先看房间")
	check(wait_mode(c, "preview"), "click preview")
	await shot(c, "preview_1120")
	check(await tap(c, "rail_back"), "click 回前台")
	check(wait_mode(c, "desk"), "click back to desk")
	check(await tap(c, "rail_a"), "click 301")
	check(await tap(c, "rail_go"), "click preview 301")
	check(wait_mode(c, "preview"), "click 301 preview")
	var coins: int = c.life.coins
	check(await tap(c, "rail_go"), "click 入住")
	check(wait_mode(c, "room") and c.life.coins == coins - 12, "click check-in charges once")
	await shot(c, "room_1120")
	check(await tap(c, "rail_go"), "click 去看日落")
	check(wait_mode(c, "sunset"), "click balcony")
	check(await tap(c, "rail_hand"), "click 依偎")
	check(await tap(c, "rail_view"), "click 转过来")
	check(await tap(c, "rail_snap"), "click 合影")
	await shot(c, "sunset_1120")
	check(await tap(c, "rail_go"), "click 回房休息")
	check(wait_mode(c, "night"), "click night")
	await shot(c, "night_1120")
	check(await tap(c, "rail_save"), "click 存档")
	check(c.slot.exists() and c.slot.snapshot(c).v == 2, "click F2 saves hotel")
	check(await tap(c, "rail_go"), "click 一起入睡")
	tick(c, 180)
	check(c.excursion.stay.mode == "sleep" and hats_off(c), "click sleep hides hats")
	await shot(c, "sleep_1120")
	check(wait_dawn(c), "click dawn")
	await shot(c, "dawn_1120")
	check(await tap(c, "rail_go"), "click 看晨光")
	check(wait_mode(c, "morning"), "click morning balcony")
	await shot(c, "morning_1120")
	check(await tap(c, "rail_go"), "click 退房")
	check(wait_phase(c, "shore"), "click checkout")
	tick(c, 40)
	await shot(c, "checkout_1120")
	check(await tap(c, "rail_beach"), "click 去沙滩")
	check(wait_phase(c, "beach"), "click Sunday beach")
	check(await tap(c, "rail_back"), "click beach back")
	check(wait_phase(c, "shore"), "click beach to pier")
	tick(c, 40)
	check(await tap(c, "rail_back"), "click 乘车返程")
	check(wait_street(c), "click return Sunday")
	await shot(c, "return_1120")
	open_album(c)
	await shot(c, "album_1120")
	key(c, KEY_P)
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
	if pair_metro_plaza(duo) and ride_to_shore(duo) and enter_desk(duo) and book_room(duo, 0):
		var coins: int = duo.life.coins
		var mode: String = duo.excursion.stay.mode
		var f1 := InputEventKey.new()
		f1.keycode = KEY_F1
		f1.pressed = true
		root.push_input(f1, true)
		f1.pressed = false
		root.push_input(f1, true)
		await process_frame
		await process_frame
		check(app.active == -1 and not duo.is_inside_tree(), "F1 leaves hotel to chooser")
		var resume := InputEventKey.new()
		resume.keycode = KEY_1
		resume.pressed = true
		root.push_input(resume, true)
		resume.pressed = false
		root.push_input(resume, true)
		await process_frame
		await process_frame
		check(app.morning == duo and duo.excursion != null and duo.excursion.stay.mode == mode and duo.life.coins == coins, "F1 return keeps hotel stay")
		var f4 := InputEventKey.new()
		f4.keycode = KEY_F4
		f4.pressed = true
		root.push_input(f4, true)
		f4.pressed = false
		root.push_input(f4, true)
		await process_frame
		await process_frame
		check(app.active == 1 and not duo.is_inside_tree(), "F4 leaves hotel to 3D lab")
		f4.pressed = true
		root.push_input(f4, true)
		f4.pressed = false
		root.push_input(f4, true)
		await process_frame
		await process_frame
		check(app.morning == duo and duo.excursion != null and duo.life.coins == coins, "F4 return keeps the same hotel stay")
	app.free()

func album_and_frame(hotel_name: String) -> void:
	var album = preload("res://scripts/morning/memory/album.gd").new()
	check(album._valid(hotel_name) and album.location(hotel_name) == "听海旅店", "hotel prefix managed")
	check(Catalogue.location(hotel_name).begins_with("听海旅店"), "hotel double-frame label")
	var c = saturday_pair()
	if not FileAccess.file_exists(folder.path_join(RIVER)):
		put_photo(RIVER, Color("7aa0b8"))
	if not FileAccess.file_exists(folder.path_join(hotel_name)):
		put_photo(hotel_name, Color("d9a066"))
	c.memories.restore(folder)
	open_album(c)
	check(RIVER in c.memories.names and hotel_name in c.memories.names, "mixed album lists old and hotel photos")
	pick(c, hotel_name)
	c.request("album_star")
	c.request("album_frame")
	check(c.memories.framed == hotel_name, "pin hotel photo")
	pick(c, RIVER)
	check(c.memories.picture != null, "old photo still opens")
	key(c, KEY_P)
	c.free()

	c = night_home()
	act(c, "nest_open")
	check(c.draft != null, "FIXTURE nest opens")
	if c.draft:
		c.request("nest_photos")
		cycle_pair(c, 0, hotel_name)
		cycle_pair(c, 1, RIVER)
		check(c.draft.pair[0] == hotel_name and c.draft.pair[1] == RIVER, "double frame takes hotel and old photo")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
		check(c.nest.complete() and c.life.coins == 130 and c.shift.money == 18, "framing keeps wallets")
		key(c, KEY_F2)
	c.free()
	c = bedside()
	key(c, KEY_F3)
	tick(c, 3)
	check(c.nest.pair == [hotel_name, RIVER] and c.life.coins == 130 and c.shift.money == 18, "F3 keeps frame and wallets")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("hotel-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	fare_and_switch()
	room_checkpoints(false, 0)
	room_checkpoints(true, 1)
	corrupt_hotel()
	saturday_sunday()
	sunday_monday()
	old_and_classic()
	await launcher_switch()
	var photo := HOTEL_SHOT
	if graphical:
		var live := await live_balcony()
		if live != "":
			photo = live
		await click_route()
	album_and_frame(photo)

	print("HOTEL WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
