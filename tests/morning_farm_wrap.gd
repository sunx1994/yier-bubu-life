extends "res://tests/morning_farm.gd"
## AC wrap checks. Isolated checkpoint, album and stills only.
## Headless by default. Windowed stills stay outside the project.

const Looks = preload("res://scripts/morning/closet/looks.gd")
const Journal = preload("res://scripts/morning/diary/journal.gd")
const HATS := {"yier": [1, 1, 1, 1, 0], "bubu": [2, 2, 2, 2, 0]}
const PLANT := Vector2(9.5, 2.25)

func dress(c) -> void:
	c.life.souvenirs.closet = {"yier": HATS.yier.duplicate(), "bubu": HATS.bubu.duplicate()}

func hats_on(c) -> bool:
	var looks := Looks.read(c.life)
	return looks.size() == 2 and looks[0] == HATS.yier and looks[1] == HATS.bubu

func pots_of(c) -> Array:
	return Plot.new(c.life).pots.duplicate()

func basket_of(c) -> Array:
	return Plot.new(c.life).basket.duplicate()

func shop_of(c) -> Till:
	return Till.new(c.life)

func journal_farm(c, day: int):
	return Journal.book(c.life).days.get(day, {}).get("farm", [])

func wake_home(day := 1):
	var c = isolated()
	c.life.day = day
	act(c, "wake_pair")
	check(c.life.place == "home" and c.can_pet(), "H after wake")
	return c

func saturday_home():
	var c = isolated()
	act(c, "sat_start")
	check(c.life.day == 6 and c.life.place == "home" and c.can_pet(), "Saturday home")
	return c

func set_layout(c, expanded: bool) -> void:
	if c.flat.expanded != expanded:
		key(c, KEY_F6)
		tick(c, 8)
	check(c.flat.expanded == expanded, "layout " + ("expanded" if expanded else "original"))

func move_plant(c) -> void:
	c.life.plant = true
	c.flat.setup(c.life)
	var coins: int = c.life.coins
	act(c, "nest_open")
	check(c.draft != null, "nest opens")
	c.request("nest_board")
	var s = c.draft
	var e = s.editor
	var to: Vector2 = e.view() * (c.flat.screen(PLANT) + Vector2(0, -40))
	e.begin(c, s, "nest_tray_plant", Vector2(250, 645))
	e.aim(c, s, to)
	e.drop(c, s, to)
	check(c.draft.points.get("plant") == PLANT, "plant preview " + c.draft.editor.warning)
	for id in ["nest_review", "nest_yes", "nest_back"]:
		c.request(id)
	tick(c, 8)
	check(c.draft == null and c.flat.positions.get("plant") == PLANT, "plant moved")
	check(c.life.coins == coins, "moving furniture costs nothing")

func open_farm(c) -> void:
	key(c, KEY_H)
	check(c.garden != null and c.life.panel == "farm", "H opens balcony")

func leave_farm(c) -> void:
	key(c, KEY_K)
	tick(c, 4)
	check(c.garden == null and c.life.panel == "", "K leaves balcony")

func sow_only(c, crop: Key) -> void:
	key(c, crop)
	do_step(c, KEY_E, "sow")
	check(c.garden.level(c.garden.selected) == 1, "dry seedling")

func sow_water(c, crop: Key) -> void:
	sow_only(c, crop)
	do_step(c, KEY_E, "water")
	check(c.garden.level(c.garden.selected) == 2, "watered today")

func harvest_one(c, crop: Key) -> void:
	key(c, crop)
	check(c.garden.level(c.garden.selected) == 3, "ripe pot")
	key(c, KEY_E)
	tick(c, 132)
	check(c.garden.level(c.garden.selected) == 0 and c.garden.basket[c.garden.selected] >= 2, "picked two")

func dismiss_sunday(c) -> void:
	for i in 400:
		if c.inviting == "ask":
			break
		tick(c, 1)
	if c.inviting == "ask":
		act(c, "sun_later")
	tick(c, 8)
	check(c.inviting == "" and c.can_pet(), "Sunday invite dismissed")

func overnight_home(c) -> void:
	act(c, "wash")
	act(c, "out")
	act(c, "leave_pair")
	check(venue(c, "sat_home", "night"), "Saturday night home")
	act(c, "sleep")
	act(c, "next")
	act(c, "wake_pair")
	dismiss_sunday(c)
	check(c.life.day == 7 and c.life.place == "home", "Sunday morning")

func furniture_keys() -> void:
	for expanded in [false, true]:
		var c = wake_home()
		set_layout(c, expanded)
		move_plant(c)
		key(c, KEY_H)
		check(c.garden != null and c.life.panel == "farm", "H after furniture")
		key(c, KEY_B)
		check(c.garden != null and c.family == null, "farm blocks B")
		leave_farm(c)
		key(c, KEY_B)
		check(c.family != null and c.garden == null, "B after furniture")
		key(c, KEY_H)
		check(c.family != null and c.garden == null, "pets block H")
		key(c, KEY_ESCAPE)
		tick(c, 4)
		key(c, KEY_Q)
		check(c.agenda_page == "choose", "Q after furniture")
		key(c, KEY_H)
		check(c.garden == null and c.agenda_page == "choose", "agenda blocks H")
		key(c, KEY_ESCAPE)
		key(c, KEY_I)
		tick(c, 8)
		check(c.closet != null, "I after furniture")
		key(c, KEY_H)
		check(c.closet != null and c.garden == null, "closet blocks H")
		key(c, KEY_ESCAPE)
		tick(c, 12)
		act(c, "wash")
		check(c.life.flags.has("wash") and c.can_pet(), "wash after furniture")
		check(c.life.coins == 50 and c.flat.positions.get("plant") == PLANT, "furniture keeps wallet")
		c.free()

func pause_water() -> void:
	var c = wake_home()
	open_farm(c)
	sow_only(c, KEY_1)
	key(c, KEY_E)
	check(c.garden.action == "water", "watering starts")
	tick(c, 30)
	var t: float = c.garden.t
	key(c, KEY_PAUSE)
	check(c.paused and c.garden != null, "pause during watering")
	tick(c, 50)
	check(c.garden.t == t and c.garden.action == "water", "pause freezes watering")
	key(c, KEY_K)
	check(c.paused and c.garden != null and c.garden.t == t, "paused K stays in garden")
	key(c, KEY_PAUSE)
	check(not c.paused, "pause closes")
	tick(c, 150)
	check(c.garden.action == "" and c.garden.level(0) == 2, "watering finishes after pause")
	leave_farm(c)
	check(pots_of(c) == [1, 0, 0] and c.life.coins == 50, "pause keeps watered pot")
	c.free()

func hotel_split_pots() -> void:
	var c = saturday_home()
	dress(c)
	open_farm(c)
	sow_water(c, KEY_1)
	sow_only(c, KEY_2)
	leave_farm(c)
	check(pots_of(c) == [6, -1, 0], "Saturday one watered, one dry")
	act(c, "wash")
	act(c, "out")
	act(c, "leave_pair")
	var other: int = c.shift.money
	if not pair_metro_plaza(c) or not ride_to_shore(c):
		c.free()
		return
	check(c.life.coins == 27, "Saturday shore fare")
	hotel_key(c, KEY_J, "desk")
	hotel_key(c, KEY_E, "preview")
	hotel_key(c, KEY_E, "room")
	check(c.life.coins == 15, "Saturday hotel bill")
	hotel_key(c, KEY_E, "sunset")
	hotel_key(c, KEY_E, "night")
	c.life.lease = true
	hotel_key(c, KEY_E, "sleep")
	tick(c, 550)
	check(c.life.day == 7 and c.life.minutes == 450, "Sunday dawn")
	hotel_key(c, KEY_E, "morning")
	hotel_key(c, KEY_E, "out")
	key(c, KEY_K)
	if not wait_street(c):
		c.free()
		return
	check(c.life.day == 7 and c.on_date() and c.life.coins == 7, "Sunday street after rent")
	check(venue(c, "sat_home", "night"), "Sunday home")
	open_farm(c)
	check(c.garden.level(0) == 3 and c.garden.level(1) == 1 and c.garden.level(2) == 0, "only watered tomato ripe")
	key(c, KEY_2)
	check(c.garden.level(1) == 1, "dry carrot still waiting")
	key(c, KEY_E)
	check(c.garden.action == "water" and basket_of(c) == [0, 0, 0], "dry carrot waters instead of harvest")
	tick(c, 150)
	check(c.garden.level(1) == 2 and basket_of(c) == [0, 0, 0], "Sunday watering still cannot harvest")
	harvest_one(c, KEY_1)
	check(basket_of(c) == [2, 0, 0] and pots_of(c) == [0, 7, 0], "only watered pot harvested")
	leave_farm(c)
	check(c.life.coins == 7 and c.shift.money == other and hats_on(c), "hotel return keeps wallets and clothes")
	c.free()

func service_guest(c, i: int) -> void:
	var s = c.baristas
	key(c, KEY_E)
	key(c, KEY_E)
	tick(c, 95)
	check(s.phase == "order" and s.ledger.scores.size() == i, "guest order")
	key(c, KEY_1 + s.guest)
	tick(c, 45)
	check(s.phase == "pour" and s.exact(), "pour window")
	key(c, KEY_E)
	tick(c, 95)
	check(s.phase == "art" and s.precise, "handoff")
	key(c, KEY_1 + s.wish())
	tick(c, 152)
	check(s.phase == "serve", "finished art")
	key(c, KEY_E)
	key(c, KEY_E)
	tick(c, 110)
	check(s.phase == "thanks" and s.ledger.scores.size() == i + 1, "happy customer")

func shop_batches() -> void:
	var c = saturday_home()
	dress(c)
	open_farm(c)
	sow_water(c, KEY_3)
	leave_farm(c)
	overnight_home(c)
	open_farm(c)
	harvest_one(c, KEY_3)
	check(basket_of(c) == [0, 0, 2], "Sunday two berries")
	do_step(c, KEY_N, "send")
	check(basket_of(c) == [0, 0, 1] and shop_of(c).stock[2] == 1 and shop_of(c).farm_stock == 1, "first home delivery")
	do_step(c, KEY_N, "send")
	check(basket_of(c) == [0, 0, 0] and shop_of(c).stock[2] == 2 and shop_of(c).farm_stock == 2, "second home delivery")
	check(not Till.traded_today(c.life), "home delivery is not a shop visit")
	leave_farm(c)
	act(c, "wash")
	act(c, "out")
	act(c, "leave_pair")
	check(c.can_open_shop(), "Sunday street can shop")
	key(c, KEY_N)
	check(c.baristas != null, "N opens shop")
	var coins: int = c.life.coins
	var other: int = c.shift.money
	key(c, KEY_P)
	key(c, KEY_3)
	key(c, KEY_E)
	check(c.baristas.ledger.stock == [0, 0, 3] and c.baristas.ledger.farm_stock == 2, "bought berry mixes with farm stock")
	check(c.life.coins == coins - 2, "bought one berry")
	key(c, KEY_P)
	key(c, KEY_R)
	key(c, KEY_E)
	check(c.baristas.ledger.need() == [0, 0, 0], "beans and milk filled")
	check(c.baristas.ledger.stock[2] == 3 and c.baristas.ledger.farm_stock == 2, "mixed stock ready")
	service_guest(c, 0)
	key(c, KEY_K)
	check(c.baristas.phase == "close", "early close preview")
	key(c, KEY_E)
	check(c.baristas.phase == "receipt" and c.baristas.ledger.paid == 1, "early close paid")
	var after_close: int = c.life.coins
	var after_other: int = c.shift.money
	key(c, KEY_K)
	tick(c, 12)
	check(c.baristas == null, "left after early close")
	key(c, KEY_N)
	check(c.baristas != null and c.baristas.ledger.scores.size() == 1, "reopen keeps first cup")
	check(c.life.coins == after_close and c.shift.money == after_other, "reopen does not repay")
	check(c.baristas.ledger.farm_stock == 2 and c.baristas.ledger.stock[2] == 3, "reopen keeps mixed berries")
	service_guest(c, 1)
	check(c.baristas.ledger.farm_used and c.baristas.ledger.farm_stock == 1, "berry milk uses farm stock first")
	service_guest(c, 2)
	key(c, KEY_E)
	key(c, KEY_E)
	check(c.baristas.ledger.scores.size() == 3 and c.baristas.ledger.paid == 3, "finish remaining cups")
	var settled_coins: int = c.life.coins
	var settled_other: int = c.shift.money
	var stock: Array = shop_of(c).stock.duplicate()
	var farm_left: int = shop_of(c).farm_stock
	key(c, KEY_K)
	tick(c, 12)
	check(venue(c, "sat_home", "night"), "Sunday home after shop")
	key(c, KEY_F2)
	check(c.slot.exists(), "saved after shop")
	c.free()
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://tests/morning_farm_wrap.gd", "--", "shop-load", path, folder,
		str(settled_coins), str(settled_other), str(stock[0]), str(stock[1]), str(stock[2]), str(farm_left)
	]), out, true)
	for line in out:
		print(str(line).strip_edges())
	check(code == 0, "new process reloads shop save")

func shop_load(coins: int, other: int, a: int, b: int, d: int, farm_left: int) -> void:
	var c = isolated()
	key(c, KEY_F3)
	tick(c, 8)
	check(c.life.place == "night" and c.life.day == 7, "restart Sunday night")
	check(c.life.coins == coins and c.shift.money == other, "restart keeps both wallets")
	check(shop_of(c).stock == [a, b, d] and shop_of(c).farm_stock == farm_left, "restart keeps mixed stock")
	check(basket_of(c) == [0, 0, 0] and hats_on(c), "restart keeps empty basket and clothes")
	c.free()

func click_need(c, id: String, why: String) -> bool:
	var ok: bool = await tap(c, id)
	check(ok, why)
	return ok

func click_home() -> void:
	for expanded in [false, true]:
		var c = wake_home()
		c.set_process(true)
		set_layout(c, expanded)
		move_plant(c)
		await shot(c, ("home_exp_" if expanded else "home_old_") + "1120")
		if await click_need(c, "farm_open", "click balcony"):
			check(c.garden != null and c.life.panel == "farm", "click opens balcony")
			for i in 8:
				c.queue_redraw()
				await process_frame
			await click_need(c, "farm_back", "click leave balcony")
			tick(c, 4)
		if c.garden:
			key(c, KEY_K)
			tick(c, 4)
		if await click_need(c, "pet_open", "click pets"):
			check(c.family != null, "click opens pets")
			for i in 8:
				c.queue_redraw()
				await process_frame
			await click_need(c, "pet_back", "click leave pets")
			tick(c, 4)
		if c.family:
			key(c, KEY_ESCAPE)
			tick(c, 4)
		if await click_need(c, "plan_open", "click agenda"):
			check(c.agenda_page == "choose", "click opens agenda")
			await click_need(c, "plan_close", "click close agenda")
		if await click_need(c, "style_open", "click closet"):
			check(c.closet != null and c.garden == null, "click closet only")
			key(c, KEY_ESCAPE)
			tick(c, 12)
		if await click_need(c, "wash", "click wash"):
			for i in 600:
				if c.life.flags.has("wash"):
					break
				tick(c, 1)
				await process_frame
			check(c.life.flags.has("wash") and c.garden == null, "click wash only")
		c.free()

func live_name(prefix: String) -> String:
	var found := ""
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(prefix) and file.ends_with(".png"):
			found = file
	return found

func snap_garden(c) -> String:
	for i in 40:
		if c.farm_view and c.farm_view.age >= .25 and c.farm_view.flash <= 0.:
			break
		tick(c, 1)
		if graphical:
			await process_frame
	var before := live_name("garden-")
	key(c, KEY_C)
	tick(c, 4)
	await process_frame
	await RenderingServer.frame_post_draw
	var name := ""
	if c.farm_view:
		name = c.farm_view.saved_basename
	if name == "":
		name = live_name("garden-")
	check(name != "" and name != before and name.begins_with("garden-"), "live garden photo")
	if name != "":
		var image := Image.new()
		check(image.load(folder.path_join(name)) == OK and image.get_size() == Vector2i(1280, 720), "garden is 1280x720")
	return name

func photo_load(first: String, second: String) -> void:
	var c = isolated()
	key(c, KEY_F3)
	tick(c, 8)
	check(c.life.place == "night" and c.life.day == 6, "restart keeps Saturday night")
	var entry: Array = journal_farm(c, 6)
	check(entry.size() >= 1 and entry[0] == "water", "restart keeps diary text")
	check(c.Pages.picture(c, "farm", entry) == null, "deleted photos leave diary text")
	check(not FileAccess.file_exists(folder.path_join(first)) and not FileAccess.file_exists(folder.path_join(second)), "temp photos stay deleted")
	check(pots_of(c) == [6, 0, 0] and hats_on(c), "restart keeps watered pot and clothes")
	c.free()

func live_photos() -> void:
	if not graphical:
		check(true, "headless skips live photos")
		return
	var c = saturday_home()
	dress(c)
	open_farm(c)
	sow_water(c, KEY_1)
	c.testing = false
	c.set_process(true)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	var first := await snap_garden(c)
	key(c, KEY_V)
	tick(c, 20)
	var second := await snap_garden(c)
	check(first != "" and second != "" and first != second, "two garden photos")
	check(journal_farm(c, 6).size() == 2 and journal_farm(c, 6)[1] == second, "diary keeps last photo")
	leave_farm(c)
	c.testing = true
	c.set_process(false)
	root.size = Vector2i(1120, 630)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	act(c, "wash")
	act(c, "out")
	act(c, "leave_pair")
	check(venue(c, "sat_home", "night"), "photo night home")
	c.memories.restore(folder)
	key(c, KEY_P)
	c.request("phone_album")
	tick(c, 8)
	check(first in c.memories.names and second in c.memories.names, "album lists both garden photos")
	for name in [first, second]:
		for i in 12:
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
		cycle_pair(c, 0, first)
		cycle_pair(c, 1, second)
		if c.draft.pair == [second, first]:
			c.request("nest_reverse")
		check(c.draft.pair == [first, second], "frame takes both garden photos")
		check(Catalogue.location(first).begins_with("阳台小农场"), "garden frame label")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
	check(c.life.souvenirs.get("nest", {}).get("pair", []) == [first, second], "double frame saved")
	key(c, KEY_F2)
	check(c.slot.exists(), "saved with photos")
	DirAccess.remove_absolute(folder.path_join(first))
	DirAccess.remove_absolute(folder.path_join(second))
	c.free()
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://tests/morning_farm_wrap.gd", "--", "photo-load", path, folder, first, second
	]), out, true)
	for line in out:
		print(str(line).strip_edges())
	check(code == 0, "new process reloads after photo delete")

func launcher_switch() -> void:
	if not graphical:
		return
	var scratch := folder.path_join("launcher")
	DirAccess.make_dir_recursive_absolute(scratch)
	var app = load("res://launcher.tscn").instantiate()
	app.get_node("Session").child_entered_tree.connect(func(game):
		if game.scene_file_path == "res://morning.tscn":
			game.slot.path = scratch.path_join("pair.bin")
			game.album = scratch
		elif game.scene_file_path == "res://main.tscn":
			game.save_path = scratch.path_join("classic.bin")
	)
	root.add_child(app)
	await process_frame
	await process_frame
	var enter := InputEventKey.new()
	enter.keycode = KEY_1
	enter.pressed = true
	root.push_input(enter, true)
	enter.pressed = false
	root.push_input(enter, true)
	var deadline := Time.get_ticks_msec() + 15000
	while app.morning == null and Time.get_ticks_msec() < deadline:
		await process_frame
	var duo = app.morning
	check(duo != null, "launcher opens the pair")
	if duo == null:
		app.free()
		return
	duo.testing = true
	duo.set_process(false)
	duo.slot.path = scratch.path_join("pair.bin")
	duo.album = scratch
	act(duo, "wake_pair")
	key(duo, KEY_H)
	key(duo, KEY_1)
	key(duo, KEY_E)
	tick(duo, 185)
	key(duo, KEY_E)
	check(duo.garden != null and duo.garden.action == "water", "launcher starts watering")
	tick(duo, 30)
	var t: float = duo.garden.t
	var f1 := InputEventKey.new()
	f1.keycode = KEY_F1
	f1.pressed = true
	root.push_input(f1, true)
	f1.pressed = false
	root.push_input(f1, true)
	await process_frame
	await process_frame
	check(app.active == -1 and not duo.is_inside_tree(), "F1 leaves farm to chooser")
	var resume := InputEventKey.new()
	resume.keycode = KEY_1
	resume.pressed = true
	root.push_input(resume, true)
	resume.pressed = false
	root.push_input(resume, true)
	await process_frame
	await process_frame
	check(app.morning == duo and duo.garden != null and duo.garden.action == "water", "F1 return keeps watering")
	check(duo.garden.t == t, "F1 return keeps watering progress")
	tick(duo, 150)
	check(duo.garden.action == "" and duo.garden.level(0) == 2, "watering continues after F1")
	app.free()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and args[0] == "shop-load":
		if args.size() < 9:
			printerr("shop-load requires a save path, album, two balances and four stock counts")
			quit(2)
			return
		path = args[1]
		folder = args[2]
		shop_load(int(args[3]), int(args[4]), int(args[5]), int(args[6]), int(args[7]), int(args[8]))
		print("FARM SHOP LOAD ", checks, " checks, ", failures, " failures.")
		quit(1 if failures else 0)
		return
	if args.size() >= 5 and args[0] == "photo-load":
		path = args[1]
		folder = args[2]
		photo_load(args[3], args[4])
		print("FARM PHOTO LOAD ", checks, " checks, ", failures, " failures.")
		quit(1 if failures else 0)
		return
	folder = OS.get_temp_dir().path_join("farm-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	furniture_keys()
	pause_water()
	hotel_split_pots()
	shop_batches()
	if graphical:
		await click_home()
		await live_photos()
		await launcher_switch()

	print("FARM WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
