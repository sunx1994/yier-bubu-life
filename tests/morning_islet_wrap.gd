extends "res://tests/morning_islet.gd"
## Y wrap checks. Isolated checkpoint, album and stills only.
## Headless by default. Windowed stills stay outside the project.

func plant_qinghai(c) -> void:
	var day: int = c.life.day
	c.life.souvenirs.qinghai = {
		"shells": [day, 0, 0],
		"gifts": [{"kind": 0, "day": day, "trip": day * 1440 + 80, "seen": true}],
		"cards": [{"kind": 2, "day": day, "trip": day * 1440 + 80, "seen": true}]
	}

func leave_pier(c) -> void:
	if c.on_pier() and c.outing.scene != "walk":
		key(c, KEY_K)
		tick(c, 20)
	if c.on_pier():
		key(c, KEY_K)
		tick(c, 20)
	check(not c.on_pier() and c.flight and c.flight.phase == "island", "back on observation deck")

func wait_flight_done(c) -> void:
	for i in 1400:
		if not c.flight:
			return
		tick(c, 1)
	check(false, "flight did not finish")

func quick_home(c) -> void:
	leave_pier(c)
	tick(c, 26)
	key(c, KEY_K)
	wait_flight_done(c)
	check(not c.flight and c.can_transit() and c.on_date(), "quick return to street")

func full_home(c) -> void:
	leave_pier(c)
	tick(c, 26)
	if go(c, "seat") and go(c, "cruise"):
		key(c, KEY_E)
		tick(c, 1099)
	check(not c.flight and c.can_transit() and c.on_date(), "full return to street")

func watch_bottom(c) -> void:
	if not c.outing.watching:
		key(c, KEY_E)
		tick(c, 80)
	check(c.outing.watching, "look through glass")

func wait_creature(c, species: int) -> bool:
	watch_bottom(c)
	for i in 900:
		if c.outing.species == species and c.outing.in_frame():
			return true
		tick(c, 1)
	check(false, "creature %d did not enter frame" % species)
	return false

func stamp_ice(c, first: int, second: int) -> void:
	visit_stop(c, 0)
	key(c, KEY_1 + first)
	key(c, KEY_1 + second)
	key(c, KEY_E)
	tick(c, 240)
	check(c.outing.exchanged and Passport.read(c.life).marks[0] == c.life.day, "ice stamp")

func stamp_reef(c) -> void:
	visit_stop(c, 1)
	for species in 3:
		if Passport.read(c.life).fish[species] > 0:
			continue
		if wait_creature(c, species):
			key(c, KEY_E)
			tick(c, 70)
	check(Passport.read(c.life).marks[1] == c.life.day, "reef stamp")
	key(c, KEY_K)
	tick(c, 20)

func stamp_light(c) -> void:
	visit_stop(c, 2)
	if c.life.minutes < 1050:
		key(c, KEY_E)
		tick(c, 188)
	check(c.life.minutes == 1050, "waited for sunset")
	for press in [KEY_1, KEY_2, KEY_1]:
		key(c, press)
		tick(c, 60)
	check(Passport.read(c.life).marks[2] == c.life.day, "lighthouse stamp")

func sunday_lighthouse_first() -> void:
	var c = sunday_pair()
	plant_qinghai(c)
	var before := Book.read(c.life)
	var other: int = c.shift.money
	if not arrive(c):
		c.free()
		return
	stamp_light(c)
	check(Passport.read(c.life).marks == [0, 0, 7], "Sunday lighthouse first")
	key(c, KEY_K)
	tick(c, 20)
	stamp_ice(c, 0, 1)
	key(c, KEY_K)
	tick(c, 20)
	stamp_reef(c)
	var data := Passport.read(c.life)
	check(data.marks == [7, 7, 7] and data.fish == [7, 7, 7], "Sunday filled the other two stamps")
	check(Book.read(c.life) == before and c.shift.money == other, "W4 and Bubu wallet kept")
	quick_home(c)
	check(c.life.minutes == 1140 and c.cafe_invited(), "Sunday sunset return at 19:00")
	c.free()

func turtle_save_revisit() -> void:
	var c = saturday_pair()
	plant_qinghai(c)
	if not arrive(c):
		c.free()
		return
	visit_stop(c, 1)
	if wait_creature(c, 1):
		key(c, KEY_E)
		tick(c, 70)
	var data := Passport.read(c.life)
	check(data.fish == [0, 6, 0] and data.marks[1] == 0, "only turtle recorded")
	quick_home(c)
	c.request("sat_home")
	tick(c, 4300)
	check(c.life.place == "night" and c.can_read_isle(), "home after turtle")
	key(c, KEY_F2)
	check(c.slot.exists(), "saved turtle visit")
	c.free()
	c = isolated()
	key(c, KEY_F3)
	tick(c, 30)
	check(Passport.read(c.life).fish == [0, 6, 0], "F3 keeps only turtle")
	for id in ["night_bed", "night_tuck", "next", "wake_pair", "sun_yes", "wash", "out", "leave_pair"]:
		act(c, id)
	check(c.life.day == 7 and c.on_date(), "Sunday revisit outing")
	c.life.coins = 50
	if arrive(c):
		visit_stop(c, 1)
		check(c.outing.species == 0 and Passport.read(c.life).fish == [0, 6, 0], "revisit starts at unseen clownfish")
		if wait_creature(c, 0):
			key(c, KEY_E)
			tick(c, 70)
		check(Passport.read(c.life).fish == [7, 6, 0], "revisit keeps first turtle date")
		quick_home(c)
	c.free()

func daytime_returns() -> void:
	var quick = saturday_pair()
	if arrive(quick):
		var start: int = quick.life.minutes
		visit_stop(quick, 2)
		key(quick, KEY_K)
		tick(quick, 20)
		check(quick.life.minutes == start and quick.flight.stopover == 0, "daytime lighthouse leaves clock")
		quick_home(quick)
		check(quick.life.minutes == start + 90 and quick.flight == null, "quick return adds 90")
	quick.free()

	var full = sunday_pair()
	if arrive(full):
		var start: int = full.life.minutes
		visit_stop(full, 0)
		key(full, KEY_K)
		tick(full, 20)
		full_home(full)
		check(full.life.minutes == start + 90 and full.cafe_invited(), "full return adds 90")
	full.free()

func first_scoops_stick() -> void:
	var c = saturday_pair()
	if not arrive(c):
		c.free()
		return
	stamp_ice(c, 0, 1)
	var saved := Passport.read(c.life)
	check(saved.scoops == [0, 1], "first flavours strawberry mango")
	key(c, KEY_E)
	tick(c, 240)
	check(not c.outing.flipped and Passport.read(c.life).scoops == [0, 1], "swap back keeps first pair")
	key(c, KEY_K)
	tick(c, 20)
	visit_stop(c, 0)
	key(c, KEY_3)
	key(c, KEY_3)
	key(c, KEY_E)
	tick(c, 240)
	check(Passport.read(c.life).scoops == [0, 1] and Passport.read(c.life) == saved, "later swap does not rewrite first taste")
	quick_home(c)
	c.free()

func handbook_blocks() -> void:
	var c = saturday_pair()
	if not arrive(c):
		c.free()
		return
	stamp_ice(c, 2, 0)
	key(c, KEY_O)
	tick(c, 8)
	check(c.booklet != null, "handbook open on pier")
	var scene: String = c.outing.scene
	var coins: int = c.life.coins
	var minutes: int = c.life.minutes
	for code in [KEY_H, KEY_C, KEY_B, KEY_E, KEY_1, KEY_F2, KEY_P, KEY_X]:
		key(c, code)
	tick(c, 12)
	check(c.booklet != null and c.outing.scene == scene and c.on_pier(), "handbook keys stay inside")
	check(c.life.coins == coins and c.life.minutes == minutes and c.phone.page == "" and not c.slot.allowed(c, false), "handbook does not leak save or phone")
	key(c, KEY_K)
	check(c.booklet == null and c.on_pier(), "handbook closes")
	quick_home(c)
	c.free()

func live_name(prefix: String) -> String:
	var found := ""
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(prefix) and file.ends_with(".png"):
			found = file
	return found

func snap_isle(c, prefix: String) -> String:
	tick(c, 36)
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

func live_album() -> void:
	if not graphical:
		check(true, "headless skips live photos")
		return
	var c = saturday_pair()
	plant_qinghai(c)
	var before := Book.read(c.life)
	c.testing = false
	c.set_process(true)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	if not arrive(c):
		c.free()
		return
	var pier := await snap_isle(c, "pier-")
	stamp_ice(c, 0, 2)
	var sundae := await snap_isle(c, "sundae-")
	key(c, KEY_K)
	tick(c, 20)
	visit_stop(c, 1)
	watch_bottom(c)
	var reef := await snap_isle(c, "reef-")
	key(c, KEY_K)
	tick(c, 20)
	visit_stop(c, 2)
	var beacon := await snap_isle(c, "beacon-")
	quick_home(c)
	c.testing = true
	c.set_process(false)
	root.size = Vector2i(1120, 630)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	check(Book.read(c.life) == before, "W4 survives live photos")
	c.free()

	var album = preload("res://scripts/morning/memory/album.gd").new()
	var shots_live := [pier, sundae, reef, beacon]
	var labels := ["云朵栈道", "云朵冰铺", "玻璃船", "爱心灯塔"]
	for i in 4:
		if shots_live[i] != "":
			check(album._valid(shots_live[i]) and album.location(shots_live[i]) == labels[i], labels[i] + " prefix")
			check(Catalogue.location(shots_live[i]).begins_with(labels[i]), labels[i] + " frame label")
	c = saturday_pair()
	c.memories.restore(folder)
	open_album(c)
	for name in shots_live:
		if name != "":
			check(name in c.memories.names, "album lists " + name)
	if pier != "":
		pick(c, pier)
		c.request("album_star")
		check(c.memories.stars.has(pier), "star pier photo")
	key(c, KEY_P)
	c.free()

	if pier != "" and sundae != "" and reef != "" and beacon != "":
		c = night_home()
		act(c, "nest_open")
		check(c.draft != null, "nest opens")
		if c.draft:
			c.request("nest_photos")
			cycle_pair(c, 0, pier)
			cycle_pair(c, 1, sundae)
			check(c.draft.pair == [pier, sundae], "frame takes pier and sundae")
			cycle_pair(c, 0, reef)
			cycle_pair(c, 1, beacon)
			check(c.draft.pair == [reef, beacon], "frame takes reef and beacon")
			c.request("nest_put_window")
			c.request("nest_review")
			c.request("nest_yes")
			c.request("nest_back")
			check(c.nest.pair == [reef, beacon], "framed reef and beacon")
			key(c, KEY_F2)
		c.free()
		c = isolated()
		key(c, KEY_F3)
		tick(c, 4)
		check(c.nest.pair == [reef, beacon], "F3 keeps islet frame")
		c.free()

func click_route() -> void:
	var c = saturday_pair()
	c.set_process(true)
	if not arrive(c):
		c.free()
		return
	tick(c, 40)
	await shot(c, "pier_1120")
	check(await tap(c, "isle_three"), "click 爱心灯塔")
	for i in 500:
		if c.outing.beside() and c.outing.closest() == 2:
			break
		tick(c, 1)
	check(await tap(c, "isle_do"), "click 上灯塔")
	tick(c, 43)
	await shot(c, "light_1120")
	check(await tap(c, "isle_back"), "click 回栈道")
	tick(c, 20)
	check(await tap(c, "isle_one"), "click 云朵冰铺")
	for i in 500:
		if c.outing.beside() and c.outing.closest() == 0:
			break
		tick(c, 1)
	check(await tap(c, "isle_do"), "click 去冰铺")
	tick(c, 43)
	check(await tap(c, "isle_one"), "click 草莓")
	check(await tap(c, "isle_two"), "click 芒果")
	check(await tap(c, "isle_do"), "click 交换甜筒")
	tick(c, 240)
	await shot(c, "ice_1120")
	check(await tap(c, "isle_book"), "click 手册")
	tick(c, 12)
	check(c.booklet != null, "click opens handbook")
	await shot(c, "book_1120")
	check(await tap(c, "isle_back"), "click 收好")
	check(c.booklet == null, "click closes handbook")
	check(await tap(c, "isle_back"), "click 回栈道 from ice")
	tick(c, 20)
	check(await tap(c, "isle_two"), "click 玻璃船")
	for i in 500:
		if c.outing.beside() and c.outing.closest() == 1:
			break
		tick(c, 1)
	check(await tap(c, "isle_do"), "click 坐玻璃船")
	tick(c, 43)
	check(await tap(c, "isle_do"), "click 看船底")
	tick(c, 80)
	await shot(c, "reef_1120")
	check(await tap(c, "isle_back"), "click 回栈道 from reef")
	tick(c, 20)
	check(await tap(c, "isle_back"), "click 回观景台")
	tick(c, 20)
	await shot(c, "deck_1120")
	check(await tap(c, "air_back"), "click 快速返程")
	wait_flight_done(c)
	check(not c.flight and c.at_airport(), "click return west alley")
	await shot(c, "west_1120")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("islet-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	sunday_lighthouse_first()
	turtle_save_revisit()
	daytime_returns()
	first_scoops_stick()
	handbook_blocks()
	await live_album()
	if graphical:
		await click_route()

	print("ISLET WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
