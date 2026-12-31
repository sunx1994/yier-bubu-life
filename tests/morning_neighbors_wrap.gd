extends "res://tests/morning_sunday.gd"
## U wrap checks. Isolated checkpoint and album only. FIXTURE marks prepared photos.
## Headless by default. With a window, stills stay in the temp folder.

var shots := ""
var graphical := false
const RIVER := "river-2026-04-01T18-29-01-17.png"
const LAKE := "lake-2026-12-29T12-25-15-133-d6-m470.png"
const PORTRAIT := "neighbors-2026-12-29T12-27-17-135-d6-m470.png"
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
	check(c.life.day == 6 and c.on_date() and c.life.place == "street", "Saturday pair street")
	check(c.can_neighbors(), "Saturday neighbors ready")
	return c

func weekday_pair():
	var c = isolated()
	for id in ["wake_pair", "wash", "out", "leave_pair"]:
		act(c, id)
	check(c.life.day == 1 and c.life.place == "street" and c.breakfast.accompanied, "weekday pair street")
	return c

func weekday_solo():
	var c = isolated()
	for id in ["wake_pair", "wash", "out", "leave_alone"]:
		act(c, id)
	check(c.life.place == "street" and not c.breakfast.accompanied, "weekday solo street")
	return c

func date_state(c) -> Array:
	return [c.life.coins, c.shift.money, c.life.minutes, c.life.place, c.on_date(),
		c.life.position, c.life.needs.duplicate(), c.breakfast.needs.duplicate()]

func blocked_entry(c, why: String) -> void:
	key(c, KEY_U)
	c.request("neighbors_open")
	tick(c, 3)
	check(not c.neighbors and c.life.panel != "neighbors", why)

func enter_market(c) -> void:
	key(c, KEY_U)
	tick(c, 4)
	check(c.neighbors != null and c.life.panel == "neighbors" and c.neighbors.people.size() == 3, "U opens market")

func leave_market(c, before: Dictionary, stamp: Array, why: String) -> void:
	key(c, KEY_K)
	tick(c, 2)
	check(not c.park_visit and c.life.panel == "", why + " K returns")
	var now: Dictionary = c.slot.snapshot(c)
	now.game.souvenirs.erase("neighbors")
	var old: Dictionary = before.duplicate(true)
	old.game.souvenirs.erase("neighbors")
	check(now == old and date_state(c) == stamp, why + " keeps wallets, time, place and route")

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

func entries() -> void:
	var home = isolated()
	act(home, "wake_pair")
	key(home, KEY_U)
	tick(home, 8)
	check(home.neighbors == null and home.life.panel != "neighbors", "home U is not the market")
	tick(home, 400)
	check(home.draft != null or home.life.panel == "nest" or home.phase == home.Phase.WALK, "home U still opens furnishing")
	home.free()

	var pair = saturday_pair()
	var before: Dictionary = pair.slot.snapshot(pair)
	var stamp: Array = date_state(pair)
	enter_market(pair)
	check(pair.neighbors.pair and pair.neighbors.actors[1].visible, "pair visit shows both bears")
	leave_market(pair, before, stamp, "Saturday pair")
	if venue(pair, "sat_go", "mall", 1):
		check(pair.life.place == "mall" and pair.on_date(), "Saturday mall route after market")
	pair.free()

	var solo = weekday_solo()
	check(solo.can_neighbors(), "solo sidewalk can visit")
	enter_market(solo)
	check(solo.neighbors != null and not solo.neighbors.pair and not solo.neighbors.actors[1].visible, "solo visit hides Bubu")
	key(solo, KEY_G)
	check(solo.neighbors != null, "solo cannot bypass into pair park")
	key(solo, KEY_K)
	check(solo.life.place == "street" and solo.life.coins == 50, "solo leave keeps wallet")
	solo.free()

	var work = weekday_pair()
	check(work.can_neighbors(), "weekday pair can visit")
	enter_market(work)
	check(work.neighbors.pair, "weekday pair visit")
	key(work, KEY_K)
	work.free()

func blocked_cases() -> void:
	var cross = saturday_pair()
	# FIXTURE: testing locks street walking, so place both bears on the roadway.
	var feet: Vector2 = cross.life.position
	feet.y = 418
	cross.life.position = feet
	var pal: Vector2 = cross.store.pal.feet
	pal.y = 418
	cross.store.pal.feet = pal
	check(cross.Traffic.in_road(cross.life.position.y) and not cross.can_neighbors(), "crossing hides neighbors")
	blocked_entry(cross, "crossing cannot enter market")
	cross.free()

	var rush = saturday_pair()
	rush.request("sat_go")
	tick(rush, 8)
	check(rush.has_route or rush.walking, "rush started")
	check(not rush.can_neighbors(), "rush hides neighbors")
	blocked_entry(rush, "rushing cannot enter market")
	rush.free()

	var ride = weekday_pair()
	check(ride.offer_ride(), "weekday pair can board")
	ride.request("ride_start")
	tick(ride, 8)
	check(ride.ride != null and not ride.can_neighbors(), "riding hides neighbors")
	blocked_entry(ride, "riding cannot enter market")
	ride.free()

	var phone = saturday_pair()
	key(phone, KEY_P)
	check(phone.phone.page != "" and not phone.can_neighbors(), "phone hides neighbors")
	blocked_entry(phone, "phone cannot enter market")
	key(phone, KEY_P)
	check(phone.phone.page == "" and phone.can_neighbors(), "phone close restores entry")
	phone.free()

	var pause = saturday_pair()
	key(pause, KEY_ESCAPE)
	check(pause.paused and not pause.can_neighbors(), "pause hides neighbors")
	blocked_entry(pause, "pause cannot enter market")
	key(pause, KEY_ESCAPE)
	check(not pause.paused and pause.can_neighbors(), "unpause restores entry")
	pause.free()

	var order = weekday_pair()
	# FIXTURE: keep the pair on the sidewalk while Bubu holds a delivery.
	order.shift.active = true
	order.shift.order = "pickup"
	check(not order.can_neighbors(), "pickup hides neighbors")
	blocked_entry(order, "pickup cannot enter market")
	order.shift.order = "deliver"
	check(not order.can_neighbors(), "deliver hides neighbors")
	blocked_entry(order, "deliver cannot enter market")
	order.free()

func help_route(c) -> void:
	var s = c.neighbors
	key(c, KEY_1)
	tick(c, 6)
	key(c, KEY_E)
	check(s.asking, "E starts chat")
	key(c, KEY_F)
	check(s.book.entry(0).days == 1 and s.book.entry(0).taste == 1, "F answers florist")
	key(c, KEY_2)
	tick(c, 6)
	key(c, KEY_E)
	key(c, KEY_E)
	check(s.book.entry(1).days == 1 and s.book.entry(1).taste == 0, "E answers courier")
	key(c, KEY_3)
	tick(c, 6)
	key(c, KEY_E)
	key(c, KEY_F)
	check(s.book.entry(2).days == 1 and s.book.entry(2).taste == 1, "F answers baker")
	key(c, KEY_1)
	key(c, KEY_E)
	key(c, KEY_E)
	check(s.book.entry(0).days == 1, "same-day repeat does not add a day")
	key(c, KEY_1)
	key(c, KEY_H)
	check(s.book.step == 1, "1 H starts bell errand")
	key(c, KEY_2)
	tick(c, 92)
	key(c, KEY_H)
	tick(c, 36)
	check(s.book.step == 2, "2 H picks up bell")
	key(c, KEY_1)
	key(c, KEY_H)
	tick(c, 120)
	check(s.book.step == 3, "1 H returns bell")
	key(c, KEY_3)
	key(c, KEY_H)
	tick(c, 120)
	check(s.book.step == 4, "3 H delivers flowers")
	key(c, KEY_J)
	check(s.journal, "J opens journal")
	key(c, KEY_J)
	check(not s.journal, "J closes journal")
	key(c, KEY_4)
	tick(c, 20)
	check(s.selected == 3, "4 opens group photo")
	key(c, KEY_C)
	tick(c, 2)
	check(s.photo_kind == "neighbors", "C stays on neighbors photo")

func visit_and_save() -> void:
	var c = saturday_pair()
	var before: Dictionary = c.slot.snapshot(c)
	var stamp: Array = date_state(c)
	enter_market(c)
	key(c, KEY_1)
	tick(c, 6)
	key(c, KEY_E)
	check(c.neighbors.asking and not c.life.souvenirs.has("neighbors"), "interrupt before answer writes nothing")
	leave_market(c, before, stamp, "mid chat")
	enter_market(c)
	help_route(c)
	leave_market(c, before, stamp, "full visit")
	check(c.life.souvenirs.get("neighbors", {}).get("step") == 4, "errand saved on life")
	check(c.life.coins == stamp[0] and c.shift.money == stamp[1], "visit keeps both wallets")
	c.request("guide")
	tick(c, 1450)
	check(c.life.place == "night", "original route home")
	key(c, KEY_F2)
	check(c.slot.exists(), "F2 after market")
	var saved_neighbors = c.life.souvenirs.neighbors.duplicate(true)
	var coins: int = c.life.coins
	var money: int = c.shift.money
	c.free()

	c = isolated()
	key(c, KEY_F3)
	tick(c, 3)
	check(c.life.place == "night" and c.life.souvenirs.get("neighbors") == saved_neighbors, "F3 keeps neighbors")
	check(c.life.coins == coins and c.shift.money == money, "F3 reasserts both wallets")
	for id in ["night_bed", "night_tuck", "next", "wake_pair", "sun_yes", "wash", "out", "leave_pair"]:
		act(c, id)
	check(c.life.day == 7 and c.can_neighbors(), "Sunday street after reload")
	enter_market(c)
	key(c, KEY_1)
	tick(c, 6)
	check(c.neighbors.book.has_gift(0) and c.neighbors.token != null, "Sunday gift remembers Saturday")
	key(c, KEY_E)
	check(not c.neighbors.book.has_gift(0), "one gift per day")
	tick(c, 185)
	key(c, KEY_E)
	key(c, KEY_E)
	check(c.neighbors.book.entry(0).days == 2 and c.neighbors.book.step == 4, "next day adds one meeting")
	key(c, KEY_K)
	check(c.life.coins == coins and c.shift.money == money, "Sunday visit keeps wallets")
	c.free()

func put_photo(name: String, color: Color) -> void:
	var fixture := Image.create(1280, 720, false, Image.FORMAT_RGB8)
	fixture.fill(color)
	for face in [Vector2(520, 300), Vector2(760, 300)]:
		for y in range(int(face.y) - 70, int(face.y) + 70):
			for x in range(int(face.x) - 70, int(face.x) + 70):
				if Vector2(x, y).distance_to(face) <= 68:
					fixture.set_pixel(x, y, Color("f3d2b0") if face.x < 640 else Color("c9844a"))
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

func album_and_frame() -> void:
	var album = preload("res://scripts/morning/memory/album.gd").new()
	check(album._valid(PORTRAIT) and album.location(PORTRAIT) == "松果街坊", "neighbors prefix is managed")
	check(Catalogue.location(PORTRAIT) == "松果街坊   ·   第 6 天", "neighbors double-frame label")

	var c = saturday_pair()
	put_photo(RIVER, Color("7aa0b8"))
	put_photo(LAKE, Color("6aa7c9"))
	put_photo(PORTRAIT, Color("e7b07a"))
	var damaged := FileAccess.open(folder.path_join("neighbors-9999.png"), FileAccess.WRITE)
	damaged.store_string("not a photograph")
	damaged.close()
	open_album(c)
	check(c.memories.names.size() == 3 and PORTRAIT in c.memories.names, "damaged neighbors file skipped")
	check(RIVER in c.memories.names and LAKE in c.memories.names, "old photos remain")
	pick(c, PORTRAIT)
	c.request("album_star")
	c.request("album_frame")
	check(PORTRAIT in c.memories.stars and c.memories.framed == PORTRAIT, "favorite and pin neighbors")
	pick(c, RIVER)
	check(c.memories.picture != null, "old photo still opens")
	c.request("album_star")
	key(c, KEY_P)
	c.free()

	c = isolated()
	c.memories.restore(folder)
	c.memories.browse(folder)
	check(c.memories.framed == PORTRAIT and RIVER in c.memories.stars, "reload keeps mixed favorites")
	c.free()

	c = night_home()
	act(c, "nest_open")
	check(c.draft != null, "FIXTURE nest opens at night")
	if c.draft:
		c.request("nest_photos")
		cycle_pair(c, 0, PORTRAIT)
		cycle_pair(c, 1, RIVER)
		check(c.draft.pair[0] == PORTRAIT and c.draft.pair[1] == RIVER, "load neighbors and old photo")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
		check(c.nest.pair == [PORTRAIT, RIVER] and c.nest.complete(), "double frame saved")
		check(c.life.coins == 130 and c.shift.money == 18, "framing keeps both wallets")
		key(c, KEY_F2)
	c.free()

	c = isolated()
	key(c, KEY_F3)
	tick(c, 3)
	check(c.nest.pair == [PORTRAIT, RIVER] and c.life.coins == 130 and c.shift.money == 18, "F3 keeps frame and wallets")
	c.free()

func click_route() -> void:
	var c = saturday_pair()
	c.set_process(true)
	await shot(c, "street_1120")
	check(await tap(c, "neighbors_open"), "click 拜访街坊")
	tick(c, 4)
	await shot(c, "market_1120")
	check(c.neighbors != null, "click opens market")
	if c.neighbors:
		check(await tap(c, "neighbors_rabbit"), "click 棉棉")
		tick(c, 8)
		check(await tap(c, "neighbors_talk"), "click 聊一聊")
		await shot(c, "ask_1120")
		check(await tap(c, "neighbors_other"), "click F answer")
		check(await tap(c, "neighbors_help"), "click 1 H")
		check(await tap(c, "neighbors_cat"), "click 阿橘")
		tick(c, 92)
		check(await tap(c, "neighbors_help"), "click 2 H")
		tick(c, 36)
		check(await tap(c, "neighbors_book"), "click 手账")
		await shot(c, "journal_1120")
		check(await tap(c, "neighbors_book"), "click close journal")
		check(await tap(c, "neighbors_rabbit"), "click 棉棉 again")
		tick(c, 8)
		check(await tap(c, "neighbors_help"), "click return bell")
		tick(c, 120)
		check(await tap(c, "neighbors_dog"), "click 麦吉")
		tick(c, 8)
		check(await tap(c, "neighbors_help"), "click deliver flowers")
		tick(c, 120)
		check(await tap(c, "neighbors_group"), "click 4 group")
		tick(c, 20)
		await shot(c, "group_1120")
		check(await tap(c, "neighbors_photo"), "click C photo")
		check(await tap(c, "neighbors_back"), "click K leave")
		check(c.neighbors == null and c.life.place == "street", "click route returns to street")
	open_album(c)
	pick(c, PORTRAIT)
	await shot(c, "album_1120")
	key(c, KEY_P)
	c.free()

	c = weekday_solo()
	c.set_process(true)
	await shot(c, "solo_street_1120")
	check(await tap(c, "neighbors_open"), "solo click opens market")
	tick(c, 4)
	await shot(c, "solo_market_1120")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("neighbors-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	entries()
	blocked_cases()
	visit_and_save()
	album_and_frame()
	if graphical:
		await click_route()

	print("NEIGHBORS WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
