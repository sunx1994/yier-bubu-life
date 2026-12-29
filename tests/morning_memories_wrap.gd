extends "res://tests/morning_memories.gd"
## Stage F wrap checks. Isolated album and checkpoint only. FIXTURE marks prepared photos.
## Headless by default. With a window, pass -- OUTPUT for stills and live timings.

var shots := ""
var graphical := false
const THIRD := "river-2026-04-02T19-05-03-33-d1-m1140.png"

func shot(c, label: String, size := Vector2i(1280, 720)) -> void:
	if shots == "" or not graphical:
		return
	root.size = size
	DisplayServer.window_set_size(size)
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(shots.path_join(label + ".png")) == OK, "shot " + label)

func sample(seconds: float, label: String) -> void:
	var start := Time.get_ticks_usec()
	var previous := 0
	var peak := 0.0
	var count := 0
	while (Time.get_ticks_usec() - start) * 0.000001 < seconds:
		await process_frame
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if previous:
			peak = maxf(peak, (now - previous) * 0.001)
		previous = now
		count += 1
	var elapsed := (Time.get_ticks_usec() - start) * 0.000001
	print(label, "  fps=", snappedf(count / maxf(elapsed, 0.001), 0.1), "  peak_ms=", snappedf(peak, 0.1), "  frames=", count)

func wipe() -> void:
	var dir := DirAccess.open(folder)
	if not dir:
		return
	for name in dir.get_files():
		DirAccess.remove_absolute(folder.path_join(name))
	for name in dir.get_directories():
		DirAccess.remove_absolute(folder.path_join(name))

func put_photo(name: String, color: Color) -> void:
	var fixture := Image.create(1280, 720, false, Image.FORMAT_RGB8)
	fixture.fill(color)
	# Keep two face marks in the middle so wrap stills can check button overlap.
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

func empty_and_pages() -> void:
	wipe()
	var c = evening()
	var book = c.memories
	open_album(c)
	check(c.phone.page == "album" and not book.picture, "empty album")
	c.request("album_filter")
	check(book.only_stars and not book.picture, "empty favorites")
	c.request("album_filter")
	key(c, KEY_P)
	put_photo(OLD, Color.RED)
	put_photo(NEW, Color.BLUE)
	put_photo(THIRD, Color.GREEN)
	open_album(c)
	check(book.names.size() == 3 and book.picture != null, "three photos")
	check(book.caption() != "", "photo date shown")
	pick(c, OLD)
	check(book.current() == OLD and book.caption().begins_with("2026.04.01"), "legacy river photo")
	var first: String = book.current()
	c.request("album_next")
	c.request("album_next")
	c.request("album_prev")
	check(book.current() != "" and book.picture != null, "page around")
	c.request("album_star")
	check(book.current() in book.stars, "favorite")
	c.request("album_star")
	check(book.current() not in book.stars, "unfavorite")
	c.request("album_star")
	c.request("album_filter")
	check(book.only_stars and book.names.size() == 1, "filter to one")
	c.request("album_star")
	check(not book.picture and book.names.is_empty(), "filter to zero")
	c.request("album_filter")
	check(book.names.size() == 3, "show all again")
	pick(c, NEW)
	c.request("album_frame")
	var framed: String = book.framed
	check(framed == NEW and book.print_image != null, "pin frame")
	pick(c, OLD)
	c.request("album_frame")
	check(book.framed == OLD and book.framed != framed, "replace frame")
	c.request("album_frame")
	check(book.framed == "" and book.print_image == null, "take down")
	check(FileAccess.file_exists(folder.path_join(first)) and book.names.size() == 3, "originals stay")
	key(c, KEY_ESCAPE)
	check(c.phone.page == "home", "album back to phone")
	key(c, KEY_2)
	check(c.phone.page == "calendar", "existing calendar")
	key(c, KEY_ESCAPE)
	key(c, KEY_P)
	c.free()

func broken_records() -> void:
	wipe()
	var c = evening()
	put_photo(NEW, Color.BLUE)
	var bad := FileAccess.open(folder.path_join("keepsakes.json"), FileAccess.WRITE)
	bad.store_string("{not json")
	bad.close()
	c.memories.restore(folder)
	check(c.memories.framed == "" and c.memories.stars.is_empty(), "damaged keepsakes ignored")
	DirAccess.remove_absolute(folder.path_join("keepsakes.json"))
	pick(c, NEW)
	c.request("album_frame")
	check(c.memories.framed == NEW, "frame after repair")
	key(c, KEY_P)
	check(DirAccess.rename_absolute(folder.path_join(NEW), folder.path_join("gone.png")) == OK, "FIXTURE hide photo")
	c.request("frame_album")
	check(c.memories.framed == "" and not c.memories.print_image, "missing framed photo recovers")
	check(DirAccess.rename_absolute(folder.path_join("gone.png"), folder.path_join(NEW)) == OK, "FIXTURE restore photo")
	c.memories.restore(folder)
	c.memories.browse(folder)
	c.memories.apply("album_frame")
	var before: String = c.memories.framed
	var tmp := folder.path_join("keepsakes.json.tmp")
	check(DirAccess.make_dir_absolute(tmp) == OK, "FIXTURE block keepsakes write")
	c.memories.apply("album_star")
	check(c.memories.notice.contains("保存失败") and c.memories.framed == before, "write failure stays safe")
	DirAccess.remove_absolute(tmp)
	c.free()

func supper_paths() -> void:
	wipe()
	var c = evening()
	var start: int = c.life.minutes
	var coins: int = c.life.coins
	var money: int = c.shift.money
	var needs: Array = c.life.needs.duplicate()
	var bubu_needs: Array = c.breakfast.needs.duplicate()
	c.request("dinner")
	c.request("dinner")
	check(c.phase == c.Phase.MEAL, "repeat dinner click stays on choice")
	key(c, KEY_ESCAPE)
	check(c.phase == c.Phase.FREE and c.life.minutes == start, "cancel prompt costs nothing")
	c.request("dinner")
	c.request("share_meal")
	c.request("share_meal")
	for i in 340:
		if c.breakfast.sharing:
			break
		tick(c, 1)
	check(c.breakfast.sharing and c.animation == "dinner", "shared simple dinner without photo")
	tick(c, 360)
	check(c.life.minutes == start + 30 and c.life.coins == coins and c.shift.money == money, "one dinner settlement")
	check(c.life.needs != needs and c.breakfast.needs[0] == mini(100, bubu_needs[0] + 48), "both needs settle once")
	c.free()

	c = evening()
	key(c, KEY_TAB)
	check(c.lead_bubu, "Bubu leads")
	start = c.life.minutes
	c.request("dinner")
	c.request("share_meal")
	for i in 340:
		if c.breakfast.sharing:
			break
		tick(c, 1)
	check(c.breakfast.sharing, "Bubu can start shared dinner")
	check(c.breakfast.invited_by_bubu and c.flat.dinner_pair(c)[0] == "终于坐下来啦，今天辛苦了。", "Bubu keeps dinner dialogue after seating")
	tick(c, 360)
	check(c.life.minutes == start + 30, "Bubu dinner still 30 minutes")
	c.free()

	c = evening()
	start = c.life.minutes
	coins = c.life.coins
	money = c.shift.money
	bubu_needs = c.breakfast.needs.duplicate()
	c.request("dinner")
	c.request("eat_alone")
	tick(c, 400)
	check(c.life.flags.has("dinner") and c.breakfast.needs == bubu_needs, "solo dinner leaves Bubu")
	check(c.life.coins == coins and c.shift.money == money, "solo wallets untouched")
	c.free()

	c = evening()
	start = c.life.minutes
	for action in ["fridge", "fridge", "prep", "stove"]:
		act(c, action)
	check(c.Flat.ingredient(c.life) == "plate" and c.life.minutes == start + 10, "cook once")
	c.request("cook")
	key(c, KEY_E)
	tick(c, 5)
	check(c.breakfast.arrival == "table", "walk to table")
	key(c, KEY_ESCAPE)
	check(c.phase == c.Phase.FREE and c.Flat.ingredient(c.life) == "plate", "cancel keeps the plate")
	c.request("cook")
	c.request("share_meal")
	for i in 340:
		if c.breakfast.sharing:
			break
		tick(c, 1)
	tick(c, 360)
	check(c.life.minutes == start + 35 and c.life.flags.has("cook"), "noodles settle once")
	check(c.life.coins == 150 and c.shift.money == 18, "cook wallets untouched")
	c.free()

	c = evening()
	put_photo(NEW, Color.BLUE)
	c.memories.restore(folder)
	c.memories.browse(folder)
	c.memories.apply("album_frame")
	start = c.life.minutes
	c.request("dinner")
	c.request("share_meal")
	for i in 340:
		if c.breakfast.sharing:
			break
		tick(c, 1)
	check(c.breakfast.sharing and c.memories.print_image != null, "dinner with framed photo")
	tick(c, 360)
	check(c.life.minutes == start + 30, "photo dinner still 30 minutes")
	c.free()

func persist() -> void:
	wipe()
	var c = evening()
	c.slot.path = path
	put_photo(NEW, Color.BLUE)
	c.memories.restore(folder)
	pick(c, NEW)
	c.request("album_star")
	c.request("album_frame")
	key(c, KEY_P)
	c.request("dinner")
	c.request("share_meal")
	for i in 340:
		if c.breakfast.sharing:
			break
		tick(c, 1)
	tick(c, 360)
	act(c, "sleep")
	act(c, "next")
	check(c.life.day == 2 and c.memories.framed == NEW, "next day keeps frame")
	key(c, KEY_F2)
	check(c.slot.exists(), "F2 after memories")
	c.free()
	c = trial()
	c.album = folder
	key(c, KEY_F3)
	tick(c, 3)
	check(c.life.day == 2 and c.memories.framed == NEW and c.memories.print_image != null, "F3 restores frame")
	c.free()
	c = trial()
	c.album = folder
	tick(c, 3)
	check(c.memories.framed == NEW and c.memories.print_image != null, "re-enter keeps album")
	c.free()

func day_three() -> void:
	wipe()
	var c = trial()
	c.album = folder
	put_photo(NEW, Color.BLUE)
	act(c, "wake_pair")
	c.life.day = 3
	c.album = folder
	c.memories.restore(folder)
	c.memories.browse(folder)
	c.memories.apply("album_frame")
	c.sync_camera()
	tick(c, 2)
	check(c.life.place == "home" and c.memories.print_image != null, "FIXTURE day 3 framed home")
	check("event" in c.flat.options(c.life), "day 3 still offers 今日小事")
	c.request("frame_album")
	check(c.phone.page == "album" and c.memories.current() == NEW, "frame opens album")
	key(c, KEY_P)
	c.request("event")
	tick(c, 400)
	check(c.life.flags.has("event") or c.animation == "event" or c.pending == "event", "今日小事 still starts")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("memories-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		shots = args[0]
		DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	empty_and_pages()
	broken_records()
	supper_paths()
	persist()
	day_three()

	if graphical:
		wipe()
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var c = evening()
		c.set_process(true)
		open_album(c)
		await shot(c, "empty_1280")
		key(c, KEY_P)
		put_photo(NEW, Color("d4784a"))
		put_photo(OLD, Color("7aa0b8"))
		open_album(c)
		await shot(c, "album_1280")
		c.request("album_star")
		c.request("album_frame")
		await shot(c, "pinned_1280")
		key(c, KEY_P)
		await shot(c, "frame_night_1280")
		await sample(2.0, "night_frame_1280")
		open_album(c)
		await sample(2.0, "album_1280")
		key(c, KEY_P)
		c.request("dinner")
		await shot(c, "invite_1280")
		c.request("share_meal")
		for i in 340:
			if c.breakfast.sharing:
				break
			tick(c, 1)
			await process_frame
		tick(c, 40)
		await shot(c, "dinner_1280")
		await sample(1.2, "dinner_1280")
		c.free()

		wipe()
		c = evening()
		c.set_process(true)
		open_album(c)
		await shot(c, "empty_1120", Vector2i(1120, 630))
		key(c, KEY_P)
		put_photo(NEW, Color("d4784a"))
		put_photo(OLD, Color("7aa0b8"))
		open_album(c)
		await shot(c, "album_1120", Vector2i(1120, 630))
		c.request("album_star")
		c.request("album_frame")
		await shot(c, "pinned_1120", Vector2i(1120, 630))
		key(c, KEY_P)
		await shot(c, "frame_night_1120", Vector2i(1120, 630))
		c.request("dinner")
		c.request("share_meal")
		for i in 340:
			if c.breakfast.sharing:
				break
			tick(c, 1)
			await process_frame
		tick(c, 40)
		await shot(c, "dinner_1120", Vector2i(1120, 630))
		await sample(2.0, "dinner_1120")
		c.free()

		wipe()
		c = trial()
		c.album = folder
		c.set_process(true)
		put_photo(NEW, Color("d4784a"))
		act(c, "wake_pair")
		c.life.day = 3
		c.memories.restore(folder)
		c.memories.browse(folder)
		c.memories.apply("album_frame")
		c.sync_camera()
		await shot(c, "day3_1280")
		await shot(c, "day3_1120", Vector2i(1120, 630))
		c.free()

	print("MORNING_MEMORIES_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
