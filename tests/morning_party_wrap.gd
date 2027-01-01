extends "res://tests/morning_party.gd"
## AG wrap checks. Isolated profiles, album and stills only.
## Headless by default. Windowed clicks stay outside the project.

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

func home_ready(day := 1):
	var c = boot()
	c.life.day = day
	act(c, "wake_pair")
	act(c, "wash")
	check(c.can_host() and c.life.place == "home", "home can host day " + str(day))
	return c

func open_party(c):
	key(c, KEY_F9)
	check(c.gathering != null and c.life.panel == "party", "F9 opens party")
	return c.gathering

func pick_guests(c, guests: Array) -> void:
	var p = c.gathering
	for i in 3:
		var want: bool = i in guests
		if p.invited(i) != want:
			key(c, KEY_1 + i)
	check(p.group.size() == guests.size(), "guest count " + str(guests.size()))

func set_menu(c, menu: int) -> void:
	while c.gathering.menu != menu:
		key(c, KEY_M)

func wait_stage(c, stage: String) -> bool:
	for i in 240:
		if c.gathering and c.gathering.stage == stage:
			return true
		if not c.gathering and stage == "":
			return true
		tick(c, 1)
	check(false, "party stage " + stage + " timeout")
	return false

func serve_party(c, gift := 2, swap := false) -> bool:
	key(c, KEY_E)
	if not wait_stage(c, "welcome"):
		return false
	tick(c, 118)
	key(c, KEY_E)
	if not wait_stage(c, "gift"):
		return false
	if swap:
		key(c, KEY_TAB)
	key(c, KEY_1 + gift)
	key(c, KEY_E)
	tick(c, 55)
	key(c, KEY_E)
	tick(c, 45)
	key(c, KEY_E)
	if not wait_stage(c, "dinner"):
		return false
	key(c, KEY_T)
	var who: int = c.gathering.speaker
	var reply: String = Feast.Guests.new(c.life).greeting(who)
	var remembered: String = Feast.Record.GIFTS[c.gathering.gift] if who == c.gathering.recipient else Feast.Record.MENU[c.gathering.menu]
	check(reply.contains(remembered), "guest remembers gift or dish")
	return true

func send_off(c) -> void:
	key(c, KEY_E)
	tick(c, 120)
	check(c.gathering == null and c.life.panel == "" and c.life.place == "home", "guests leave home")

func old_pause_days() -> void:
	path = folder.path_join("old.bin")
	var c = home_ready(1)
	check(c.slot.write(c) and not c.life.souvenirs.has("house_guests"), "old save before party")
	c.free()
	c = boot()
	check(c.slot.read_into(c) and c.can_host(), "old save still hosts")
	var p = open_party(c)
	if p:
		key(c, KEY_E)
		wait_stage(c, "welcome")
		key(c, KEY_PAUSE)
		var age: float = p.age
		tick(c, 80)
		check(c.paused and p.age == age, "pause holds welcome")
		key(c, KEY_PAUSE)
		tick(c, 40)
		check(not c.paused and p.age > age, "resume continues welcome")
		key(c, KEY_K)
		check(c.gathering == null and c.can_host(), "cancel after resume costs nothing")
	c.free()

	path = folder.path_join("days.bin")
	c = home_ready(1)
	var coins: int = c.life.coins
	var clock: int = c.life.minutes
	p = open_party(c)
	pick_guests(c, [0])
	set_menu(c, 1)
	if serve_party(c, 0):
		check(c.life.coins == coins - 8 and c.life.minutes == clock + 45, "pasta charged once")
		send_off(c)
		key(c, KEY_F9)
		check(c.gathering == null and c.life.coins == coins - 8, "same day no second bill")
		check(c.slot.write(c), "save after first party")
	c.free()
	c = boot()
	check(c.slot.read_into(c) and not c.can_host() and c.life.coins == coins - 8, "reload keeps hosted day")
	c.life.new_day()
	check(not c.life.flags.has("hosted_today") and c.life.place == "bed", "next day clears hosted flag")
	act(c, "wake_pair")
	act(c, "wash")
	check(c.can_host(), "next day can host again")
	coins = c.life.coins
	p = open_party(c)
	pick_guests(c, [0])
	set_menu(c, 0)
	if serve_party(c, 1):
		check(c.life.coins == coins, "second day free platter")
		send_off(c)
		check(Feast.Record.last(c.life, 0).get("visits") == 2, "guest visit count")
		check(Feast.Guests.new(c.life).greeting(0).contains("明信片"), "guest remembers later gift")
	c.free()

	path = folder.path_join("year.bin")
	c = home_ready(6)
	p = open_party(c)
	check(p.birthday == 0 and p.invited(0), "day 6 cotton birthday")
	if serve_party(c, 0):
		check(c.gathering.stage == "dinner" and Feast.Record.birthday(6) == 0, "first year birthday meal")
		send_off(c)
	c.life.day = 34
	c.life.flags.erase("hosted_today")
	check(Feast.Record.birthday(34) == 0 and c.can_host(), "next year same birthday")
	p = open_party(c)
	check(p.birthday == 0 and p.title().contains("棉棉"), "year 2 cotton birthday")
	key(c, KEY_K)
	c.free()

func sleep_next_day() -> void:
	path = folder.path_join("sleep.bin")
	var c = home_ready(1)
	var coins: int = c.life.coins
	var p = open_party(c)
	pick_guests(c, [1])
	set_menu(c, 2)
	if serve_party(c, 2):
		check(c.life.coins == coins - 12, "hotpot charged")
		send_off(c)
	c.life.place = "night"
	c.life.minutes = 1100
	c.life.flags.off = true
	c.breakfast.accompanied = true
	c.bubu = Vector2(5.125, 2.625)
	c.sync_camera()
	c.request("night_bed")
	for i in 800:
		if c.phase == c.Phase.BEDSIDE:
			break
		tick(c, 1)
	check(c.phase == c.Phase.BEDSIDE, "bedside after party")
	tick(c, 30)
	key(c, KEY_E)
	key(c, KEY_E)
	c.request("night_tuck")
	tick(c, 400)
	check(c.life.place == "report", "sleep after party")
	act(c, "next")
	check(c.life.day == 2 and not c.life.flags.has("hosted_today"), "morning after party")
	act(c, "wake_pair")
	act(c, "wash")
	check(c.can_host(), "can host the next morning")
	check(Feast.Guests.new(c.life).greeting(1).contains("蜂蜜面包"), "guest remembers overnight gift")
	c.free()

func autosave_restart() -> void:
	path = folder.path_join("auto.bin")
	var c = home_ready(1)
	c.set_process(true)
	var p = open_party(c)
	pick_guests(c, [2])
	set_menu(c, 0)
	if serve_party(c, 2):
		send_off(c)
		for i in 40:
			tick(c, 1)
		check(FileAccess.file_exists(path + ".auto") or c.slot.exists(), "autosave after farewell")
		check(c.life.flags.has("hosted_today") and Feast.Record.last(c.life, 2).get("visits") == 1, "keepsake before restart")
	c.flush_progress()
	c.free()
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://tests/morning_party_wrap.gd", "--", "restore-load", path, folder
	]), out, true)
	for line in out:
		print(str(line).strip_edges())
	check(code == 0, "new process restores party")

func restore_load() -> void:
	var c = boot()
	check(c.life.flags.has("hosted_today") and not c.can_host(), "restart keeps hosted day")
	check(Feast.Record.last(c.life, 2).get("visits") == 1, "restart keeps guest visit")
	check(Feast.Guests.new(c.life).greeting(2).contains("蜂蜜面包"), "restart guest remembers gift")
	check(Feast.Journal.collect(c.life).days.get(c.life.day, {}).has("party"), "restart keeps diary")
	c.free()

func lost_photo_text() -> void:
	path = folder.path_join("lost.bin")
	var photo := "party-2026-12-31T20-00-00-1-d1-m515.png"
	put_photo(photo, Color("c47a4a"))
	var c = home_ready(1)
	var p = open_party(c)
	pick_guests(c, [0])
	set_menu(c, 0)
	if serve_party(c, 0):
		c.gathering.photo = photo
		Feast.Journal.note(c.life, 1, "party", c.gathering.receipt())
		send_off(c)
	check(c.slot.write(c), "save party with photo name")
	c.memories.restore(folder)
	key(c, KEY_J)
	tick(c, 8)
	check(c.diary.kind == "party" and c.diary.photo != null, "diary reads party photo")
	var words: Array = c.diary.words.duplicate()
	key(c, KEY_ESCAPE)
	tick(c, 4)
	DirAccess.remove_absolute(folder.path_join(photo))
	c.memories.restore(folder)
	key(c, KEY_J)
	tick(c, 8)
	check(c.diary.kind == "party" and c.diary.photo == null and c.diary.words == words and str(c.diary.words[1]).contains("果茶拼盘"), "missing photo keeps diary text")
	key(c, KEY_ESCAPE)
	c.free()

func seasons_classic_visit() -> void:
	path = folder.path_join("side.bin")
	var c = home_ready(1)
	key(c, KEY_F8)
	check(c.life.panel == "seasons", "F8 seasons still opens")
	key(c, KEY_ESCAPE)
	check(c.life.panel == "" and c.can_host(), "close calendar returns home")
	c.free()

	var classic = fresh(true)
	classic.save_path = folder.path_join("classic.cfg")
	var before := take(classic)
	key(classic, KEY_F9)
	check(take(classic) == before and not classic.has_method("can_host"), "classic F9 unchanged")
	classic.free()

	c = evening()
	c.slot.path = path
	check(c.can_host(), "evening can host")
	c.request("visit")
	for i in 600:
		if c.life.flags.has("visit"):
			break
		tick(c, 1)
	check(c.life.flags.has("visit"), "colleague visit still happens")
	check(not c.can_host(), "colleague visit blocks party")
	key(c, KEY_F9)
	check(c.gathering == null, "F9 ignored during colleague visit")
	c.free()

func album_and_frames(names: Array) -> void:
	var album = preload("res://scripts/morning/memory/album.gd").new()
	put_photo(RIVER, Color("7aa0b8"))
	for name in names:
		check(album._valid(name) and album.location(name) == "家里的聚会", "party album place")
		check(Catalogue.location(name).begins_with("家里的聚会"), "party frame label")
		if not FileAccess.file_exists(folder.path_join(name)):
			put_photo(name, Color("c47a4a"))
	path = folder.path_join("album.bin")
	var c = saturday_pair()
	act(c, "sat_home")
	tick(c, 200)
	check(c.life.place == "night", "home for party album")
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
		check(c.draft.pair == [names[0], names[1]], "frame takes two party photos")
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
	for i in 120:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		if c.feast_view and c.gathering and c.gathering.age >= .3:
			var image: Image = c.feast_view.get_texture().get_image()
			if image and image.get_pixel(640, 360).v > .12:
				return

func live_names(prefix: String) -> Array:
	var found: Array = []
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(prefix) and file.ends_with(".png"):
			found.append(file)
	return found

func live_name(prefix: String, skip: Array = []) -> String:
	for file in live_names(prefix):
		if file not in skip:
			return file
	return ""

func photo_lit(path_name: String) -> bool:
	var image := Image.new()
	if image.load(path_name) != OK or image.get_size() != Vector2i(1280, 720):
		return false
	return image.get_pixel(640, 360).v > .12

func click_home_party(size: Vector2i, day: int, guests: Array, menu: int, swap: bool, skip_star: bool) -> String:
	if not graphical:
		return ""
	set_window(size)
	path = folder.path_join("click-%d-%dx%d-%d.bin" % [day, size.x, size.y, guests.size()])
	var c = home_ready(day)
	c.set_process(true)
	await buttons_apart(c, ["party_open"], "home " + str(size) + " d" + str(day))
	if not await click_need(c, "party_open", "click party entrance"):
		c.free()
		return ""
	await buttons_apart(c, ["party_pick0", "party_pick1", "party_pick2", "party_dish0", "party_dish1", "party_dish2", "party_back", "party_go"], "invite " + str(size))
	if skip_star:
		var star: int = Feast.Record.birthday(day)
		if c.gathering.invited(star):
			await click_need(c, "party_pick" + str(star), "uninvite birthday guest")
		check(not c.gathering.invited(star), "birthday guest left out")
	for i in 3:
		var want: bool = i in guests
		if c.gathering.invited(i) != want:
			await click_need(c, "party_pick" + str(i), "click guest " + str(i))
	await click_need(c, "party_dish" + str(menu), "click menu")
	var coins: int = c.life.coins
	await click_need(c, "party_go", "click invite")
	await wait_view(c)
	for i in 140:
		if c.gathering and c.gathering.age >= 1.7:
			break
		tick(c, 1)
		await process_frame
	await click_need(c, "party_go", "click welcome")
	if swap:
		var before_who: int = c.gathering.recipient
		await click_need(c, "party_next", "click Tab recipient")
		check(c.gathering.recipient != before_who and c.gathering.recipient in guests, "Tab changes recipient")
	await click_need(c, "party_pick2", "click honey bread")
	await click_need(c, "party_go", "click offer")
	for i in 80:
		if c.gathering and c.gathering.age >= .85:
			break
		tick(c, 1)
		await process_frame
	await click_need(c, "party_go", "click wish or toast")
	for i in 60:
		if c.gathering and c.gathering.age >= .65:
			break
		tick(c, 1)
		await process_frame
	await click_need(c, "party_go", "click meal")
	check(c.gathering != null and c.gathering.stage == "dinner", "click reaches dinner")
	check(c.life.coins == coins - Feast.Record.PRICE[menu], "click charges once")
	if skip_star:
		check(not c.gathering.celebrating(), "no birthday cake without star")
	if guests.size() == 3 and Feast.Record.birthday(day) >= 0:
		check(c.gathering.celebrating() and c.gathering.group.size() == 3, "three guest birthday")
	await buttons_apart(c, ["party_view", "party_back", "party_talk", "party_photo", "party_go"], "dinner " + str(size))
	await click_need(c, "party_talk", "click talk")
	var who: int = c.gathering.speaker
	var reply: String = Feast.Guests.new(c.life).greeting(who)
	var remembered: String = Feast.Record.GIFTS[c.gathering.gift] if who == c.gathering.recipient else Feast.Record.MENU[c.gathering.menu]
	check(reply.contains(remembered), "click guest remembers gift or dish")
	var before: Array = live_names("party-")
	await click_need(c, "party_photo", "click photo")
	var photo := ""
	for i in 90:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		photo = live_name("party-", before)
		if photo != "":
			break
	check(photo != "", "live party photo")
	if photo != "":
		check(photo_lit(folder.path_join(photo)), "party photo lit")
		check(Feast.Journal.collect(c.life).days[day].party.size() == 3, "diary keeps party photo")
	await click_need(c, "party_go", "click farewell")
	for i in 140:
		if c.gathering == null:
			break
		tick(c, 1)
		await process_frame
	check(c.gathering == null and c.life.place == "home", "click returns home")
	c.free()
	return photo

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 3 and args[0] == "restore-load":
		path = args[1]
		folder = args[2]
		restore_load()
		print("PARTY RESTORE ", checks, " checks, ", failures, " failures.")
		quit(1 if failures else 0)
		return
	mark_player()
	folder = OS.get_temp_dir().path_join("party-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	old_pause_days()
	sleep_next_day()
	autosave_restart()
	lost_photo_text()
	seasons_classic_visit()
	var photos: Array = []
	if graphical:
		for size in [Vector2i(1120, 630), Vector2i(1280, 720)]:
			var one: String = await click_home_party(size, 1, [0], 0, false, false)
			var two: String = await click_home_party(size, 1, [0, 2], 1, true, false)
			var skip: String = await click_home_party(size, 6, [1, 2], 0, true, true)
			var three: String = await click_home_party(size, 6, [0, 1, 2], 2, false, false)
			for name in [one, two, skip, three]:
				if name != "":
					photos.append(name)
	if photos.size() < 2:
		photos = [
			"party-2026-12-31T20-10-00-1-d1-m515.png",
			"party-2026-12-31T20-20-00-2-d6-m515.png"
		]
	album_and_frames(photos)
	player_untouched()

	print("PARTY WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
