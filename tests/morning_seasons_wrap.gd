extends "res://tests/morning_seasons.gd"
## AF wrap checks. Isolated profiles, album and stills only.
## Headless by default. Windowed clicks stay outside the project.

const JournalBook = preload("res://scripts/morning/diary/journal.gd")
const CROSS := [7, 14, 21, 28]
const NEXT_SEASON := [1, 2, 3, 0]

var player_marks := {}

func player_files() -> Array:
	var root := OS.get_user_data_dir()
	return [
		root.path_join("bear_pair_day_v1.bin"),
		root.path_join("bear_day_v1.cfg"),
		root.path_join("morning/river")
	]

func mark_player() -> void:
	player_marks.clear()
	for path_name in player_files():
		if FileAccess.file_exists(path_name):
			player_marks[path_name] = [FileAccess.get_modified_time(path_name), FileAccess.open(path_name, FileAccess.READ).get_length()]
		elif DirAccess.dir_exists_absolute(path_name):
			player_marks[path_name] = ["dir", DirAccess.get_files_at(path_name).size()]
		else:
			player_marks[path_name] = ["missing"]

func player_untouched() -> void:
	for path_name in player_files():
		var now
		if FileAccess.file_exists(path_name):
			now = [FileAccess.get_modified_time(path_name), FileAccess.open(path_name, FileAccess.READ).get_length()]
		elif DirAccess.dir_exists_absolute(path_name):
			now = ["dir", DirAccess.get_files_at(path_name).size()]
		else:
			now = ["missing"]
		check(now == player_marks.get(path_name), "player data untouched " + path_name.get_file())

func boot():
	var c = isolated()
	c.start_profiles()
	if c.save_page == "welcome":
		key(c, KEY_E)
		tick(c, 4)
	return c

func season_of(day: int) -> int:
	return Calendar.season(day)

func expect_cross(c, from_day: int, why: String) -> void:
	var i := CROSS.find(from_day)
	check(c.life.day == from_day + 1, why + " day " + str(from_day + 1))
	check(season_of(c.life.day) == NEXT_SEASON[i], why + " season " + str(NEXT_SEASON[i]))
	if from_day == 28:
		check(1 + (c.life.day - 1) / 28 == 2, why + " year 2")

func season_night(day: int):
	var c = isolated()
	c.album = folder
	c.life.place = "street"
	c.life.position = Vector2(Life.OFFICE, 334)
	c.life.minutes = 1050
	c.life.work = 3
	c.life.day = day
	c.life.flags = {"paid": 100, "off": true, "weekend": day % 7 in [0, 6]}
	c.life.coins = 150
	c.breakfast.accompanied = true
	c.shift.active = true
	c.shift.money = 18
	c.shift.meet = "met"
	c.sync_camera()
	c.request("guide")
	tick(c, 1200)
	check(c.life.place == "night" and c.life.day == day, "night home day " + str(day))
	return c

func wait_bedside(c) -> bool:
	for i in 800:
		if c.phase == c.Phase.BEDSIDE:
			return true
		tick(c, 1)
	check(false, "bedside timeout " + str([c.life.place, c.phase, c.animation]))
	return false

func sleep_next(c) -> void:
	c.request("night_bed")
	wait_bedside(c)
	tick(c, 30)
	key(c, KEY_E)
	key(c, KEY_E)
	c.request("night_tuck")
	tick(c, 400)
	check(c.life.place == "report", "sleep to report")
	act(c, "next")

func sleep_crossings() -> void:
	for day in CROSS:
		path = folder.path_join("sleep-%d.bin" % day)
		var c = season_night(day)
		c.life.souvenirs.festivals = [6, 13, 20, 27]
		sleep_next(c)
		expect_cross(c, day, "sleep")
		check(c.life.souvenirs.get("festivals") == [6, 13, 20, 27], "sleep keeps year stamps " + str(day))
		check(c.slot.write(c), "sleep save " + str(day))
		c.free()
		c = boot()
		check(c.slot.read_into(c) and c.life.day == day + 1, "sleep reload " + str(day))
		expect_cross(c, day, "sleep reload")
		c.free()

func hotel_cross(day: int) -> void:
	path = folder.path_join("hotel-%d.bin" % day)
	var c = sunday_pair()
	c.life.day = day
	c.life.coins = 90
	c.life.lease = true
	c.life.souvenirs.festivals = [6, 13, 20, 27]
	key(c, KEY_TAB)
	if not pair_metro_plaza(c) or not ride_to_shore(c):
		c.free()
		return
	c.life.minutes = 990
	hotel_key(c, KEY_J, "desk")
	hotel_key(c, KEY_E, "preview")
	hotel_key(c, KEY_2, "preview")
	key(c, KEY_E)
	key(c, KEY_E)
	tick(c, 39)
	check(c.excursion.stay.mode == "room" and c.life.day == day, "hotel booked day " + str(day))
	hotel_key(c, KEY_E, "sunset")
	tick(c, 650)
	hotel_key(c, KEY_E, "night")
	hotel_key(c, KEY_E, "sleep")
	tick(c, 560)
	check(c.excursion.stay.mode == "dawn", "hotel dawn " + str(day))
	expect_cross(c, day, "hotel")
	check(c.life.souvenirs.get("festivals") == [6, 13, 20, 27], "hotel keeps stamps " + str(day))
	c.free()

func hotel_crossings() -> void:
	for day in CROSS:
		hotel_cross(day)

func camp_ready(c) -> bool:
	key(c, KEY_J)
	key(c, KEY_E)
	key(c, KEY_E)
	if c.motoring == null:
		check(false, "buy car")
		return false
	key(c, KEY_E)
	tick(c, 106)
	key(c, KEY_G)
	tick(c, 1620)
	check(c.motoring.parked(), "park lake")
	key(c, KEY_E)
	tick(c, 90)
	key(c, KEY_T)
	tick(c, 106)
	key(c, KEY_G)
	tick(c, 1620)
	key(c, KEY_E)
	tick(c, 90)
	check(c.motoring != null and c.motoring.mode == "camp", "enter camp")
	return c.motoring != null and c.motoring.mode == "camp"

func camp_cross(day: int) -> void:
	path = folder.path_join("camp-%d.bin" % day)
	var c = sunday_pair()
	c.life.day = day
	c.life.coins = 90
	c.life.lease = true
	c.life.souvenirs.festivals = [6, 13, 20, 27]
	if not camp_ready(c):
		c.free()
		return
	key(c, KEY_E)
	key(c, KEY_E)
	tick(c, 220)
	key(c, KEY_E)
	tick(c, 210)
	key(c, KEY_2)
	key(c, KEY_E)
	for i in 2:
		tick(c, 45)
		key(c, KEY_E)
	tick(c, 301)
	key(c, KEY_E)
	tick(c, 75)
	key(c, KEY_1)
	tick(c, 128)
	key(c, KEY_E)
	tick(c, 800)
	check(c.motoring != null and c.motoring.camp.phase == "dawn", "camp dawn " + str(day))
	expect_cross(c, day, "camp")
	check(c.life.souvenirs.get("festivals") == [6, 13, 20, 27], "camp keeps stamps " + str(day))
	c.free()

func camp_crossings() -> void:
	for day in CROSS:
		camp_cross(day)

func old_save_restart() -> void:
	path = folder.path_join("old.bin")
	var c = saturday_pair()
	c.life.day = 22
	check(not c.life.souvenirs.has("festivals") and c.slot.write(c), "write old save without festivals")
	var day: int = c.life.day
	c.free()
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://tests/morning_seasons_wrap.gd", "--", "old-load", path, folder
	]), out, true)
	for line in out:
		print(str(line).strip_edges())
	check(code == 0, "old save new process")
	c = boot()
	check(c.slot.read_into(c) and c.life.day == day and Calendar.season(c.life.day) == 3, "old winter day still loads")
	check(Calendar.stamps(c.life) == [0, 0, 0, 0], "old save has empty stamps")
	c.free()

func old_load() -> void:
	var c = boot()
	check(c.life.day == 22 and Calendar.season(22) == 3 and c.sky_kind() == 3, "restart old winter save")
	check(not c.life.souvenirs.has("festivals"), "restart has no festival field")
	c.free()

func winter_weather() -> void:
	path = folder.path_join("winter.bin")
	var c = saturday_pair()
	c.life.day = 23
	check(c.life.weekday() == "周二" and c.sky_kind() == 2, "winter Tuesday still rains")
	c.life.day = 22
	check(c.sky_kind() == 3, "winter Monday snow street")
	key(c, KEY_G)
	tick(c, 8)
	check(c.park_visit != null and c.park_visit.grove.weather == 3, "winter park snow")
	key(c, KEY_K)
	tick(c, 8)
	c.life.day = 23
	check(c.sky_kind() == 2, "winter Tuesday street rain")
	key(c, KEY_G)
	tick(c, 8)
	check(c.park_visit != null and c.park_visit.grove.weather == 2, "winter Tuesday park rain")
	key(c, KEY_K)
	tick(c, 8)
	for day in [24, 25, 26, 27, 28]:
		c.life.day = day
		check(c.sky_kind() == 3, "winter snow day " + str(day))
	c.free()

func blocked_entry() -> void:
	path = folder.path_join("limits.bin")
	var solo = morning(1)
	depart(solo, "leave_alone")
	key(solo, KEY_F8)
	check(solo.life.panel == "seasons" and not solo.season_ready, "solo calendar cannot go")
	key(solo, KEY_E)
	check(solo.festival_view == null, "solo E stays out")
	solo.free()

	var c = saturday_pair()
	c.paused = true
	key(c, KEY_F8)
	check(c.life.panel == "" and c.festival_view == null, "pause blocks calendar")
	c.paused = false
	key(c, KEY_P)
	key(c, KEY_F8)
	check(c.phone.page != "" and c.life.panel == "", "phone blocks calendar")
	key(c, KEY_P)
	key(c, KEY_M)
	check(c.life.panel == "atlas", "map panel")
	key(c, KEY_F8)
	check(c.life.panel == "atlas" and c.festival_view == null, "atlas blocks calendar")
	key(c, KEY_ESCAPE)
	c.crossing = "wait"
	key(c, KEY_F8)
	check(c.life.panel == "" and not c.can_calendar(), "crossing blocks calendar")
	c.crossing = ""
	c.free()

	c = morning(1)
	depart(c)
	act(c, "guide")
	act(c, "lift")
	act(c, "pair_switch")
	act(c, "pair_order")
	check(c.shift.order == "pickup", "delivery started")
	key(c, KEY_F8)
	check(c.festival_view == null and not c.season_ready, "delivery blocks outing")
	c.free()

	c = saturday_pair()
	key(c, KEY_F8)
	check(c.season_ready and c.life.panel == "seasons", "weekend pair can open")
	key(c, KEY_E)
	check(c.festival_view != null, "weekend pair enters")
	key(c, KEY_K)
	check(c.festival_view == null and c.life.panel == "" and c.on_date(), "weekend return")
	c.free()

	c = isolated()
	c.life.place = "street"
	c.life.position = Vector2(Life.OFFICE, 334)
	c.life.minutes = 1050
	c.life.work = 3
	c.life.flags = {"paid": 100, "off": true}
	c.breakfast.accompanied = true
	c.shift.active = true
	c.shift.meet = "met"
	c.sync_camera()
	key(c, KEY_F8)
	check(c.season_ready, "after-work meet can open")
	key(c, KEY_E)
	check(c.festival_view != null, "after-work meet enters")
	key(c, KEY_K)
	check(c.festival_view == null and c.shift.meet == "met", "after-work return")
	c.free()

func wait_stage(c, stage: int) -> bool:
	for i in 220:
		if c.festival_view and c.festival_view.stage == stage:
			return true
		tick(c, 1)
	check(false, "stage " + str(stage) + " timeout")
	return false

func enter_lake(c) -> bool:
	key(c, KEY_F8)
	key(c, KEY_E)
	tick(c, 8)
	check(c.festival_view != null, "enter lake")
	return c.festival_view != null

func play_season(c, i: int) -> void:
	var s = c.festival_view
	if i == 1:
		var wrong: int = 0 if s.target != 0 else 1
		key(c, KEY_1 + wrong)
		tick(c, 20)
		check(s.stage == 0, "wrong lamp ignored")
	if i == 2:
		s.choice = (s.catches[0] + 1) % 3
		tick(c, 160)
		check(s.stage == 0, "missed apple retries")
	for n in 3:
		if i == 3 and n < 2:
			key(c, KEY_E)
		elif i == 1:
			key(c, KEY_1 + s.target)
		elif i == 2:
			key(c, KEY_1 + s.catches[n])
		else:
			key(c, KEY_1 + n)
		wait_stage(c, n + 1)
	check(c.life.flags.has("season_done"), "first finish marks day")

func outing_rules() -> void:
	path = folder.path_join("outing.bin")
	var c = saturday_pair()
	var pos: Vector2 = c.life.position
	var coins := Vector2i(c.life.coins, c.shift.money)
	var start: int = c.life.minutes
	if not enter_lake(c):
		c.free()
		return
	key(c, KEY_1)
	tick(c, 20)
	key(c, KEY_K)
	check(c.festival_view == null and c.life.position == pos and not c.life.flags.has("season_done"), "mid exit drops unfinished steps")
	if not enter_lake(c):
		c.free()
		return
	check(c.festival_view.stage == 0, "reenter starts over")
	play_season(c, 0)
	check(c.life.minutes == start + 15 and Calendar.stamps(c.life)[0] == 6, "first play settles once")
	check(JournalBook.collect(c.life).days[6].season == [0, true], "journal first finish")
	key(c, KEY_R)
	play_season(c, 0)
	key(c, KEY_R)
	play_season(c, 0)
	check(c.life.minutes == start + 15 and Vector2i(c.life.coins, c.shift.money) == coins, "replay does not settle again")
	key(c, KEY_K)
	check(c.life.position == pos and c.on_date() and c.festival_view == null, "return original sidewalk")
	var leaked := false
	for child in c.get_children():
		if child.get_script() and str(child.get_script().resource_path).ends_with("seasons/outing.gd"):
			leaked = true
	check(not leaked, "outing freed")
	c.free()

	c = saturday_pair()
	for i in 4:
		c.life.day = 6 + i * 7
		c.life.flags.erase("season_done")
		if not enter_lake(c):
			c.free()
			return
		play_season(c, i)
		check(Calendar.stamps(c.life)[i] == c.life.day, "stamp day " + str(c.life.day))
		key(c, KEY_K)
		tick(c, 4)
	check(Calendar.stamps(c.life) == [6, 13, 20, 27], "first year stamps")
	c.life.day = 34
	c.life.flags.erase("season_done")
	if enter_lake(c):
		play_season(c, 0)
		check(Calendar.stamps(c.life) == [6, 13, 20, 27], "new year keeps first stamps")
		key(c, KEY_K)
	check(c.slot.write(c) and c.slot.read_into(c) and Calendar.stamps(c.life) == [6, 13, 20, 27], "stamps survive reload")
	c.free()

func classic_weather() -> void:
	var classic = load("res://main.tscn").instantiate()
	classic.testing = true
	classic.save_path = folder.path_join("classic.cfg")
	root.add_child(classic)
	classic.set_process(false)
	key(classic, KEY_E)
	tick(classic, 185)
	classic.life.day = 23
	check(classic.sky_kind() == posmod(23, 4), "classic weather ignores seasons")
	key(classic, KEY_F8)
	check(classic.life.panel == "" and not classic.has_method("season_command"), "classic F8 unchanged")
	classic.life.coins = 77
	classic.life.store_game(classic.save_path)
	classic.free()
	classic = load("res://main.tscn").instantiate()
	classic.testing = true
	classic.save_path = folder.path_join("classic.cfg")
	root.add_child(classic)
	classic.set_process(false)
	classic.life.load_game(classic.save_path)
	check(classic.life.coins == 77 and classic.life.day == 23, "classic save stays independent")
	classic.free()

func put_season_photo(name: String) -> void:
	if FileAccess.file_exists(folder.path_join(name)):
		return
	put_photo(name, Color("d45471"))

func album_and_frames(names: Array) -> void:
	var album = preload("res://scripts/morning/memory/album.gd").new()
	put_photo(RIVER, Color("7aa0b8"))
	for name in names:
		check(album._valid(name) and album.location(name) == "松果镇四季", "season album place")
		check(Catalogue.location(name).begins_with("松果镇四季"), "season frame label")
		put_season_photo(name)
	path = folder.path_join("album.bin")
	var c = saturday_pair()
	act(c, "sat_home")
	tick(c, 200)
	check(c.life.place == "night", "home for season album")
	c.memories.restore(folder)
	key(c, KEY_P)
	c.request("phone_album")
	tick(c, 8)
	check(RIVER in c.memories.names, "album keeps river photo")
	for name in names:
		check(name in c.memories.names, "album lists " + name)
		for i in 16:
			if c.memories.current() == name:
				break
			c.request("album_next")
		c.request("album_star")
	key(c, KEY_P)
	act(c, "nest_open")
	if c.draft and names.size() >= 2:
		c.request("nest_photos")
		cycle_pair(c, 0, names[0])
		cycle_pair(c, 1, names[1])
		if c.draft.pair == [names[1], names[0]]:
			c.request("nest_reverse")
		check(c.draft.pair == [names[0], names[1]], "frame takes two season photos")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
		check(c.life.souvenirs.get("nest", {}).get("pair", []) == [names[0], names[1]], "double frame saved")
	c.free()

func set_window(size: Vector2i) -> void:
	root.size = size
	DisplayServer.window_set_size(size)

func buttons_apart(c, ids: Array, why: String) -> void:
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var rects: Array = []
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

func click_need(c, id: String, why: String) -> bool:
	var ok: bool = await tap(c, id)
	check(ok, why)
	return ok

func wait_view(c) -> void:
	c.testing = false
	c.set_process(true)
	for i in 90:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		if c.festival_view and c.festival_view.age >= .3:
			var image: Image = c.festival_view.get_texture().get_image()
			if image and image.get_pixel(640, 360).v > .12:
				return

func live_name(prefix: String, skip := "") -> String:
	var found := ""
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(prefix) and file.ends_with(".png") and file != skip:
			found = file
	return found

func photo_lit(path_name: String) -> bool:
	var image := Image.new()
	if image.load(path_name) != OK or image.get_size() != Vector2i(1280, 720):
		return false
	return image.get_pixel(640, 360).v > .12

func click_season(size: Vector2i, day: int, season: int) -> String:
	if not graphical:
		return ""
	set_window(size)
	path = folder.path_join("click-%d-%dx%d.bin" % [day, size.x, size.y])
	var c = saturday_pair()
	c.life.day = day
	c.set_process(true)
	await buttons_apart(c, ["season_open"], "street " + str(size) + " d" + str(day))
	if not await click_need(c, "season_open", "click calendar"):
		c.free()
		return ""
	await buttons_apart(c, ["season_back", "season_go"], "book " + str(size))
	if not await click_need(c, "season_go", "click lake"):
		c.free()
		return ""
	await wait_view(c)
	if season == 1:
		var wrong := 0 if c.festival_view.target != 0 else 1
		await click_need(c, "season_pick" + str(wrong), "click wrong lamp")
		check(c.festival_view.stage == 0, "click wrong lamp ignored")
	for n in 3:
		var pick := n
		if season == 1:
			pick = c.festival_view.target
		elif season == 2:
			for i in 180:
				if c.festival_view.elapsed >= .4:
					break
				tick(c, 1)
				await process_frame
			pick = c.festival_view.catches[n]
		elif season == 3 and n < 2:
			pick = 1
		if season == 3 and n < 2:
			await click_need(c, "season_pick1", "click snow step")
		else:
			await click_need(c, "season_pick" + str(pick), "click pick " + str(pick))
		for i in 180:
			if c.festival_view and c.festival_view.stage == n + 1:
				break
			tick(c, 1)
			await process_frame
		check(c.festival_view != null and c.festival_view.stage == n + 1, "click stage " + str(n + 1))
	await buttons_apart(c, ["season_view", "season_photo", "season_back", "season_again", "season_book"], "done " + str(size))
	await click_need(c, "season_view", "click lens")
	var before := live_name("season-")
	await click_need(c, "season_photo", "click photo")
	var photo := ""
	for i in 90:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		photo = live_name("season-", before)
		if photo != "":
			break
	check(photo != "", "live season photo d" + str(day))
	if photo != "":
		check(photo_lit(folder.path_join(photo)), "season photo lit")
		check(JournalBook.collect(c.life).days[day].season.size() == 3, "diary keeps photo")
	await click_need(c, "season_again", "click replay")
	check(c.festival_view.stage == 0 and c.life.flags.has("season_done"), "click replay keeps receipt")
	await click_need(c, "season_back", "click back")
	check(c.festival_view == null and c.life.place == "street", "click returns street")
	c.free()
	return photo

func keyboard_winter(size: Vector2i) -> String:
	if not graphical:
		return ""
	set_window(size)
	path = folder.path_join("keys-%dx%d.bin" % [size.x, size.y])
	var c = saturday_pair()
	c.life.day = 27
	key(c, KEY_F8)
	key(c, KEY_E)
	await wait_view(c)
	key(c, KEY_E)
	wait_stage(c, 1)
	key(c, KEY_E)
	wait_stage(c, 2)
	key(c, KEY_2)
	wait_stage(c, 3)
	key(c, KEY_V)
	check(c.festival_view.close, "keyboard lens")
	var before := live_name("season-")
	key(c, KEY_C)
	var photo := ""
	for i in 90:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		photo = live_name("season-", before)
		if photo != "":
			break
	check(photo != "", "keyboard winter photo")
	key(c, KEY_R)
	check(c.festival_view.stage == 0, "keyboard replay")
	key(c, KEY_K)
	check(c.festival_view == null and c.life.place == "street", "keyboard return")
	c.free()
	return photo

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 3 and args[0] == "old-load":
		path = args[1]
		folder = args[2]
		old_load()
		print("SEASONS OLD LOAD ", checks, " checks, ", failures, " failures.")
		quit(1 if failures else 0)
		return
	mark_player()
	folder = OS.get_temp_dir().path_join("seasons-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	sleep_crossings()
	hotel_crossings()
	camp_crossings()
	old_save_restart()
	winter_weather()
	blocked_entry()
	outing_rules()
	classic_weather()
	var photos: Array = []
	if graphical:
		for size in [Vector2i(1120, 630), Vector2i(1280, 720)]:
			for i in 4:
				var name: String = await click_season(size, 6 + i * 7, i)
				if name != "":
					photos.append(name)
			var winter: String = await keyboard_winter(size)
			if winter != "":
				photos.append(winter)
	if photos.size() < 2:
		photos = [
			"season-2026-12-31T19-00-00-1-d6-m500.png",
			"season-2026-12-31T19-10-00-2-d13-m500.png"
		]
	album_and_frames(photos)
	player_untouched()

	print("SEASONS WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
