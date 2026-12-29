extends "res://tests/morning_sunday.gd"
## T3 wrap checks. Isolated checkpoint and album only. FIXTURE marks prepared photos.
## Headless by default. With a window, pass -- OUTPUT for 1120×630 stills.

var shots := ""
var graphical := false
const RIVER := "river-2026-04-01T18-29-01-17.png"
const SWING := "swing-2026-12-29T12-20-10-128-d6-m470.png"
const KITE := "kite-2026-12-29T12-21-11-129-d6-m470.png"
const LAKE := "lake-2026-12-29T12-25-15-133-d6-m470.png"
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
	check(c.can_swing(), "Saturday lake ready")
	return c

func sunday_pair():
	var c = isolated()
	act(c, "sun_start")
	c.request("sun_yes")
	for id in ["wash", "out", "leave_pair"]:
		act(c, id)
	check(c.life.day == 7 and c.on_date() and c.cafe_invited() and c.life.place == "street", "Sunday pair street")
	check(c.can_swing(), "Sunday lake ready")
	return c

func date_state(c) -> Array:
	return [c.life.coins, c.shift.money, c.life.minutes, c.life.place, c.on_date(),
		c.life.flags.get("bubu_date", false), c.life.flags.get("sunday_invite", ""),
		c.life.position, c.life.needs.duplicate(), c.breakfast.needs.duplicate()]

func wallets(c) -> Array:
	return [c.life.coins, c.shift.money]

func blocked_entry(c, why: String) -> void:
	key(c, KEY_L)
	key(c, KEY_G)
	key(c, KEY_T)
	c.request("lake_open")
	c.request("swing_open")
	c.request("meadow_open")
	tick(c, 3)
	check(not c.lake and not c.meadow and not c.swing and c.life.panel == "", why)

func leave_lake(c, before: Dictionary, stamp: Array, why: String) -> void:
	key(c, KEY_K)
	tick(c, 2)
	check(not c.park_visit and c.life.panel == "" and c.can_swing(), why + " K returns")
	check(c.slot.snapshot(c) == before and date_state(c) == stamp, why + " keeps wallets, time, place and date")

func weekend_entries() -> void:
	var sat = saturday_pair()
	var before: Dictionary = sat.slot.snapshot(sat)
	var stamp: Array = date_state(sat)
	key(sat, KEY_L)
	tick(sat, 4)
	check(sat.lake != null and sat.life.panel == "lake" and sat.lake.actors.size() == 2, "Saturday L opens lake")
	leave_lake(sat, before, stamp, "Saturday L")
	sat.request("lake_open")
	tick(sat, 4)
	check(sat.lake != null and sat.life.panel == "lake", "Saturday click opens lake")
	leave_lake(sat, before, stamp, "Saturday click")
	key(sat, KEY_G)
	tick(sat, 4)
	check(sat.swing != null, "Saturday G opens swing")
	key(sat, KEY_L)
	tick(sat, 4)
	check(sat.lake != null and not sat.swing, "Saturday swing L to lake")
	key(sat, KEY_T)
	tick(sat, 4)
	check(sat.meadow != null and not sat.lake, "Saturday lake T to meadow")
	key(sat, KEY_L)
	tick(sat, 4)
	check(sat.lake != null and not sat.meadow, "Saturday meadow L to lake")
	key(sat, KEY_G)
	tick(sat, 4)
	check(sat.swing != null and not sat.lake, "Saturday lake G to swing")
	key(sat, KEY_K)
	tick(sat, 2)
	check(sat.slot.snapshot(sat) == before and date_state(sat) == stamp, "Saturday G/T/L round trip keeps date")
	if venue(sat, "sat_go", "mall", 1):
		check(sat.life.place == "mall" and sat.on_date(), "Saturday mall route after lake")
	sat.free()

	var sun = sunday_pair()
	before = sun.slot.snapshot(sun)
	stamp = date_state(sun)
	sun.request("lake_open")
	tick(sun, 4)
	check(sun.lake != null and sun.life.panel == "lake" and sun.lake.actors.size() == 2, "Sunday click opens lake")
	leave_lake(sun, before, stamp, "Sunday click")
	key(sun, KEY_L)
	tick(sun, 4)
	check(sun.lake != null, "Sunday L opens lake")
	key(sun, KEY_G)
	tick(sun, 4)
	key(sun, KEY_T)
	tick(sun, 4)
	key(sun, KEY_L)
	tick(sun, 4)
	check(sun.lake != null, "Sunday G/T/L returns to lake")
	leave_lake(sun, before, stamp, "Sunday round trip")
	if venue(sun, "sun_go", "store"):
		check(sun.store.kind == "cafe" and sun.on_date(), "Sunday cafe route after lake")
	sun.free()

func blocked_cases() -> void:
	var solo = isolated()
	for id in ["sat_start", "wash", "out", "leave_alone"]:
		act(solo, id)
	check(solo.life.place == "street" and not solo.on_date() and not solo.can_swing(), "Saturday solo street")
	blocked_entry(solo, "solo cannot enter lake")
	solo.free()

	solo = isolated()
	act(solo, "sun_start")
	solo.request("sun_stay")
	for id in ["wash", "out", "leave_alone"]:
		act(solo, id)
	check(solo.life.place == "street" and not solo.on_date() and not solo.can_swing(), "Sunday solo street")
	blocked_entry(solo, "Sunday solo cannot enter lake")
	solo.free()

	var cross = saturday_pair()
	# FIXTURE: testing locks street walking, so place both bears on the roadway.
	var feet: Vector2 = cross.life.position
	feet.y = 418
	cross.life.position = feet
	var pal: Vector2 = cross.store.pal.feet
	pal.y = 418
	cross.store.pal.feet = pal
	check(cross.Traffic.in_road(cross.life.position.y) and not cross.can_swing(), "crossing hides lake entry")
	blocked_entry(cross, "crossing cannot enter lake")
	cross.free()

	var rush = saturday_pair()
	rush.request("sat_go")
	tick(rush, 8)
	check(rush.has_route or rush.walking, "Saturday rush started")
	check(not rush.can_swing(), "rush hides lake entry")
	blocked_entry(rush, "rushing cannot enter lake")
	rush.free()

	rush = sunday_pair()
	rush.request("sun_go")
	tick(rush, 8)
	check(rush.has_route or rush.walking, "Sunday rush started")
	check(not rush.can_swing(), "Sunday rush hides lake entry")
	blocked_entry(rush, "Sunday rushing cannot enter lake")
	rush.free()

	var phone = saturday_pair()
	key(phone, KEY_P)
	check(phone.phone.page != "" and not phone.can_swing(), "phone hides lake entry")
	blocked_entry(phone, "phone cannot enter lake")
	key(phone, KEY_P)
	check(phone.phone.page == "" and phone.can_swing(), "phone close restores entry")
	phone.free()

	var pause = saturday_pair()
	key(pause, KEY_ESCAPE)
	check(pause.paused and not pause.can_swing(), "pause hides lake entry")
	blocked_entry(pause, "pause cannot enter lake")
	key(pause, KEY_ESCAPE)
	check(not pause.paused and pause.can_swing(), "unpause restores entry")
	pause.free()

func mid_exit() -> void:
	var c = saturday_pair()
	var before: Dictionary = c.slot.snapshot(c)
	var stamp: Array = date_state(c)
	key(c, KEY_L)
	tick(c, 4)
	check(c.lake != null, "enter for mid-activity exits")
	if c.lake:
		key(c, KEY_1)
		key(c, KEY_E)
		tick(c, 8)
		check(c.lake.mode == "row" and c.lake.strokes >= 1, "rowing started")
		leave_lake(c, before, stamp, "mid row")
		key(c, KEY_L)
		tick(c, 4)
		key(c, KEY_2)
		tick(c, 3)
		key(c, KEY_E)
		tick(c, 8)
		check(c.lake != null and c.lake.mode == "fish" and c.lake.cast == "wait", "fishing started")
		leave_lake(c, before, stamp, "mid fish")
		key(c, KEY_L)
		tick(c, 4)
		key(c, KEY_3)
		tick(c, 3)
		key(c, KEY_E)
		tick(c, 8)
		check(c.lake != null and c.lake.mode == "feed" and c.lake.feeding, "feeding started")
		leave_lake(c, before, stamp, "mid feed")
		key(c, KEY_L)
		tick(c, 4)
		key(c, KEY_4)
		tick(c, 3)
		key(c, KEY_H)
		tick(c, 4)
		check(c.lake != null and c.lake.mode == "pose", "pose started")
		leave_lake(c, before, stamp, "mid pose")
	check(c.on_date() and c.life.place == "street" and wallets(c) == stamp.slice(0, 2), "after four mid exits still on date")
	c.free()

	c = sunday_pair()
	before = c.slot.snapshot(c)
	stamp = date_state(c)
	key(c, KEY_L)
	tick(c, 4)
	if c.lake:
		key(c, KEY_2)
		tick(c, 3)
		key(c, KEY_E)
		tick(c, 6)
		leave_lake(c, before, stamp, "Sunday mid fish")
	check(c.cafe_invited() and c.on_date(), "Sunday invitation remains")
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
	check(album._valid(LAKE) and not album._valid("../" + LAKE) and not album._valid("other-123.png"), "lake prefix is managed")
	check(Catalogue.location(LAKE) == "湖上合影   ·   第 6 天", "lake double-frame label")
	check(album.location(RIVER) == "滨河步道", "legacy river label")

	var c = saturday_pair()
	put_photo(RIVER, Color("7aa0b8"))
	put_photo(SWING, Color("d7efe8"))
	put_photo(KITE, Color("f0b089"))
	put_photo(LAKE, Color("6aa7c9"))
	var damaged := FileAccess.open(folder.path_join("lake-9999.png"), FileAccess.WRITE)
	damaged.store_string("not a photograph")
	damaged.close()
	var broken := FileAccess.open(folder.path_join("lake-2026-12-29T12-26-16-134-d6-m470.png"), FileAccess.WRITE)
	broken.store_string("broken lake photo")
	broken.close()
	open_album(c)
	check(c.phone.page == "album" and c.memories.picture != null, "mixed album opens")
	check(c.memories.names.size() == 4, "damaged lake files skipped, old photos kept")
	check(RIVER in c.memories.names and SWING in c.memories.names and KITE in c.memories.names, "old photos remain")
	check(LAKE in c.memories.names, "lake photo listed")
	pick(c, LAKE)
	check(c.memories.current() == LAKE and c.memories.caption().begins_with("第 6 天"), "lake photo readable")
	c.request("album_star")
	c.request("album_frame")
	check(LAKE in c.memories.stars and c.memories.framed == LAKE and c.memories.print_image != null, "favorite and pin lake")
	pick(c, RIVER)
	check(c.memories.current() == RIVER and c.memories.picture != null, "old photo still opens after damaged files")
	c.request("album_star")
	pick(c, KITE)
	c.request("album_star")
	c.request("album_filter")
	check(c.memories.only_stars and c.memories.names.size() == 3, "filter mixed favorites")
	c.request("album_filter")
	key(c, KEY_P)
	c.free()

	c = isolated()
	c.memories.restore(folder)
	c.memories.browse(folder)
	check(c.memories.framed == LAKE and LAKE in c.memories.stars and RIVER in c.memories.stars, "reload keeps mixed favorites and lake frame")
	c.free()

	var smashed := FileAccess.open(folder.path_join(LAKE), FileAccess.WRITE)
	smashed.store_string("framed lake photo broke")
	smashed.close()
	c = saturday_pair()
	open_album(c)
	check(c.memories.picture != null and RIVER in c.memories.names and LAKE not in c.memories.names, "damaged framed lake falls back to old photos")
	c.request("frame_album")
	check(c.memories.framed == "" or c.memories.framed != LAKE, "broken lake frame is released")
	key(c, KEY_P)
	c.free()
	put_photo(LAKE, Color("6aa7c9"))
	c = saturday_pair()
	open_album(c)
	pick(c, LAKE)
	check(LAKE in c.memories.names and c.memories.current() == LAKE, "repaired lake photo returns")
	if c.memories.framed != LAKE:
		c.request("album_frame")
	check(c.memories.framed == LAKE, "lake can be framed again after repair")
	key(c, KEY_P)
	c.free()

	c = night_home()
	var coins: int = c.life.coins
	var money: int = c.shift.money
	act(c, "nest_open")
	check(c.draft != null and c.life.panel == "nest", "FIXTURE nest opens at night")
	if c.draft:
		c.request("nest_photos")
		check(c.draft.page == "photos" and c.draft.gallery.names.size() == 4, "double frame sees mixed album")
		cycle_pair(c, 0, LAKE)
		cycle_pair(c, 1, RIVER)
		check(c.draft.pair[0] == LAKE and c.draft.pair[1] == RIVER, "load lake and old photo into double frame")
		check(c.draft.prints[0] != null and c.draft.prints[1] != null, "both prints loaded")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
		check(c.nest.pair == [LAKE, RIVER] and c.nest.complete(), "double frame saved")
		check(c.life.coins == coins and c.shift.money == money, "framing photos keeps both wallets")
		key(c, KEY_F2)
		check(c.slot.exists(), "checkpoint after double frame")
	c.free()

	c = isolated()
	key(c, KEY_F3)
	tick(c, 3)
	check(c.life.place == "night" and c.nest.pair == [LAKE, RIVER] and c.nest.complete(), "F3 keeps double frame")
	check(c.life.coins == 130 and c.shift.money == 18, "F3 reasserts both wallets")
	c.memories.restore(folder)
	check(RIVER in c.memories.stars and KITE in c.memories.stars, "F3 album still has mixed favorites")
	c.free()

func stills() -> void:
	var c = saturday_pair()
	c.set_process(true)
	await shot(c, "saturday_street_1120")
	key(c, KEY_L)
	tick(c, 4)
	await shot(c, "row_1120")
	if c.lake:
		key(c, KEY_2)
		tick(c, 3)
		await shot(c, "fish_1120")
		key(c, KEY_3)
		tick(c, 3)
		await shot(c, "feed_1120")
		key(c, KEY_4)
		tick(c, 3)
		await shot(c, "pose_1120")
		key(c, KEY_K)
		tick(c, 2)
	open_album(c)
	pick(c, LAKE)
	await shot(c, "album_lake_1120")
	pick(c, RIVER)
	await shot(c, "album_old_1120")
	key(c, KEY_P)
	c.free()

	c = sunday_pair()
	c.set_process(true)
	await shot(c, "sunday_street_1120")
	c.request("lake_open")
	tick(c, 4)
	await shot(c, "sunday_lake_1120")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("lake-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		shots = args[0]
		DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	weekend_entries()
	blocked_cases()
	mid_exit()
	album_and_frame()
	if graphical:
		await stills()

	print("LAKE WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	quit(1 if failures else 0)
