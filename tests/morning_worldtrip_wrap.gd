extends "res://tests/morning_worldtrip.gd"
## AJ wrap checks. Isolated profiles, album and stills only.
## Headless by default. Windowed clicks stay outside the project.

const Looks = preload("res://scripts/morning/closet/looks.gd")
const HATS := {"yier": [1, 1, 1, 1, 0], "bubu": [2, 2, 2, 2, 0]}
const PREFIX := ["alpine", "onsen", "liner", "abroad"]
const PLACE := ["白杉雪山", "柚汤温泉", "星潮号游轮", "蓝钟国风铃城"]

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

func street_ready(c) -> void:
	c.start_profiles()
	if c.save_page == "welcome":
		key(c, KEY_E)
		tick(c, 4)
	tick(c, 30)
	check(c.can_depart(), "street can depart")

func wait_visit(c) -> bool:
	for i in 420:
		if c.atlas and c.atlas.mode == "visit":
			return true
		tick(c, 1)
	check(false, "arrival timeout")
	return false

func stamp_here(c, pick := 1) -> void:
	if c.atlas.index == 2:
		key(c, KEY_1 + c.atlas.dolphin())
	else:
		key(c, KEY_1 + pick)
	tick(c, 20)
	key(c, KEY_E)
	check(c.atlas.complete, "stamp " + str(c.atlas.index))

func leave_map(c) -> void:
	key(c, KEY_K)
	tick(c, 28)
	if c.atlas:
		key(c, KEY_K)
		tick(c, 8)

func spawn_restore(kind: String) -> void:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://tests/morning_worldtrip_wrap.gd", "--", "restore-load", path, folder, kind
	]), out, true)
	for line in out:
		print(str(line).strip_edges())
	check(code == 0, "new process " + kind)

func restore_load(kind: String) -> void:
	var c = boot()
	match kind:
		"old":
			check(not c.life.souvenirs.has("worldtrip") and c.can_depart(), "old save still departs")
		"paid":
			check(c.life.place == "street" and c.life.souvenirs.worldtrip.tickets[3] == c.life.day, "restart keeps paid ticket")
			var coins: int = c.life.coins
			var clock: int = c.life.minutes
			enter_map(c)
			key(c, KEY_4)
			key(c, KEY_E)
			check(c.atlas.mode == "travel" and c.life.coins == coins and c.life.minutes == clock, "paid restart is free")
		"stamps":
			check(Pass.new(c.life, false).count() == 4, "restart keeps four stamps")
		_:
			check(false, "unknown restore " + kind)
	c.free()

func sunday_bubu_and_leave() -> void:
	path = folder.path_join("sunday.bin")
	var c = sunday_pair()
	street_ready(c)
	tick(c, 40)
	key(c, KEY_TAB)
	check(c.bubu_first() and c.on_date(), "Sunday Bubu leads")
	check(c.can_depart(), "Bubu lead can still depart")
	var coins: int = c.life.coins
	var other: int = c.shift.money
	enter_map(c)
	key(c, KEY_2)
	tick(c, 24)
	key(c, KEY_E)
	check(c.atlas.mode == "travel" and c.life.coins == coins - 6 and c.shift.money == other, "Sunday spring fare from Yier")
	if wait_visit(c):
		stamp_here(c, 1)
	leave_map(c)
	check(c.bubu_first() and c.life.place == "street", "back to street with Bubu leading")
	c.free()

	path = folder.path_join("leave.bin")
	c = morning()
	c.slot.path = path
	c.album = folder
	key(c, KEY_Q)
	key(c, KEY_2)
	key(c, KEY_E)
	depart(c)
	tick(c, 30)
	check(c.life.flags.has("pair_leave") and c.can_depart(), "weekday leave can depart")
	coins = c.life.coins
	other = c.shift.money
	enter_map(c)
	key(c, KEY_1)
	tick(c, 24)
	key(c, KEY_E)
	check(c.life.coins == coins - 8 and c.shift.money == other, "leave trip charges Yier only")
	if wait_visit(c):
		stamp_here(c, 0)
	leave_map(c)
	c.free()

func reverse_and_next_day() -> void:
	path = folder.path_join("reverse.bin")
	var c = saturday_pair()
	street_ready(c)
	check(c.slot.write(c), "manual before reverse trip")
	var manual_coins: int = c.slot.read_file(c, path).data.game.coins
	check(c.slot.write(c), "second manual makes backup")
	var backup_ok := FileAccess.file_exists(path + ".bak")
	check(backup_ok, "manual backup exists")
	var backup_coins: int = c.slot.read_file(c, path + ".bak").data.game.coins if backup_ok else -1
	var coins: int = c.life.coins
	var other: int = c.shift.money
	var clock: int = c.life.minutes
	enter_map(c)
	for i in [3, 2, 1, 0]:
		key(c, KEY_1 + i)
		check(c.atlas.index == i, "reverse pick " + str(i))
		tick(c, 24)
		key(c, KEY_E)
		coins -= Pass.FARE[i]
		clock += Pass.MINUTES[i]
		check(c.atlas.mode == "travel" and c.life.coins == coins and c.life.minutes == clock, "reverse ticket " + str(i))
		if i == 3:
			key(c, KEY_PAUSE)
			var age: float = c.atlas.age
			tick(c, 80)
			check(c.paused and c.atlas.age == age, "pause holds flight")
			key(c, KEY_PAUSE)
		if wait_visit(c):
			stamp_here(c, 1)
		key(c, KEY_K)
		tick(c, 28)
	key(c, KEY_K)
	check(c.life.coins == coins and c.shift.money == other and Pass.new(c.life, false).count() == 4, "reverse four stamps")
	check(c.slot.read_file(c, path).data.game.coins == manual_coins, "manual wallet isolated")
	if backup_ok:
		check(c.slot.read_file(c, path + ".bak").data.game.coins == backup_coins, "backup wallet isolated")
	c.flush_progress()
	c.free()
	spawn_restore("stamps")

	c = boot()
	check(c.life.day == 6 and Pass.new(c.life, false).count() == 4, "reload Saturday stamps")
	c.request("guide")
	tick(c, 1200)
	check(c.life.place == "night", "home after reverse trip")
	c.request("night_bed")
	for i in 800:
		if c.phase == c.Phase.BEDSIDE:
			break
		tick(c, 1)
	check(c.phase == c.Phase.BEDSIDE, "bedside after trip")
	tick(c, 30)
	key(c, KEY_E)
	key(c, KEY_E)
	c.request("night_tuck")
	tick(c, 400)
	check(c.life.place == "report", "sleep after Saturday trip")
	act(c, "next")
	check(c.life.day == 7, "Sunday morning")
	act(c, "wake_pair")
	for i in 240:
		if c.inviting == "ask":
			break
		tick(c, 1)
	if c.inviting != "":
		c.request("sun_yes")
	act(c, "wash")
	act(c, "out")
	act(c, "leave_pair")
	tick(c, 30)
	check(c.can_depart() and c.life.day == 7, "Sunday revisit street")
	if c.life.coins < 18:
		c.life.coins = 20
	coins = c.life.coins
	clock = c.life.minutes
	enter_map(c)
	key(c, KEY_4)
	tick(c, 24)
	key(c, KEY_E)
	check(c.life.coins == coins - 18 and c.life.minutes == clock + 225, "next day charges again")
	if wait_visit(c):
		stamp_here(c, 0)
		check(c.atlas.data.stamps[3] == 7 and c.atlas.data.picks[3] == 0, "next day new stamp and pick")
	leave_map(c)
	c.free()

func old_pause_restart() -> void:
	path = folder.path_join("old.bin")
	var c = saturday_pair()
	check(not c.life.souvenirs.has("worldtrip") and c.slot.write(c), "old save without worldtrip")
	c.free()
	spawn_restore("old")

	path = folder.path_join("paid.bin")
	c = saturday_pair()
	street_ready(c)
	var coins: int = c.life.coins
	enter_map(c)
	key(c, KEY_4)
	tick(c, 24)
	key(c, KEY_E)
	check(c.atlas.mode == "travel" and c.life.coins == coins - 18, "paid before interrupt")
	key(c, KEY_K)
	key(c, KEY_K)
	c.flush_progress()
	c.free()
	spawn_restore("paid")

func hats_towels_home() -> void:
	path = folder.path_join("hats.bin")
	var c = saturday_pair()
	street_ready(c)
	c.life.souvenirs.closet = {"yier": HATS.yier.duplicate(), "bubu": HATS.bubu.duplicate()}
	check(Looks.read(c.life)[0][3] == 1 and Looks.read(c.life)[1][3] == 2, "custom hats on")
	enter_map(c)
	key(c, KEY_2)
	tick(c, 24)
	key(c, KEY_E)
	if wait_visit(c):
		if c.vista:
			check(c.vista.towel_ok == [false, false], "custom hats keep towels off")
		stamp_here(c, 0)
	leave_map(c)
	check(Looks.read(c.life)[0][3] == 1, "hats survive spring")
	c.free()

	path = folder.path_join("towel.bin")
	c = saturday_pair()
	street_ready(c)
	enter_map(c)
	key(c, KEY_2)
	tick(c, 24)
	key(c, KEY_E)
	if wait_visit(c) and c.vista:
		check(c.vista.towel_ok == [true, true], "default looks wear towels")
	leave_map(c)
	c.free()

	path = folder.path_join("home.bin")
	c = saturday_pair()
	street_ready(c)
	enter_map(c)
	key(c, KEY_1)
	tick(c, 24)
	key(c, KEY_E)
	if wait_visit(c):
		stamp_here(c, 0)
	leave_map(c)
	c.request("guide")
	tick(c, 1200)
	check(c.life.place == "night" and c.travel_book(), "home handbook ready")
	key(c, KEY_F12)
	check(c.atlas != null and c.atlas.home and c.villa == null and c.dreams == null, "F12 handbook at home")
	key(c, KEY_F10)
	key(c, KEY_F11)
	check(c.atlas != null and c.villa == null and c.dreams == null, "handbook blocks F10 F11")
	key(c, KEY_K)
	key(c, KEY_F10)
	check(c.villa != null and c.atlas == null, "F10 still opens")
	key(c, KEY_K)
	key(c, KEY_F11)
	check(c.dreams != null and c.atlas == null, "F11 still opens")
	key(c, KEY_K)
	key(c, KEY_F12)
	check(c.atlas != null and c.atlas.home, "F12 returns after other panels")
	key(c, KEY_K)
	c.free()

func album_frames_damage(names: Array) -> void:
	var album = preload("res://scripts/morning/memory/album.gd").new()
	put_photo(RIVER, Color("7aa0b8"))
	for name in names:
		var prefix: String = name.get_slice("-", 0)
		var slot: int = PREFIX.find(prefix)
		check(slot >= 0 and album._valid(name) and album.location(name) == PLACE[slot], "album place " + prefix)
		check(Catalogue.location(name).begins_with(PLACE[slot]), "frame label " + prefix)
		if not FileAccess.file_exists(folder.path_join(name)):
			put_photo(name, Color("7eb0c4"))
	path = folder.path_join("album.bin")
	var c = saturday_pair()
	act(c, "sat_home")
	tick(c, 200)
	check(c.life.place == "night", "home for trip album")
	c.memories.restore(folder)
	key(c, KEY_P)
	c.request("phone_album")
	tick(c, 8)
	check(RIVER in c.memories.names, "album keeps river photo")
	for name in names:
		check(name in c.memories.names, "album lists " + name)
		for j in 32:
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
		check(c.draft.pair == [names[0], names[1]], "frame takes two trip photos")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
		check(c.life.souvenirs.get("nest", {}).get("pair", []) == [names[0], names[1]], "double frame saved")
	var broken := ""
	for name in names:
		if name.begins_with("alpine-"):
			broken = name
			break
	if broken == "":
		broken = names[0]
	var file := FileAccess.open(folder.path_join(broken), FileAccess.WRITE)
	check(file != null, "open damaged photo")
	if file:
		file.store_string("not-a-png-".repeat(8))
		file.close()
	c.memories.browse(folder)
	check(c.memories._load_photo(broken, false) == null, "damaged photo cannot load")
	for i in 32:
		if broken not in c.memories.names:
			break
		c.memories.turn(1)
	check(broken not in c.memories.names, "damaged photo leaves album")
	var station: int = PREFIX.find(broken.get_slice("-", 0))
	if station < 0:
		station = 0
	c.life.souvenirs.worldtrip = {"tickets": [6, 0, 0, 0], "stamps": [6, 0, 0, 0], "picks": [0, 0, 0, 0]}
	c.life.souvenirs.worldtrip.tickets[station] = 6
	c.life.souvenirs.worldtrip.stamps[station] = 6
	Pass.Book.note(c.life, 6, "worldtrip", [station, 0, broken])
	key(c, KEY_J)
	tick(c, 8)
	for i in 8:
		if c.diary.kind == "worldtrip":
			break
		key(c, KEY_TAB)
		tick(c, 2)
	var kept: String = "红色" if station == 0 else ("柚子汤" if station == 1 else ("左舷" if station == 2 else "一二"))
	check(c.diary.kind == "worldtrip" and c.diary.photo == null and str(c.diary.words[1]).contains(kept), "damaged photo keeps diary text")
	key(c, KEY_ESCAPE)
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

func wait_vista(c) -> void:
	c.testing = false
	c.set_process(true)
	for i in 480:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		if c.vista and c.atlas and c.atlas.mode == "visit" and c.atlas.age >= .5:
			var image: Image = c.vista.get_texture().get_image()
			if image and image.get_pixel(640, 360).v > .12:
				return

func live_names(prefix: String) -> Array:
	var found: Array = []
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(prefix) and file.ends_with(".png"):
			found.append(file)
	return found

func click_trip(size: Vector2i) -> Array:
	var photos: Array = []
	if not graphical:
		return photos
	set_window(size)
	path = folder.path_join("click-%dx%d.bin" % [size.x, size.y])
	var c = saturday_pair()
	c.slot.path = path
	c.album = folder
	c.memories.restore(folder)
	street_ready(c)
	await buttons_apart(c, ["world_open"], "street " + str(size))
	if not await click_need(c, "world_open", "click world trip"):
		c.free()
		return photos
	await buttons_apart(c, ["world_0", "world_1", "world_2", "world_3", "world_go", "world_back"], "map " + str(size))
	await shot(c, "map-%dx%d" % [size.x, size.y], size)
	for i in [3, 2, 1, 0]:
		await click_need(c, "world_" + str(i), "click city " + str(i))
		for n in 40:
			if c.atlas and c.atlas.age >= .32:
				break
			tick(c, 1)
			await process_frame
		await click_need(c, "world_go", "click depart " + str(i))
		await wait_vista(c)
		check(c.atlas != null and c.atlas.mode == "visit", "click arrived " + str(i))
		if i == 1 and c.vista:
			check(c.vista.towel_ok == [true, true], "click spring towels")
		var pick: int = c.atlas.dolphin() if i == 2 else 1
		await click_need(c, "world_" + str(pick), "click choice " + str(i))
		await click_need(c, "world_go", "click stamp " + str(i))
		for n in 40:
			if c.atlas and c.atlas.complete:
				break
			tick(c, 1)
			await process_frame
		check(c.atlas.complete, "click stamped " + str(i))
		var before: Array = live_names(PREFIX[i] + "-")
		await click_need(c, "world_snap", "click photo " + str(i))
		var photo := ""
		for n in 90:
			tick(c, 1)
			await process_frame
			await RenderingServer.frame_post_draw
			for file in live_names(PREFIX[i] + "-"):
				if file not in before:
					photo = file
			if photo != "":
				break
		check(photo != "", "live " + PREFIX[i])
		if photo != "":
			photos.append(photo)
			await shot(c, PREFIX[i] + "-%dx%d" % [size.x, size.y], size)
		await click_need(c, "world_back", "click map " + str(i))
	await click_need(c, "world_back", "click street")
	check(c.atlas == null and c.life.place == "street" and Pass.new(c.life, false).count() == 4, "click four stamps")
	c.free()
	return photos

func click_hats(size: Vector2i) -> void:
	if not graphical:
		return
	set_window(size)
	path = folder.path_join("hats-%dx%d.bin" % [size.x, size.y])
	var c = saturday_pair()
	c.slot.path = path
	c.album = folder
	street_ready(c)
	c.life.souvenirs.closet = {"yier": HATS.yier.duplicate(), "bubu": HATS.bubu.duplicate()}
	if not await click_need(c, "world_open", "click hats map"):
		c.free()
		return
	await click_need(c, "world_1", "click hats spring")
	for n in 40:
		if c.atlas and c.atlas.age >= .32:
			break
		tick(c, 1)
		await process_frame
	await click_need(c, "world_go", "click hats depart")
	await wait_vista(c)
	check(c.vista != null and c.vista.towel_ok == [false, false], "click custom hats hide towels")
	await shot(c, "hats-%dx%d" % [size.x, size.y], size)
	c.free()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 4 and args[0] == "restore-load":
		path = args[1]
		folder = args[2]
		restore_load(args[3])
		print("WORLDTRIP RESTORE ", checks, " checks, ", failures, " failures.")
		quit(1 if failures else 0)
		return
	mark_player()
	folder = OS.get_temp_dir().path_join("world-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	sunday_bubu_and_leave()
	reverse_and_next_day()
	old_pause_restart()
	hats_towels_home()
	var photos: Array = []
	if graphical:
		for size in [Vector2i(1120, 630), Vector2i(1280, 720)]:
			photos.append_array(await click_trip(size))
			await click_hats(size)
	if photos.size() < 2:
		photos = [
			"alpine-2026-12-31T22-00-00-1-d6-m580.png",
			"onsen-2026-12-31T22-10-00-2-d6-m690.png",
			"liner-2026-12-31T22-20-00-3-d6-m840.png",
			"abroad-2026-12-31T22-30-00-4-d6-m1065.png"
		]
	album_frames_damage(photos)
	player_untouched()

	print("WORLDTRIP WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
