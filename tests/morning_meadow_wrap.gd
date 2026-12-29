extends "res://tests/morning_sunday.gd"
## T2 wrap checks. Isolated checkpoint and album only. FIXTURE marks prepared photos.
## Headless by default. With a window, pass -- OUTPUT for 1120×630 stills.

var shots := ""
var graphical := false
const RIVER := "river-2026-04-01T18-29-01-17.png"
const SWING := "swing-2026-12-29T12-20-10-128-d6-m470.png"
const KITE := "kite-2026-12-29T12-21-11-129-d6-m470.png"
const DISC := "disc-2026-12-29T12-22-12-130-d6-m470.png"
const PICNIC := "picnic-2026-12-29T12-23-13-131-d6-m470.png"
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
	check(c.can_swing(), "Saturday meadow and swing ready")
	return c

func sunday_pair():
	var c = isolated()
	act(c, "sun_start")
	c.request("sun_yes")
	for id in ["wash", "out", "leave_pair"]:
		act(c, id)
	check(c.life.day == 7 and c.on_date() and c.cafe_invited() and c.life.place == "street", "Sunday pair street")
	check(c.can_swing(), "Sunday meadow and swing ready")
	return c

func date_state(c) -> Array:
	return [c.life.coins, c.shift.money, c.life.minutes, c.life.place, c.on_date(),
		c.life.flags.get("bubu_date", false), c.life.flags.get("sunday_invite", ""),
		c.life.position, c.life.needs.duplicate(), c.breakfast.needs.duplicate()]

func blocked_entry(c, why: String) -> void:
	key(c, KEY_T)
	key(c, KEY_G)
	c.request("meadow_open")
	c.request("swing_open")
	tick(c, 3)
	check(not c.meadow and not c.swing and c.life.panel == "", why)

func enter_keys(c, day_label: String) -> void:
	var before: Dictionary = c.slot.snapshot(c)
	var stamp: Array = date_state(c)
	key(c, KEY_T)
	tick(c, 4)
	check(c.meadow != null and c.life.panel == "meadow" and c.meadow.actors.size() == 2, day_label + " T opens meadow")
	key(c, KEY_K)
	tick(c, 2)
	check(not c.park_visit and c.life.panel == "" and c.can_swing(), day_label + " K returns to street")
	check(c.slot.snapshot(c) == before and date_state(c) == stamp, day_label + " meadow exit keeps date")
	key(c, KEY_G)
	tick(c, 4)
	check(c.swing != null and c.life.panel == "swing" and c.swing.actors.size() == 2, day_label + " G opens swing")
	key(c, KEY_K)
	tick(c, 2)
	check(not c.park_visit and c.life.panel == "" and c.can_swing(), day_label + " swing returns to street")
	check(c.slot.snapshot(c) == before and date_state(c) == stamp, day_label + " swing exit keeps date")

func weekend_entries() -> void:
	var sat = saturday_pair()
	enter_keys(sat, "Saturday")
	check(sat.meadow == null, "Saturday still on street")
	if venue(sat, "sat_go", "mall", 1):
		check(sat.life.place == "mall" and sat.on_date(), "Saturday mall route after park")
	sat.free()

	var sun = sunday_pair()
	enter_keys(sun, "Sunday")
	if venue(sun, "sun_go", "store"):
		check(sun.store.kind == "cafe" and sun.on_date(), "Sunday cafe route after park")
	sun.free()

func blocked_cases() -> void:
	var solo = isolated()
	for id in ["sat_start", "wash", "out", "leave_alone"]:
		act(solo, id)
	check(solo.life.place == "street" and not solo.on_date() and not solo.can_swing(), "Saturday solo street")
	blocked_entry(solo, "solo cannot enter park")
	solo.free()

	solo = isolated()
	act(solo, "sun_start")
	solo.request("sun_stay")
	for id in ["wash", "out", "leave_alone"]:
		act(solo, id)
	check(solo.life.place == "street" and not solo.on_date() and not solo.can_swing(), "Sunday solo street")
	blocked_entry(solo, "Sunday solo cannot enter park")
	solo.free()

	var rush = saturday_pair()
	rush.request("sat_go")
	tick(rush, 8)
	check(rush.has_route or rush.walking, "Saturday rush started")
	check(not rush.can_swing(), "rush hides park entry")
	blocked_entry(rush, "rushing cannot enter park")
	rush.free()

	rush = sunday_pair()
	rush.request("sun_go")
	tick(rush, 8)
	check(rush.has_route or rush.walking, "Sunday rush started")
	check(not rush.can_swing(), "Sunday rush hides park entry")
	blocked_entry(rush, "Sunday rushing cannot enter park")
	rush.free()

	var phone = saturday_pair()
	key(phone, KEY_P)
	check(phone.phone.page != "" and not phone.can_swing(), "phone hides park entry")
	blocked_entry(phone, "phone cannot enter park")
	key(phone, KEY_P)
	check(phone.phone.page == "" and phone.can_swing(), "phone close restores entry")
	phone.free()

	var pause = saturday_pair()
	key(pause, KEY_ESCAPE)
	check(pause.paused and not pause.can_swing(), "pause hides park entry")
	blocked_entry(pause, "pause cannot enter park")
	key(pause, KEY_ESCAPE)
	check(not pause.paused and pause.can_swing(), "unpause restores entry")
	pause.free()

func switch_and_keep() -> void:
	var c = saturday_pair()
	var before: Dictionary = c.slot.snapshot(c)
	var stamp: Array = date_state(c)
	key(c, KEY_T)
	tick(c, 4)
	check(c.meadow != null, "re-enter meadow")
	if c.meadow:
		key(c, KEY_2)
		tick(c, 2)
		check(c.meadow.photo_kind == "disc", "switch to disc")
		key(c, KEY_3)
		tick(c, 2)
		check(c.meadow.photo_kind == "picnic", "switch to picnic")
		key(c, KEY_1)
		tick(c, 2)
		check(c.meadow.photo_kind == "kite", "switch back to kite")
		key(c, KEY_G)
		tick(c, 4)
		check(c.swing != null and not c.meadow, "meadow G to swing")
		key(c, KEY_T)
		tick(c, 4)
		check(c.meadow != null and not c.swing, "swing T to meadow")
		key(c, KEY_ESCAPE)
		tick(c, 2)
		check(not c.park_visit and c.life.panel == "", "Esc leaves park")
	check(c.slot.snapshot(c) == before and date_state(c) == stamp, "repeated switching keeps wallets, time and route")
	key(c, KEY_T)
	tick(c, 3)
	key(c, KEY_K)
	check(c.can_swing() and c.on_date() and c.life.place == "street", "second visit still on the same date")
	check(date_state(c) == stamp, "second visit still keeps wallets and time")
	c.free()

	c = sunday_pair()
	stamp = date_state(c)
	before = c.slot.snapshot(c)
	key(c, KEY_T)
	tick(c, 4)
	if c.meadow:
		key(c, KEY_3)
		key(c, KEY_2)
		key(c, KEY_G)
		tick(c, 4)
		key(c, KEY_T)
		tick(c, 4)
		key(c, KEY_K)
	check(c.slot.snapshot(c) == before and date_state(c) == stamp, "Sunday switching keeps wallets, time and cafe route")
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
	check(album._valid(KITE) and album._valid(DISC) and album._valid(PICNIC), "meadow prefixes are managed")
	check(not album._valid("../" + KITE) and not album._valid("other-123.png"), "reject unmanaged names")
	check(Catalogue.location(KITE) == "一起放风筝   ·   第 6 天", "kite double-frame label")
	check(Catalogue.location(DISC) == "草地飞盘   ·   第 6 天", "disc double-frame label")
	check(Catalogue.location(PICNIC) == "双熊野餐   ·   第 6 天", "picnic double-frame label")
	check(album.location(RIVER) == "滨河步道", "legacy river label")

	var c = saturday_pair()
	put_photo(RIVER, Color("7aa0b8"))
	put_photo(SWING, Color("d7efe8"))
	put_photo(KITE, Color("f0b089"))
	put_photo(DISC, Color("8fbf7a"))
	put_photo(PICNIC, Color("e7c27a"))
	var damaged := FileAccess.open(folder.path_join("kite-9999.png"), FileAccess.WRITE)
	damaged.store_string("not a photograph")
	damaged.close()
	var broken := FileAccess.open(folder.path_join("disc-2026-12-29T12-24-14-132-d6-m470.png"), FileAccess.WRITE)
	broken.store_string("broken meadow photo")
	broken.close()
	open_album(c)
	check(c.phone.page == "album" and c.memories.picture != null, "mixed album opens")
	check(c.memories.names.size() == 5, "damaged meadow files skipped, old photos kept")
	check(RIVER in c.memories.names and SWING in c.memories.names, "legacy and swing photos remain")
	check(KITE in c.memories.names and DISC in c.memories.names and PICNIC in c.memories.names, "three meadow photos listed")
	pick(c, KITE)
	check(c.memories.current() == KITE and c.memories.caption().begins_with("第 6 天"), "kite photo readable")
	c.request("album_star")
	c.request("album_frame")
	check(KITE in c.memories.stars and c.memories.framed == KITE and c.memories.print_image != null, "favorite and pin kite")
	pick(c, RIVER)
	check(c.memories.current() == RIVER and c.memories.picture != null, "old photo still opens after damaged files")
	c.request("album_star")
	pick(c, DISC)
	c.request("album_star")
	pick(c, PICNIC)
	c.request("album_star")
	c.request("album_filter")
	check(c.memories.only_stars and c.memories.names.size() == 4, "filter mixed favorites")
	c.request("album_filter")
	pick(c, PICNIC)
	c.request("album_frame")
	check(c.memories.framed == PICNIC, "replace phone frame with picnic")
	key(c, KEY_P)
	c.free()

	c = isolated()
	c.memories.restore(folder)
	c.memories.browse(folder)
	check(c.memories.framed == PICNIC and PICNIC in c.memories.stars and KITE in c.memories.stars, "reload keeps mixed favorites and frame")
	check(RIVER in c.memories.stars and DISC in c.memories.stars, "reload keeps old and disc favorites")
	c.free()

	c = night_home()
	act(c, "nest_open")
	check(c.draft != null and c.life.panel == "nest", "FIXTURE nest opens at night")
	if c.draft:
		c.request("nest_photos")
		check(c.draft.page == "photos" and c.draft.gallery.names.size() == 5, "double frame sees mixed album")
		cycle_pair(c, 0, KITE)
		cycle_pair(c, 1, PICNIC)
		check(c.draft.pair[0] == KITE and c.draft.pair[1] == PICNIC, "load kite and picnic into double frame")
		check(c.draft.prints[0] != null and c.draft.prints[1] != null, "both meadow prints loaded")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
		check(c.nest.pair == [KITE, PICNIC] and c.nest.complete(), "double frame saved")
		check(c.life.coins == 130, "framing photos costs nothing")
		key(c, KEY_F2)
		check(c.slot.exists(), "checkpoint after double frame")
	c.free()

	c = isolated()
	key(c, KEY_F3)
	tick(c, 3)
	check(c.life.place == "night" and c.nest.pair == [KITE, PICNIC] and c.nest.complete(), "reload keeps double frame")
	check(c.life.coins == 130, "reload keeps wallet after framing")
	c.memories.restore(folder)
	check(c.memories.framed == PICNIC and RIVER in c.memories.stars, "reload keeps phone frame beside old favorite")
	c.free()

func stills() -> void:
	var c = saturday_pair()
	c.set_process(true)
	await shot(c, "street_1120")
	key(c, KEY_T)
	tick(c, 4)
	await shot(c, "kite_1120")
	if c.meadow:
		key(c, KEY_2)
		tick(c, 3)
		await shot(c, "disc_1120")
		key(c, KEY_3)
		tick(c, 3)
		await shot(c, "picnic_1120")
		key(c, KEY_K)
		tick(c, 2)
	open_album(c)
	pick(c, KITE)
	await shot(c, "album_kite_1120")
	pick(c, RIVER)
	await shot(c, "album_old_1120")
	key(c, KEY_P)
	c.free()

	c = night_home()
	c.set_process(true)
	act(c, "nest_open")
	if c.draft:
		c.request("nest_photos")
		await shot(c, "nest_1120")
	c.free()

	c = sunday_pair()
	c.set_process(true)
	await shot(c, "sunday_street_1120")
	key(c, KEY_G)
	tick(c, 4)
	await shot(c, "sunday_swing_1120")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("meadow-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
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
	switch_and_keep()
	album_and_frame()
	if graphical:
		await stills()

	print("MEADOW WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	quit(1 if failures else 0)
