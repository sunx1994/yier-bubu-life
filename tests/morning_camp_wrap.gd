extends "res://tests/morning_camp.gd"
## AE wrap checks. Isolated profiles, album and stills only.
## Headless by default. Windowed clicks stay outside the project.

const Journal = preload("res://scripts/morning/diary/journal.gd")

func boot():
	var c = isolated()
	c.start_profiles()
	if c.save_page == "welcome":
		key(c, KEY_E)
		tick(c, 4)
	return c

func weekday_leave(day := 1):
	var c = isolated()
	c.life.day = day
	act(c, "wake_pair")
	act(c, "wash")
	key(c, KEY_Q)
	c.request("plan_save")
	check(c.life.flags.has("agenda"), "weekday leave planned")
	act(c, "out")
	act(c, "leave_pair")
	check(c.life.place == "street" and c.life.flags.has("pair_leave") and c.on_date() and c.can_motor(), "weekday pair can drive")
	return c

func buy_car(c) -> bool:
	key(c, KEY_J)
	key(c, KEY_E)
	key(c, KEY_E)
	check(c.motoring != null and c.motoring.own, "bought the first car")
	return c.motoring != null

func to_lake(c) -> bool:
	if not buy_car(c):
		return false
	leg_to(c, KEY_E, "lake")
	tick(c, 80)
	check(c.motoring != null and c.motoring.mode == "lake" and c.motoring.clock >= 1.25, "lake ready")
	return c.motoring != null and c.motoring.mode == "lake"

func to_camp(c) -> bool:
	if not to_lake(c):
		return false
	leg_to(c, KEY_T, "camp")
	var n = c.motoring.camp if c.motoring else null
	check(n != null and n.phase == "pitch" and c.life.minutes == 990, "camp after lake")
	return n != null

func wait_stable(c) -> void:
	for i in 80:
		if c.motoring and c.motoring.camp and c.motoring.camp.stable():
			return
		tick(c, 1)

func pitch_ready(c) -> void:
	wait_stable(c)
	key(c, KEY_E)
	key(c, KEY_E)
	tick(c, 220)
	check(c.motoring.camp.phase == "peg", "tent up")
	key(c, KEY_E)
	tick(c, 210)
	check(c.motoring.camp.phase == "grill", "grill ready")

func cook_sides(c, hit: bool) -> void:
	key(c, KEY_E)
	check(c.motoring.camp.phase == "cook", "skewers on grill")
	for i in 2:
		tick(c, 45 if hit else 30)
		key(c, KEY_E)
	check(c.motoring.camp.phase == "share", "shared after two sides")

func to_stars(c, corn := false, hit := true) -> void:
	pitch_ready(c)
	key(c, KEY_1 if corn else KEY_2)
	check(c.motoring.camp.corn == corn, "picked " + ("corn" if corn else "pepper"))
	cook_sides(c, hit)
	tick(c, 301)
	check(c.motoring.camp.phase == "fire", "fire after supper")
	key(c, KEY_E)
	tick(c, 75)
	key(c, KEY_1)
	tick(c, 128)
	wait_stable(c)
	check(c.motoring.camp.phase == "stars" and c.motoring.camp.wish == 0, "stars after wish")

func to_dawn(c) -> void:
	key(c, KEY_E)
	tick(c, 800)
	wait_stable(c)
	check(c.motoring != null and c.motoring.camp.phase == "dawn", "sunrise")

func journal_camp(c, day: int):
	return Journal.book(c.life).days.get(day, {}).get("camp", [])

func weekday_route() -> void:
	path = folder.path_join("weekday.bin")
	var c = weekday_leave(1)
	c.life.coins = 90
	c.life.lease = true
	var other: int = c.shift.money
	if not to_camp(c):
		c.free()
		return
	check(c.life.day == 1 and c.life.coins == 48 and c.life.souvenirs.motor.trips == 1, "weekday lake fare")
	to_stars(c, true, true)
	check(c.motoring.camp.corn and c.motoring.camp.score == 2, "weekday corn both sides")
	key(c, KEY_F2)
	check(c.slot.last_ok and c.slot.snapshot(c).v == 4, "weekday stars saved")
	to_dawn(c)
	check(c.life.day == 2 and c.life.minutes == 360 and c.life.coins == 40, "weekday dawn rent once")
	check(not c.life.flags.has("pair_leave") and c.shift.money == other, "Tuesday clears leave")
	key(c, KEY_E)
	tick(c, 200)
	check(not c.motoring and c.life.place == "home" and c.life.day == 2, "weekday returns home")
	c.free()

func lake_hours() -> void:
	path = folder.path_join("hours.bin")
	var c = saturday_pair()
	c.life.coins = 90
	if not to_lake(c):
		c.free()
		return
	var kept: int = c.life.minutes
	c.life.minutes = 1140
	key(c, KEY_T)
	tick(c, 106)
	check(c.motoring.camp != null and c.motoring.mode in ["board", "drive"], "19:00 can enter camp road")
	key(c, KEY_K)
	check(c.motoring.asking, "camp road asks before leaving")
	key(c, KEY_K)
	check(not c.motoring.asking and c.motoring.camp != null, "K cancels camp road exit")
	c.free()

	c = saturday_pair()
	c.life.coins = 90
	if not to_lake(c):
		c.free()
		return
	c.life.minutes = 1141
	key(c, KEY_T)
	check(c.motoring.mode == "lake" and c.motoring.camp == null, "19:01 blocks camp")
	c.life.minutes = kept
	c.free()

func cancel_and_return() -> void:
	path = folder.path_join("back.bin")
	var c = saturday_pair()
	c.life.coins = 90
	if not to_camp(c):
		c.free()
		return
	wait_stable(c)
	var stamp: int = c.life.minutes
	var coins: int = c.life.coins
	key(c, KEY_K)
	check(c.motoring.asking and not c.slot.allowed(c, false), "camp K asks")
	key(c, KEY_K)
	check(not c.motoring.asking and c.motoring.mode == "camp" and c.life.minutes == stamp, "K cancels camp return")
	key(c, KEY_K)
	key(c, KEY_E)
	tick(c, 20)
	check(not c.motoring and c.life.place == "street" and c.on_date(), "early camp returns to town")
	check(c.life.minutes == stamp + 45 and c.life.coins == coins, "early return costs 45 minutes")
	c.free()

func swap_driver() -> void:
	path = folder.path_join("driver.bin")
	var c = saturday_pair()
	c.life.coins = 90
	if not to_lake(c):
		c.free()
		return
	check(not c.motoring.brown, "Yier starts driving")
	key(c, KEY_TAB)
	check(c.motoring.brown, "Tab lets Bubu drive")
	leg_to(c, KEY_T, "camp")
	check(c.motoring.camp != null and c.motoring.brown, "camp keeps Bubu driving")
	wait_stable(c)
	key(c, KEY_F2)
	check(c.slot.last_ok and c.slot.snapshot(c).camp.driver, "V4 stores the driver")
	c.free()
	c = isolated()
	key(c, KEY_F3)
	tick(c, 8)
	check(c.motoring != null and c.motoring.brown and c.motoring.camp.phase == "pitch", "driver restored")
	c.free()

func corn_and_miss() -> void:
	path = folder.path_join("cook.bin")
	var c = saturday_pair()
	c.life.coins = 90
	if not to_camp(c):
		c.free()
		return
	pitch_ready(c)
	key(c, KEY_1)
	check(c.motoring.camp.corn, "corn selected")
	cook_sides(c, true)
	check(c.motoring.camp.score == 2 and c.motoring.camp.corn, "corn both sides hit")
	c.free()

	c = saturday_pair()
	c.life.coins = 90
	if not to_camp(c):
		c.free()
		return
	pitch_ready(c)
	key(c, KEY_2)
	cook_sides(c, false)
	check(c.motoring.camp.score == 0 and not c.motoring.camp.corn, "missed heat still shares")
	tick(c, 301)
	check(c.motoring.camp.phase == "fire", "missed supper still reaches fire")
	c.free()

func pause_cook() -> void:
	path = folder.path_join("pause.bin")
	var c = saturday_pair()
	c.life.coins = 90
	if not to_camp(c):
		c.free()
		return
	pitch_ready(c)
	key(c, KEY_2)
	key(c, KEY_E)
	tick(c, 20)
	var heat_at: float = c.motoring.camp.elapsed
	key(c, KEY_PAUSE)
	check(c.paused and c.motoring.camp.phase == "cook", "pause during cooking")
	tick(c, 40)
	check(c.motoring.camp.elapsed == heat_at, "pause freezes the heat needle")
	key(c, KEY_K)
	check(c.paused and c.motoring.camp.phase == "cook" and c.motoring.camp.elapsed == heat_at, "paused K stays on the grill")
	key(c, KEY_PAUSE)
	check(not c.paused, "pause closes")
	tick(c, 30)
	check(c.motoring.camp.elapsed > heat_at, "cooking continues after pause")
	c.free()

func illegal_and_backup() -> void:
	path = folder.path_join("v4.bin")
	var c = saturday_pair()
	c.life.coins = 90
	if not to_camp(c):
		c.free()
		return
	to_stars(c, false, true)
	key(c, KEY_F2)
	check(c.slot.last_ok, "stars checkpoint")
	var saved: Dictionary = c.slot.snapshot(c)
	check(saved.v == 4 and saved.has("camp"), "stars are V4")
	for step in ["cook", "lift", "lights", "share", "sleep"]:
		var bad: Dictionary = saved.duplicate(true)
		bad.camp.step = step
		check(c.slot.decode(c, bad).is_empty(), "illegal stage " + step)
	var missing: Dictionary = saved.duplicate(true)
	missing.erase("camp")
	check(c.slot.decode(c, missing).is_empty(), "V4 without camp refused")
	var mixed: Dictionary = saved.duplicate(true)
	mixed.v = 1
	check(c.slot.decode(c, mixed).is_empty(), "V1 with camp refused")
	var photo: Dictionary = saved.duplicate(true)
	photo.camp.photo = "camp-../bad-d6-m1188.png"
	check(c.slot.decode(c, photo).is_empty(), "unsafe camp photo refused")
	c.life.coins = 41
	key(c, KEY_F2)
	check(c.slot.last_ok and FileAccess.file_exists(path + ".bak"), "second save keeps backup")
	c.free()
	var bad_file := FileAccess.open(path, FileAccess.WRITE)
	bad_file.store_8(1)
	bad_file.close()
	c = boot()
	check(c.profiles.rows[0].kind.begins_with("手动"), "damaged primary falls back")
	check(c.motoring != null and c.motoring.camp.phase == "stars" and c.life.coins == 48, "backup keeps first stars save")
	c.free()

func three_slots() -> void:
	path = folder.path_join("slots.bin")
	var c = boot()
	for id in ["sat_start", "wash", "out", "leave_pair"]:
		act(c, id)
	c.life.coins = 90
	if not to_camp(c):
		c.free()
		return
	to_stars(c, true, true)
	key(c, KEY_F2)
	check(c.slot.last_ok and FileAccess.file_exists(path), "slot 1 manual camp")
	c.save_action("manage")
	c.save_action("row_2")
	c.save_action("copy")
	if c.save_confirm == "copy":
		c.save_action("yes")
	check(c.profiles.current == 2 and FileAccess.file_exists(path + ".2"), "slot 2 copied")
	c.save_action("manage")
	c.save_action("row_3")
	c.save_action("new")
	if c.save_confirm == "new":
		c.save_action("yes")
	check(c.profiles.current == 3 and c.life.place == "bed" and not c.motoring, "slot 3 is a fresh morning")
	c.save_action("manage")
	c.save_action("row_1")
	c.save_action("load")
	if c.save_confirm == "load":
		c.save_action("yes")
	tick(c, 8)
	check(c.motoring != null and c.motoring.camp.phase == "stars" and c.motoring.camp.corn, "slot 1 camp restored")
	check(FileAccess.file_exists(path + ".auto") or FileAccess.file_exists(path), "slot 1 files stay isolated")
	c.free()

func dawn_restart() -> void:
	path = folder.path_join("dawn.bin")
	var c = boot()
	for id in ["sat_start", "wash", "out", "leave_pair"]:
		act(c, id)
	c.life.coins = 90
	c.life.lease = true
	if not to_camp(c):
		c.free()
		return
	to_stars(c, false, true)
	key(c, KEY_F2)
	to_dawn(c)
	check(c.life.day == 7 and c.life.coins == 40 and c.life.minutes == 360, "Saturday dawn rent once")
	key(c, KEY_F2)
	check(c.slot.last_ok and c.slot.snapshot(c).camp.step == "dawn", "dawn checkpoint")
	c.flush_progress()
	c.free()
	c = boot()
	check(c.motoring != null and c.life.day == 7 and c.life.coins == 40 and c.life.minutes == 360, "restart keeps Sunday sunrise")
	check(c.motoring.camp.phase == "dawn", "restart stays at dawn")
	key(c, KEY_E)
	tick(c, 200)
	check(c.on_date() and c.life.day == 7 and c.life.coins == 40 and c.life.minutes == 405, "Sunday return does not reroll dawn")
	c.free()
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://tests/morning_camp_wrap.gd", "--", "dawn-load", path, folder
	]), out, true)
	for line in out:
		print(str(line).strip_edges())
	check(code == 0, "new process reloads dawn")

func dawn_load() -> void:
	var c = boot()
	check(c.life.day == 7 and c.life.coins == 40, "cold boot keeps Sunday wallets")
	if c.motoring and c.motoring.camp:
		check(c.motoring.camp.phase == "dawn" and c.life.minutes == 360, "cold boot stays at sunrise")
		key(c, KEY_E)
		tick(c, 200)
	check(c.life.day == 7 and c.life.coins == 40, "cold boot does not advance twice")
	check(c.life.minutes in [360, 405], "cold boot rent stays once")
	c.free()

func click_need(c, id: String, why: String) -> bool:
	var ok: bool = await tap(c, id)
	check(ok, why)
	return ok

func buttons_apart(c, ids: Array, why: String) -> void:
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var rects := []
	for id in ids:
		var at := button_center(c, id)
		check(at.is_finite(), why + " has " + id)
		for b in c.buttons:
			if b.id == id:
				rects.append(b.rect)
				check(b.rect.position.x >= 0 and b.rect.end.x <= 1280 and b.rect.position.y >= 0 and b.rect.end.y <= 720, why + " " + id + " on canvas")
	for i in rects.size():
		for j in range(i + 1, rects.size()):
			check(not rects[i].intersects(rects[j]), why + " buttons stay apart")

func set_window(size: Vector2i) -> void:
	root.size = size
	DisplayServer.window_set_size(size)

func click_camp(size: Vector2i) -> void:
	if not graphical:
		return
	set_window(size)
	path = folder.path_join("click-%dx%d.bin" % [size.x, size.y])
	var c = saturday_pair()
	c.life.coins = 90
	c.set_process(true)
	if not to_lake(c):
		c.free()
		return
	await buttons_apart(c, ["motor_camp", "motor_swap", "motor_go", "motor_back", "motor_view"], "lake " + str(size))
	if await click_need(c, "motor_swap", "click swap driver"):
		check(c.motoring.brown, "click swaps driver")
		await click_need(c, "motor_swap", "click swap back")
	if await click_need(c, "motor_camp", "click camp road"):
		tick(c, 106)
		key(c, KEY_G)
		for i in 1620:
			if c.motoring and c.motoring.parked():
				break
			tick(c, 1)
			await process_frame
		await click_need(c, "motor_go", "click park at camp")
		tick(c, 90)
	check(c.motoring != null and c.motoring.mode == "camp", "click enters camp")
	if not c.motoring or c.motoring.mode != "camp":
		c.free()
		return
	wait_stable(c)
	await buttons_apart(c, ["motor_go", "motor_view", "motor_back"], "pitch " + str(size))
	await click_need(c, "motor_view", "click camp lens")
	await click_need(c, "motor_back", "click camp return ask")
	check(c.motoring.asking, "click opens return confirm")
	await buttons_apart(c, ["motor_back", "motor_go"], "confirm " + str(size))
	await click_need(c, "motor_back", "click cancel return")
	check(not c.motoring.asking and c.motoring.mode == "camp", "click cancel stays in camp")
	await click_need(c, "motor_go", "click raise tent")
	tick(c, 220)
	await click_need(c, "motor_go", "click pegs")
	tick(c, 210)
	await buttons_apart(c, ["motor_one", "motor_two", "motor_go", "motor_back"], "grill " + str(size))
	await click_need(c, "motor_one", "click corn")
	check(c.motoring.camp.corn, "click selects corn")
	await click_need(c, "motor_go", "click grill")
	for i in 2:
		tick(c, 45)
		await process_frame
		await click_need(c, "motor_go", "click cook side")
	tick(c, 301)
	await click_need(c, "motor_go", "click watch stars")
	tick(c, 75)
	await buttons_apart(c, ["motor_one", "motor_two"], "wish " + str(size))
	await click_need(c, "motor_two", "click second wish")
	tick(c, 128)
	wait_stable(c)
	await buttons_apart(c, ["motor_photo", "motor_view", "motor_back", "motor_go"], "stars " + str(size))
	key(c, KEY_PAUSE)
	var elapsed: float = c.motoring.camp.elapsed
	tick(c, 20)
	check(c.paused and c.motoring.camp.elapsed == elapsed, "window pause freezes stars")
	key(c, KEY_PAUSE)
	tick(c, 20)
	check(not c.paused and c.motoring.camp.elapsed > elapsed, "window pause continues")
	c.free()

func live_name(prefix: String) -> String:
	var found := ""
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(prefix) and file.ends_with(".png"):
			found = file
	return found

func photo_lit(path_name: String) -> bool:
	var image := Image.new()
	if image.load(path_name) != OK or image.get_size() != Vector2i(1280, 720):
		return false
	var lit := 0
	for y in [80, 200, 360, 520]:
		for x in [160, 400, 640, 880, 1120]:
			if image.get_pixel(x, y).v > .08:
				lit += 1
	return lit >= 6

func snap_camp(c) -> String:
	for i in 180:
		if c.motor_view:
			c.motor_view.refresh(1. / 60.)
		if c.motoring and c.motoring.camp and c.motoring.camp.phase == "dawn" and c.motoring.camp.elapsed < 6.2:
			tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		if c.motor_view and c.motor_view.age >= 1.2 and c.motor_view.flash <= 0.:
			var preview: Image = c.motor_view.get_texture().get_image()
			if preview and preview.get_pixel(640, 200).v > .08:
				break
	var before := live_name("camp-")
	key(c, KEY_C)
	tick(c, 4)
	await process_frame
	await RenderingServer.frame_post_draw
	var name := ""
	if c.motor_view:
		name = c.motor_view.saved_basename
	if name == "":
		name = live_name("camp-")
	check(name != "" and name != before and name.begins_with("camp-"), "live camp photo")
	if name != "":
		check(photo_lit(folder.path_join(name)), "camp photo is lit")
	return name

func put_river() -> void:
	if FileAccess.file_exists(folder.path_join(RIVER)):
		return
	var image := Image.create(64, 64, false, Image.FORMAT_RGB8)
	image.fill(Color("7aa0b8"))
	image.save_png(folder.path_join(RIVER))

func live_photos() -> void:
	if not graphical:
		check(true, "headless skips live photos")
		return
	set_window(Vector2i(1280, 720))
	path = folder.path_join("photos.bin")
	var c = saturday_pair()
	c.life.coins = 90
	c.life.lease = true
	if not to_camp(c):
		c.free()
		return
	to_stars(c, false, true)
	c.testing = false
	c.set_process(true)
	var stars := await snap_camp(c)
	check(journal_camp(c, 6).size() == 3 and journal_camp(c, 6)[2] == stars, "stars diary keeps photo")
	to_dawn(c)
	key(c, KEY_V)
	tick(c, 20)
	var dawn := await snap_camp(c)
	check(stars != "" and dawn != "" and stars != dawn, "stars and dawn photos")
	if dawn != "":
		var image := Image.new()
		check(image.load(folder.path_join(dawn)) == OK and image.get_pixel(640, 80).v > .35, "dawn photo shows sunrise")
	check(journal_camp(c, 7).size() == 3 and journal_camp(c, 7)[0] == 2, "dawn diary is next day")
	key(c, KEY_E)
	tick(c, 200)
	check(c.on_date() and not c.motoring, "Sunday street after photos")
	c.testing = true
	c.set_process(false)
	check(venue(c, "sat_home", "night"), "photo night home")
	put_river()
	c.memories.restore(folder)
	key(c, KEY_P)
	c.request("phone_album")
	tick(c, 8)
	check(stars in c.memories.names and dawn in c.memories.names and RIVER in c.memories.names, "album mixes camp and old photos")
	for name in [stars, dawn]:
		for i in 16:
			if c.memories.current() == name:
				break
			c.request("album_next")
		check(c.memories.current() == name, "album shows " + name)
		c.request("album_star")
		check(c.memories.stars.has(name), "collect " + name)
	key(c, KEY_P)
	act(c, "nest_open")
	check(c.draft != null, "frame opens")
	if c.draft:
		c.request("nest_photos")
		cycle_pair(c, 0, stars)
		cycle_pair(c, 1, dawn)
		if c.draft.pair == [dawn, stars]:
			c.request("nest_reverse")
		check(c.draft.pair == [stars, dawn], "frame takes both camp photos")
		check(Catalogue.location(stars).begins_with("星松营地"), "camp frame label")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
	check(c.life.souvenirs.get("nest", {}).get("pair", []) == [stars, dawn], "double frame saved")
	c.free()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 3 and args[0] == "dawn-load":
		path = args[1]
		folder = args[2]
		dawn_load()
		print("CAMP DAWN LOAD ", checks, " checks, ", failures, " failures.")
		quit(1 if failures else 0)
		return
	folder = OS.get_temp_dir().path_join("camp-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	graphical = DisplayServer.get_name() != "headless"

	weekday_route()
	lake_hours()
	cancel_and_return()
	swap_driver()
	corn_and_miss()
	pause_cook()
	illegal_and_backup()
	three_slots()
	dawn_restart()
	if graphical:
		await click_camp(Vector2i(1120, 630))
		await click_camp(Vector2i(1280, 720))
		await live_photos()

	print("CAMP WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	quit(1 if failures else 0)
