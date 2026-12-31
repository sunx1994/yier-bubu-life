extends "res://tests/morning_beach.gd"
## W2 wrap checks. Isolated checkpoint and album only.
## Headless by default. Windowed stills stay outside the project.

var shots := ""
var graphical := false
const RIVER := "river-2026-04-01T18-29-01-17.png"
const BEACH_SHOT := "beach-2026-12-30T10-42-10-128-d7-m550.png"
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
	for i in 1400:
		if c.express and c.excursion and c.excursion.phase == phase:
			return true
		tick(c, 1)
	check(false, "missing phase %s from %s" % [phase, str([c.life.panel, c.note])])
	return false

func wait_street(c) -> bool:
	for i in 1400:
		if not c.excursion and not c.express and c.life.panel == "":
			tick(c, 4)
			return true
		tick(c, 1)
	check(false, "return street timeout")
	return false

func wait_sand(c) -> bool:
	for i in 400:
		var d = c.express.beach if c.express else null
		if d and not d.moving and d.act == "":
			return true
		tick(c, 1)
	check(false, "beach action did not settle")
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
	if not wait_metro(c):
		return false
	c.request("rail" + str(stop))
	for i in 900:
		if c.life.place == "street" and c.life.panel == "" and c.animation == "" and c.life.position == c.City.GATES[stop]:
			return true
		tick(c, 1)
	check(false, "original metro ride timeout")
	return false

func pair_metro_plaza(c) -> bool:
	var coins: int = c.life.coins
	var other: int = c.shift.money
	trip(c, true, 5)
	if failures:
		return false
	check(c.at_terminal() and c.life.coins == coins - 3 and c.shift.money == other, "pair metro to plaza costs 3")
	return c.at_terminal()

func ride_to_shore(c) -> bool:
	key(c, KEY_Y)
	if not wait_phase(c, "hall"):
		return false
	for code in [KEY_E, KEY_2, KEY_E, KEY_E]:
		key(c, code)
	if not wait_phase(c, "ready"):
		return false
	key(c, KEY_E)
	if not wait_phase(c, "travel"):
		return false
	var had_slot: bool = c.slot.exists()
	var saved := FileAccess.get_file_as_bytes(path) if had_slot else PackedByteArray()
	var minutes: int = c.life.minutes
	var coins: int = c.life.coins
	key(c, KEY_P)
	key(c, KEY_F2)
	key(c, KEY_F3)
	check(c.excursion != null and c.phone.page == "", "phone blocked on train")
	check(c.slot.exists() == had_slot and (not had_slot or FileAccess.get_file_as_bytes(path) == saved), "save blocked on train")
	check(c.life.minutes == minutes and c.life.coins == coins, "train save keys do not rewind")
	key(c, KEY_E)
	if not wait_phase(c, "arrive"):
		return false
	key(c, KEY_E)
	if not wait_phase(c, "shore"):
		return false
	tick(c, 40)
	return true

func enter_beach(c) -> bool:
	key(c, KEY_B)
	tick(c, 60)
	var d = c.express.beach if c.express else null
	check(c.excursion != null and c.excursion.phase == "beach" and is_instance_valid(d), "B opens beach")
	return d != null and c.excursion.phase == "beach"

func leave_beach(c) -> void:
	key(c, KEY_K)
	tick(c, 8)
	check(c.excursion != null and c.excursion.phase == "shore", "K returns to pier")

func finish_trip(c) -> bool:
	key(c, KEY_K)
	return wait_street(c)

func go_find(c, index: int) -> bool:
	var d = c.express.beach
	d.destination = d.FINDS[index]
	d.moving = true
	return wait_sand(c)

func pick_find(c, index: int) -> void:
	var d = c.express.beach
	check(go_find(c, index) and d.spot() == "shell" and d.nearest(d.pos) == index, "arrive find " + str(index))
	var before: int = d.found.count(true)
	key(c, KEY_E)
	key(c, KEY_E)
	check(wait_sand(c) and d.found.count(true) == before + 1 and d.found[index], "one reverse find")

func picnic_then_shells(c) -> void:
	var d = c.express.beach
	key(c, KEY_4)
	check(wait_sand(c) and d.spot() == "picnic", "picnic first")
	key(c, KEY_E)
	tick(c, 20)
	check(d.act == "picnic", "bite started")
	key(c, KEY_K)
	check(c.excursion.phase == "shore", "K during a bite returns to pier")
	check(enter_beach(c), "B returns to the same beach")
	check(wait_sand(c), "reentered beach settles")
	d = c.express.beach
	check(d.bites == 1 and d.plates[0].visible, "picnic progress kept")
	pick_find(c, 2)
	pick_find(c, 1)
	pick_find(c, 0)
	check(d.found.count(true) == 3, "reverse shells complete")

func castle_and_waves(c) -> void:
	var d = c.express.beach
	key(c, KEY_2)
	check(wait_sand(c) and d.spot() == "castle", "walk to castle")
	for i in 3:
		key(c, KEY_E)
		key(c, KEY_E)
		check(wait_sand(c) and d.level == i + 1, "castle stage " + str(i + 1))
	key(c, KEY_K)
	check(c.excursion.phase == "shore", "leave after castle")
	check(enter_beach(c), "reenter after castle")
	d = c.express.beach
	check(d.level == 3 and d.found.count(true) == 3, "same trip keeps shells and castle")
	key(c, KEY_3)
	check(wait_sand(c) and d.spot() == "splash", "walk to surf")
	for i in 200:
		if d.crest < -1.81:
			break
		tick(c, 1)
	key(c, KEY_E)
	check(wait_sand(c) and not d.high and d.jumps == 1 and d.wins == 0, "early jump misses high tide")
	for i in 200:
		if d.crest > -1.72:
			break
		tick(c, 1)
	key(c, KEY_E)
	check(wait_sand(c) and d.high and d.wins == 1 and d.jumps == 2, "timed jump catches high tide")

func walk_mix(c) -> void:
	var d = c.express.beach
	var start: Vector2 = d.pos
	d.point(c.express.camera, Vector2(381, 482))
	check(wait_sand(c) and d.pos != start, "click ground walks")
	var after_click: Vector2 = d.pos
	c.testing = false
	var left := InputEventKey.new()
	left.keycode = KEY_LEFT
	left.pressed = true
	root.push_input(left, true)
	Input.parse_input_event(left.duplicate())
	Input.flush_buffered_events()
	tick(c, 36)
	var release := InputEventKey.new()
	release.keycode = KEY_LEFT
	release.pressed = false
	root.push_input(release, true)
	Input.parse_input_event(release.duplicate())
	Input.flush_buffered_events()
	tick(c, 4)
	check(d.pos != after_click, "arrow keys walk after a click")
	d.point(c.express.camera, Vector2(520, 430))
	check(wait_sand(c), "click ground after arrows")
	c.testing = true
	key(c, KEY_H)
	key(c, KEY_V)
	tick(c, 40)
	check(d.grip == 0. and d.zoom > .99, "H releases, V zooms")
	var had_slot: bool = c.slot.exists()
	var saved := FileAccess.get_file_as_bytes(path) if had_slot else PackedByteArray()
	key(c, KEY_P)
	key(c, KEY_F2)
	key(c, KEY_F3)
	check(c.phone.page == "" and c.excursion.phase == "beach", "phone blocked on beach")
	check(c.slot.exists() == had_slot and (not had_slot or FileAccess.get_file_as_bytes(path) == saved), "save blocked on beach")

func beach_round(c) -> Dictionary:
	var coins: int = c.life.coins
	var other: int = c.shift.money
	var start: int = c.life.minutes
	var lead: bool = c.bubu_first()
	if not ride_to_shore(c):
		return {}
	check(c.life.minutes == start + 60 and c.life.coins == coins - 20 and c.shift.money == other, "outbound 60 minutes and 20 coins")
	if not enter_beach(c):
		return {}
	picnic_then_shells(c)
	castle_and_waves(c)
	walk_mix(c)
	var coins_now: int = c.life.coins
	var minutes_now: int = c.life.minutes
	leave_beach(c)
	check(enter_beach(c), "repeat beach entry")
	leave_beach(c)
	check(c.life.coins == coins_now and c.life.minutes == minutes_now and c.shift.money == other, "repeat entry charges nothing")
	if not finish_trip(c):
		return {}
	check(c.life.minutes == start + 120 and c.life.coins == coins - 20 and c.shift.money == other, "return included, Bubu wallet unchanged")
	check(c.life.position == c.City.GATES[5] and c.on_date() and c.bubu_first() == lead, "back at plaza with same leader")
	return {"coins": coins, "start": start, "other": other}

func beach_barriers() -> void:
	var week = weekday_pair()
	week.life.position = week.City.GATES[5]
	week.sync_camera()
	key(week, KEY_Y)
	key(week, KEY_B)
	week.request("rail_beach")
	tick(week, 4)
	check(not week.excursion and week.life.panel != "rail", "weekday cannot enter beach trip")
	week.free()

	var solo = isolated()
	for id in ["sat_start", "wash", "out", "leave_alone"]:
		act(solo, id)
	solo.life.position = solo.City.GATES[5]
	solo.sync_camera()
	key(solo, KEY_Y)
	key(solo, KEY_B)
	tick(solo, 4)
	check(not solo.on_date() and not solo.excursion, "solo cannot enter beach trip")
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
	key(classic, KEY_B)
	tick(classic, 4)
	check(classic.life.panel != "rail" and classic.life.place == "street", "classic 2D cannot enter beach trip")
	classic.free()

	var old = saturday_pair()
	if metro_to(old, 5):
		key(old, KEY_B)
		old.request("rail_beach")
		tick(old, 4)
		check(not old.excursion and old.life.panel != "rail", "old metro plaza B does not open beach")
		key(old, KEY_Y)
		check(wait_phase(old, "hall"), "old metro still opens station")
		if old.excursion:
			key(old, KEY_K)
	old.free()

func sunday_lead_and_last() -> void:
	var sun = sunday_pair()
	key(sun, KEY_TAB)
	check(sun.bubu_first(), "Sunday Bubu leads")
	if pair_metro_plaza(sun):
		var info: Dictionary = beach_round(sun)
		check(not info.is_empty() and sun.cafe_invited() and sun.bubu_first(), "Sunday beach keeps cafe invite and leader")
	sun.free()

	var last = saturday_pair()
	if pair_metro_plaza(last):
		last.life.minutes = 990
		check(ride_to_shore(last), "16:30 last train still reaches shore")
		if last.excursion:
			check(enter_beach(last), "last train can still walk the beach")
			leave_beach(last)
			finish_trip(last)
	last.free()

func two_trips() -> void:
	var c = saturday_pair()
	if not pair_metro_plaza(c):
		c.free()
		return
	var first: Dictionary = beach_round(c)
	if first.is_empty():
		c.free()
		return
	var coins: int = c.life.coins
	var other: int = c.shift.money
	var start: int = c.life.minutes
	if ride_to_shore(c) and enter_beach(c):
		var d = c.express.beach
		check(d.found.count(true) == 0 and d.level == 0 and d.bites == 0, "next trip resets beach finds")
		check(c.life.coins == coins - 20 and c.shift.money == other, "second trip charges another 20")
		check(c.life.minutes == start + 60, "second outbound another 60 minutes")
		leave_beach(c)
		finish_trip(c)
		check(c.life.coins == coins - 20 and c.life.minutes == start + 120, "second return included")
	c.free()

func home_save() -> void:
	var c = sunday_pair()
	if not pair_metro_plaza(c):
		c.free()
		return
	var info: Dictionary = beach_round(c)
	if info.is_empty():
		c.free()
		return
	if venue(c, "sat_home", "night"):
		key(c, KEY_F2)
		check(c.slot.exists(), "Sunday home F2 after beach")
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

func album_and_frame(beach_name: String) -> void:
	var album = preload("res://scripts/morning/memory/album.gd").new()
	check(album._valid(beach_name) and album.location(beach_name) == "晴海沙滩", "beach prefix managed")
	check(Catalogue.location(beach_name).begins_with("晴海沙滩"), "beach double-frame label")

	var c = saturday_pair()
	if not FileAccess.file_exists(folder.path_join(RIVER)):
		put_photo(RIVER, Color("7aa0b8"))
	if not FileAccess.file_exists(folder.path_join(beach_name)):
		put_photo(beach_name, Color("e0a15a"))
	open_album(c)
	check(RIVER in c.memories.names and beach_name in c.memories.names, "mixed album lists old and beach photos")
	pick(c, beach_name)
	c.request("album_star")
	c.request("album_frame")
	check(c.memories.framed == beach_name, "pin beach photo")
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
		cycle_pair(c, 0, beach_name)
		cycle_pair(c, 1, RIVER)
		check(c.draft.pair[0] == beach_name and c.draft.pair[1] == RIVER, "double frame takes beach and old photo")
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
	check(c.nest.pair == [beach_name, RIVER] and c.life.coins == 130 and c.shift.money == 18, "F3 keeps frame and wallets")
	c.free()

func live_photo() -> String:
	var name := ""
	if not graphical:
		return name
	var c = saturday_pair()
	c.testing = false
	c.set_process(true)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	if pair_metro_plaza(c) and ride_to_shore(c) and enter_beach(c):
		tick(c, 40)
		await process_frame
		await RenderingServer.frame_post_draw
		var when: int = c.excursion.clock_minutes()
		key(c, KEY_C)
		tick(c, 3)
		for file in DirAccess.get_files_at(folder):
			if file.begins_with("beach-") and file.ends_with("-m%d.png" % when):
				name = file
		check(name != "", "live beach photo uses beach clock")
		if name != "":
			var image := Image.new()
			check(image.load(folder.path_join(name)) == OK and image.get_size() == Vector2i(1280, 720), "beach photo is 1280x720 without UI")
		leave_beach(c)
		finish_trip(c)
	c.free()
	root.size = Vector2i(1120, 630)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	return name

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

func click_ground(c, at: Vector2) -> void:
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = at
		e.pressed = pressed
		c._input(e)
	await process_frame

func click_route() -> void:
	var c = saturday_pair()
	c.set_process(true)
	if not pair_metro_plaza(c) or not ride_to_shore(c):
		c.free()
		return
	await shot(c, "shore_1120")
	check(await tap(c, "rail_beach"), "click 去沙滩")
	check(wait_phase(c, "beach"), "click opens beach")
	tick(c, 40)
	await shot(c, "beach_1120")
	check(await tap(c, "rail_picnic"), "click 去野餐")
	check(wait_sand(c), "click picnic settles")
	check(await tap(c, "rail_go"), "click 分西瓜")
	check(wait_sand(c), "click picnic action settles")
	check(await tap(c, "rail_shell"), "click 拾贝")
	check(wait_sand(c), "click shell settles")
	check(await tap(c, "rail_go"), "click 捡起来")
	check(wait_sand(c), "click find settles")
	check(await tap(c, "rail_castle"), "click 沙堡")
	check(wait_sand(c), "click castle settles")
	check(await tap(c, "rail_go"), "click castle E")
	check(wait_sand(c), "click castle action settles")
	check(await tap(c, "rail_splash"), "click 踩浪花")
	check(wait_sand(c), "click splash settles")
	await shot(c, "splash_1120")
	check(await tap(c, "rail_hand"), "click H")
	check(await tap(c, "rail_view"), "click V")
	check(await tap(c, "rail_snap"), "click C")
	await click_ground(c, Vector2(420, 460))
	check(wait_sand(c), "click ground settles")
	await shot(c, "walk_1120")
	check(await tap(c, "rail_back"), "click 回栈桥")
	check(wait_phase(c, "shore"), "click returns to pier")
	tick(c, 40)
	await shot(c, "pier_1120")
	check(await tap(c, "rail_back"), "click 乘车返程")
	check(wait_street(c), "click return")
	await shot(c, "return_1120")
	open_album(c)
	await shot(c, "album_1120")
	key(c, KEY_P)
	c.free()

	c = sunday_pair()
	c.set_process(true)
	if pair_metro_plaza(c) and ride_to_shore(c) and enter_beach(c):
		tick(c, 40)
		await shot(c, "sunday_beach_1120")
		leave_beach(c)
		finish_trip(c)
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("beach-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	beach_barriers()
	sunday_lead_and_last()
	two_trips()
	home_save()
	var photo := BEACH_SHOT
	if graphical:
		var live := await live_photo()
		if live != "":
			photo = live
		await click_route()
	album_and_frame(photo)

	print("BEACH WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
