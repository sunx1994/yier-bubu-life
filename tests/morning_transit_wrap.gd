extends "res://tests/morning_sunday.gd"
## V wrap checks. Isolated checkpoint and album only.
## Headless by default. Windowed stills stay outside the project.

var shots := ""
var graphical := false
const RIVER := "river-2026-04-01T18-29-01-17.png"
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
	check(c.life.day == 1 and c.can_transit() and c.shift.active, "weekday commute can ride")
	return c

func ride_until(c, stage: String) -> bool:
	for i in 1400:
		if c.ticket and c.ticket.phase == stage:
			return true
		tick(c, 1)
	check(false, "stage %s from %s" % [stage, str([c.life.position, c.life.panel, c.note, c.has_route])])
	return false

func wait_street(c) -> bool:
	for i in 1400:
		if not c.journey and not c.ticket and c.life.panel == "":
			tick(c, 4)
			return true
		tick(c, 1)
	check(false, "return street timeout")
	return false

func until_metro(c) -> bool:
	for i in 1400:
		if c.life.panel == "metro":
			return true
		tick(c, 1)
	check(false, "original metro timeout at " + str([c.life.position, c.life.panel, c.has_route, c.note]))
	return false

func wait_metro(c) -> bool:
	c.request("metro")
	return until_metro(c)

func blocked_trip(c, why: String) -> void:
	key(c, KEY_X)
	c.request("trip_open")
	tick(c, 2)
	check(not c.ticket and c.life.panel != "transit", why)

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

func plan_trip(c, rail: bool, to: int) -> bool:
	key(c, KEY_X)
	check(c.ticket != null and c.ticket.phase == "plan", "X opens planner")
	if not c.ticket:
		return false
	key(c, KEY_M if rail else KEY_B)
	key(c, KEY_1 + to)
	check(c.ticket.rail == rail and c.ticket.target == to, "B/M and 1-6 select route")
	return true

func finish_ride(c, skip: bool) -> bool:
	if not c.ticket or c.ticket.phase != "ready":
		check(false, "board from ready")
		return false
	key(c, KEY_E)
	key(c, KEY_E)
	check(c.ticket != null and c.ticket.phase == "board", "double E does not board twice")
	if not ride_until(c, "travel"):
		return false
	if skip:
		key(c, KEY_K)
		key(c, KEY_K)
	elif not ride_until(c, "arrive"):
		return false
	else:
		key(c, KEY_E)
		key(c, KEY_E)
	return wait_street(c)

func take_trip(c, rail: bool, to: int, skip := true) -> Dictionary:
	var start: int = c.City.nearest(c.life.position)
	var coins: int = c.life.coins
	var other: int = c.shift.money
	var lead: bool = c.bubu_first()
	var walk_from: int = c.life.minutes
	if not plan_trip(c, rail, to):
		return {}
	key(c, KEY_E)
	if not ride_until(c, "ready"):
		return {}
	var gate_time: int = c.life.minutes
	check(c.life.coins == coins, "no fare before boarding")
	check(c.life.position.distance_to(c.City.GATES[start]) < 16., "walked to origin gate")
	var record = c.ticket
	if not finish_ride(c, skip):
		return {}
	var fare := 3 if rail else 2
	var ride_min := 4 + (4 if rail else 6) * absi(to - start)
	check(c.life.position == c.City.GATES[to] and c.life.flags.get("arrived_at") == to, "alight at exact gate")
	check(c.life.coins == coins - fare and c.shift.money == other, "Yier pays once, Bubu wallet unchanged")
	check(c.life.minutes == gate_time + ride_min, "ride time excludes walking")
	check(gate_time >= walk_from, "walking time counted separately")
	record.settle(c)
	check(c.life.coins == coins - fare, "cannot settle twice")
	check(c.bubu_first() == lead and c.store.pal.who(c.life) < 0, "leader unchanged")
	return {"fare": fare, "ride": ride_min, "walk": gate_time - walk_from, "from": start, "to": to}

func barriers() -> void:
	var solo = isolated()
	for id in ["wake_pair", "wash", "out", "leave_alone"]:
		act(solo, id)
	check(solo.life.place == "street" and not solo.can_transit(), "solo cannot pair-ride")
	blocked_trip(solo, "solo X blocked")
	check(wait_metro(solo), "original metro still available for solo")
	key(solo, KEY_ESCAPE)
	tick(solo, 4)
	check(solo.life.panel == "" and not solo.ticket, "solo metro closes without pair planner")
	solo.free()

	var c = saturday_pair()
	var start: Dictionary = c.slot.snapshot(c)
	blocked_trip_cases(c, start)
	key(c, KEY_M)
	check(c.life.panel == "atlas" and not c.ticket, "street M still opens the original map")
	key(c, KEY_ESCAPE)
	tick(c, 2)
	check(wait_metro(c), "original 乘地铁 still reachable for the pair")
	check(not c.ticket and c.life.panel == "metro", "pair planner stays closed for original metro")
	key(c, KEY_ESCAPE)
	tick(c, 4)
	check(c.can_transit(), "closing original metro restores pair entry")
	c.free()

	var ride = weekday_pair()
	check(ride.offer_ride(), "weekday pair can board scooter")
	ride.request("ride_start")
	tick(ride, 8)
	check(ride.ride != null and not ride.can_transit(), "riding hides pair transit")
	blocked_trip(ride, "riding X blocked")
	ride.free()

	var order = weekday_pair()
	# FIXTURE: keep the pair on the sidewalk while a delivery is open.
	order.shift.order = "deliver"
	check(not order.can_transit(), "delivery hides pair transit")
	blocked_trip(order, "order X blocked")
	order.free()

func blocked_trip_cases(c, start: Dictionary) -> void:
	key(c, KEY_P)
	check(c.phone.page != "" and not c.can_transit(), "phone hides pair transit")
	blocked_trip(c, "phone X blocked")
	key(c, KEY_P)
	key(c, KEY_ESCAPE)
	check(c.paused and not c.can_transit(), "pause hides pair transit")
	blocked_trip(c, "pause X blocked")
	key(c, KEY_ESCAPE)
	var feet: Vector2 = c.life.position
	feet.y = 418
	c.life.position = feet
	var pal: Vector2 = c.store.pal.feet
	pal.y = 418
	c.store.pal.feet = pal
	check(c.Traffic.in_road(c.life.position.y) and not c.can_transit(), "crossing hides pair transit")
	blocked_trip(c, "crossing X blocked")
	c.life.position = start.game.position
	c.life.flags.scooter = true
	check(not c.can_transit(), "rented scooter hides pair transit")
	blocked_trip(c, "scooter X blocked")
	c.life.flags.erase("scooter")
	c.life.flags.partner = 1
	check(not c.can_transit(), "colleague hides pair transit")
	blocked_trip(c, "colleague X blocked")
	c.life.flags.erase("partner")
	c.request("sat_go")
	tick(c, 8)
	check((c.has_route or c.walking) and not c.can_transit(), "rush hides pair transit")
	blocked_trip(c, "rush X blocked")
	c.stop_route()
	tick(c, 20)
	c.life.position = start.game.position
	c.sync_camera()
	check(c.can_transit(), "barriers restore sidewalk entry")

func planner_edges() -> void:
	var c = saturday_pair()
	var start: Dictionary = c.slot.snapshot(c)
	key(c, KEY_X)
	check(c.ticket != null, "planner open")
	if c.ticket:
		var origin: int = c.ticket.origin
		c.request("trip_to" + str(origin))
		check(c.ticket.target != origin, "cannot pick same station")
		var wallet: int = c.life.coins
		c.life.coins = 1
		key(c, KEY_E)
		check(c.ticket.phase == "plan" and c.life.coins == 1, "insufficient funds stay in planner")
		key(c, KEY_ESCAPE)
		c.life.coins = wallet
		check(c.slot.snapshot(c) == start, "cancel planner unchanged")
		key(c, KEY_X)
		key(c, KEY_E)
		if ride_until(c, "ready"):
			var before: Dictionary = c.slot.snapshot(c)
			before.game.panel = ""
			key(c, KEY_F2)
			key(c, KEY_F3)
			key(c, KEY_F1)
			key(c, KEY_F4)
			check(c.ticket != null and c.ticket.phase == "ready", "F1/F4/F2/F3 ignored at gate")
			key(c, KEY_K)
			check(not c.ticket and c.slot.snapshot(c) == before, "K cancel before board, no fare")
	c.free()

func routes() -> void:
	var sat = saturday_pair()
	var first: Dictionary = take_trip(sat, false, 3, false)
	check(not first.is_empty() and sat.can_swing(), "Saturday bus then park still open")
	var second: Dictionary = take_trip(sat, true, 5, true)
	check(not second.is_empty() and sat.on_date(), "Saturday metro transfer keeps date")
	var back: Dictionary = take_trip(sat, true, 0, true)
	check(not back.is_empty() and sat.life.position == sat.City.GATES[0], "metro 6 to 1")
	var across: Dictionary = take_trip(sat, false, 5, true)
	check(not across.is_empty() and sat.life.position == sat.City.GATES[5], "bus 1 to 6")
	if venue(sat, "sat_go", "mall", 1):
		check(sat.life.place == "mall" and sat.on_date(), "Saturday mall after rides")
	sat.free()

	var sun = sunday_pair()
	var ride: Dictionary = take_trip(sun, false, 4, true)
	check(not ride.is_empty() and sun.cafe_invited() and sun.on_date(), "Sunday ride keeps cafe invite")
	sun.free()

	var lead = saturday_pair()
	key(lead, KEY_TAB)
	check(lead.bubu_first(), "Bubu leads")
	var led: Dictionary = take_trip(lead, true, 4, true)
	check(not led.is_empty() and lead.bubu_first(), "Bubu still leads after ride")
	lead.free()

	var work = weekday_pair()
	var commute: Dictionary = take_trip(work, true, 1, true)
	check(not commute.is_empty() and work.shift.active and work.breakfast.accompanied, "weekday ride still commuting")
	if commute:
		act(work, "guide")
		check(work.life.place == "lobby", "2D office reachable after ride")
	work.free()

func after_work() -> void:
	var c = isolated()
	for id in ["wake_pair", "wash", "out", "leave_pair", "guide", "lift", "work", "pair_switch",
			"pair_order", "pair_pick", "pair_drop", "pair_meet", "pair_switch",
			"meeting", "lunch", "work", "director", "team", "work", "leave"]:
		act(c, id)
	check(c.life.place == "street" and c.shift.meet == "met" and c.breakfast.accompanied, "after-work meetup on street")
	for i in 120:
		if c.can_transit():
			break
		tick(c, 1)
	check(c.can_transit(), "after-work pair can ride")
	if c.can_transit():
		var coins: int = c.life.coins
		var other: int = c.shift.money
		var trip: Dictionary = take_trip(c, false, 2, true)
		check(not trip.is_empty() and c.life.coins == coins - 2 and c.shift.money == other, "after-work bus fare")
		check(c.shift.meet == "met" and c.breakfast.accompanied, "meetup survives the ride")
	c.free()

func cabin_and_save() -> void:
	var c = weekday_pair()
	if not plan_trip(c, false, 1):
		c.free()
		return
	key(c, KEY_E)
	if not ride_until(c, "ready"):
		c.free()
		return
	key(c, KEY_E)
	if not ride_until(c, "travel"):
		c.free()
		return
	var coins: int = c.life.coins
	var clock: int = c.ticket.clock_minutes()
	key(c, KEY_H)
	key(c, KEY_V)
	tick(c, 62)
	check(c.journey != null and c.journey.grip > .95 and not c.ticket.wide, "H holds hands, V switches view")
	check(c.ticket.clock_minutes() >= clock and c.life.coins == coins, "cabin clock advances, no early fare")
	key(c, KEY_C)
	tick(c, 2)
	check(DirAccess.get_files_at(folder).is_empty() or not _has_prefix("bus-"), "testing mode writes no cabin photo")
	key(c, KEY_F1)
	key(c, KEY_F4)
	key(c, KEY_F2)
	key(c, KEY_F3)
	check(c.ticket != null and c.journey != null, "F1/F4/F2/F3 ignored mid-ride")
	check(not c.slot.exists(), "cannot checkpoint mid-ride")
	key(c, KEY_K)
	check(wait_street(c), "K skip arrives")
	check(c.life.coins == coins - 2, "skip still charges once")
	key(c, KEY_F2)
	check(c.slot.exists(), "weekday sidewalk F2 after ride")
	var saved_pos: Vector2 = c.life.position
	var saved_coins: int = c.life.coins
	var saved_other: int = c.shift.money
	c.free()
	c = isolated()
	key(c, KEY_F3)
	tick(c, 3)
	check(c.life.place == "street" and c.life.position == saved_pos, "F3 restores alighting stop")
	check(c.life.coins == saved_coins and c.shift.money == saved_other, "F3 reasserts both wallets")
	c.free()

func _has_prefix(prefix: String) -> bool:
	for name in DirAccess.get_files_at(folder):
		if name.begins_with(prefix):
			return true
	return false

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

func album_and_frame(bus_name: String, metro_name: String) -> void:
	var album = preload("res://scripts/morning/memory/album.gd").new()
	check(album._valid(bus_name) and album.location(bus_name) == "松果巴士", "bus prefix managed")
	check(album._valid(metro_name) and album.location(metro_name) == "地铁一号线", "metro prefix managed")
	check(Catalogue.location(bus_name).begins_with("松果巴士"), "bus double-frame label")

	var c = saturday_pair()
	if not FileAccess.file_exists(folder.path_join(RIVER)):
		put_photo(RIVER, Color("7aa0b8"))
	if not FileAccess.file_exists(folder.path_join(bus_name)):
		put_photo(bus_name, Color("e0a15a"))
	if not FileAccess.file_exists(folder.path_join(metro_name)):
		put_photo(metro_name, Color("6aa7c9"))
	open_album(c)
	check(RIVER in c.memories.names and bus_name in c.memories.names and metro_name in c.memories.names, "mixed album lists old and cabin photos")
	pick(c, bus_name)
	c.request("album_star")
	c.request("album_frame")
	check(c.memories.framed == bus_name, "pin bus photo")
	pick(c, metro_name)
	c.request("album_star")
	c.request("album_frame")
	check(c.memories.framed == metro_name, "replace with metro photo")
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
		cycle_pair(c, 0, metro_name)
		cycle_pair(c, 1, RIVER)
		check(c.draft.pair[0] == metro_name and c.draft.pair[1] == RIVER, "double frame takes metro and old photo")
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
	check(c.nest.pair == [metro_name, RIVER] and c.life.coins == 130 and c.shift.money == 18, "F3 keeps frame and wallets")
	c.free()

func live_photo() -> Array:
	var names := ["", ""]
	if not graphical:
		return names
	var c = saturday_pair()
	c.testing = false
	c.set_process(true)
	if plan_trip(c, false, 3):
		key(c, KEY_E)
		if ride_until(c, "ready"):
			key(c, KEY_E)
			if ride_until(c, "travel"):
				await process_frame
				await RenderingServer.frame_post_draw
				var when: int = c.ticket.clock_minutes()
				key(c, KEY_C)
				tick(c, 3)
				for name in DirAccess.get_files_at(folder):
					if name.begins_with("bus-") and name.ends_with("-m%d.png" % when):
						names[0] = name
				check(names[0] != "", "live bus photo uses cabin clock")
				key(c, KEY_K)
				wait_street(c)
	if plan_trip(c, true, 5):
		key(c, KEY_E)
		if ride_until(c, "ready"):
			key(c, KEY_E)
			if ride_until(c, "travel"):
				await process_frame
				await RenderingServer.frame_post_draw
				var when: int = c.ticket.clock_minutes()
				key(c, KEY_C)
				tick(c, 3)
				for name in DirAccess.get_files_at(folder):
					if name.begins_with("metro-") and name.ends_with("-m%d.png" % when):
						names[1] = name
				check(names[1] != "", "live metro photo uses cabin clock")
				key(c, KEY_K)
				wait_street(c)
	c.free()
	return names

func click_route() -> void:
	var c = saturday_pair()
	c.set_process(true)
	await shot(c, "street_1120")
	check(await tap(c, "trip_open"), "click 一起乘车")
	await shot(c, "planner_1120")
	check(await tap(c, "trip_bus"), "click bus")
	check(await tap(c, "trip_to3"), "click station 4")
	check(await tap(c, "trip_go"), "click go to stop")
	check(ride_until(c, "ready"), "clicked route reaches gate")
	await shot(c, "stop_1120")
	check(await tap(c, "trip_go"), "click board")
	check(ride_until(c, "travel"), "clicked board reaches cabin")
	tick(c, 40)
	await shot(c, "cabin_1120")
	check(await tap(c, "trip_hand"), "click H")
	check(await tap(c, "trip_view"), "click V")
	check(await tap(c, "trip_snap"), "click C")
	check(await tap(c, "trip_back"), "click skip")
	check(wait_street(c), "click skip returns")
	tick(c, 30)
	await shot(c, "arrive_1120")
	check(await tap(c, "metro"), "click original 乘地铁")
	check(until_metro(c), "clicked original metro still opens")
	await shot(c, "metro_1120")
	key(c, KEY_ESCAPE)
	tick(c, 4)
	open_album(c)
	await shot(c, "album_1120")
	key(c, KEY_P)
	c.free()

	c = sunday_pair()
	c.set_process(true)
	await shot(c, "sunday_street_1120")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("transit-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	barriers()
	planner_edges()
	routes()
	after_work()
	cabin_and_save()
	var photos := ["bus-2026-12-29T12-30-10-128-d6-m480.png", "metro-2026-12-29T12-31-11-129-d6-m490.png"]
	if graphical:
		var live: Array = await live_photo()
		if live[0] != "":
			photos[0] = live[0]
		if live[1] != "":
			photos[1] = live[1]
		await click_route()
	album_and_frame(photos[0], photos[1])

	print("TRANSIT WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
