extends "res://tests/morning_pets.gd"
## AB wrap checks. Isolated checkpoint, album and stills only.
## Headless by default. Windowed stills stay outside the project.

const Register = preload("res://scripts/morning/roastery/ledger.gd")
const Looks = preload("res://scripts/morning/closet/looks.gd")
const Journal = preload("res://scripts/morning/diary/journal.gd")
const HATS := {"yier": [1, 1, 1, 1, 0], "bubu": [2, 2, 2, 2, 0]}
const PLANT := Vector2(9.5, 2.25)

func plant_stock(c) -> void:
	c.life.souvenirs.roastery = {
		"day": c.life.day, "spent": 12, "stock": [1, 0, 0],
		"scores": [2, 2, 2], "visits": [1, 1, 1]
	}

func stock_of(c) -> Array:
	return Register.new(c.life).stock.duplicate()

func dress(c) -> void:
	c.life.souvenirs.closet = {"yier": HATS.yier.duplicate(), "bubu": HATS.bubu.duplicate()}

func hats_on(c) -> bool:
	var looks := Looks.read(c.life)
	return looks.size() == 2 and looks[0] == HATS.yier and looks[1] == HATS.bubu

func journal_pet(c, day: int):
	return Journal.book(c.life).days.get(day, {}).get("pet", [])

func wake_home(day := 1):
	var c = isolated()
	c.life.day = day
	act(c, "wake_pair")
	check(c.life.place == "home" and c.can_pet(), "B after wake")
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

func adopt_puppy(c) -> void:
	key(c, KEY_B)
	check(c.family != null and c.life.panel == "pets", "B opens pets")
	key(c, KEY_2)
	key(c, KEY_E)
	check(c.life.souvenirs.pet.kind == "dog" and c.life.souvenirs.pet.name == "团子", "adopt puppy")

func leave_pets(c) -> void:
	key(c, KEY_K)
	tick(c, 4)
	check(c.family == null and c.life.panel == "", "leave pets")

func care_day(c) -> void:
	key(c, KEY_F)
	tick(c, 225)
	key(c, KEY_E)
	tick(c, 176)
	key(c, KEY_P)
	tick(c, 210)
	key(c, KEY_S)
	tick(c, 8)
	var p: Dictionary = c.life.souvenirs.pet
	check(p.days >= 1 and p.bond == 4 and p.asleep and p.mask == 15, "full care day")

func wait_ready(c) -> void:
	for i in 40:
		if c.pet_view and c.pet_view.age >= c.pet_view.ready_time and c.pet_view.flash <= 0.:
			return
		tick(c, 1)
		if graphical:
			await process_frame

func puppy_route() -> void:
	var c = wake_home()
	plant_stock(c)
	dress(c)
	var stock := stock_of(c)
	var coins: int = c.life.coins
	var minutes: int = c.life.minutes
	adopt_puppy(c)
	care_day(c)
	leave_pets(c)
	check(c.companion != null and c.companion.kind == "dog" and c.companion.action == "sleep", "puppy naps in room")
	check(c.life.coins == coins and c.life.minutes == minutes and stock_of(c) == stock, "care keeps wallets, time and stock")
	check(hats_on(c) and journal_pet(c, 1)[0] == "dog" and journal_pet(c, 1)[2] == "adopt", "diary keeps first puppy event")
	c.family = PetFamily.new(c.life)
	c.family.remember_photo(c.life, "puppy-safe-d1-m455.png")
	c.family.remember_photo(c.life, "puppy-later-d1-m470.png")
	c.family = null
	check(journal_pet(c, 1) == ["dog", "团子", "adopt", "puppy-later-d1-m470.png"], "same day keeps last puppy photo")
	c.free()

func furniture_keys() -> void:
	for expanded in [false, true]:
		var c = wake_home()
		plant_stock(c)
		var stock := stock_of(c)
		set_layout(c, expanded)
		move_plant(c)
		key(c, KEY_B)
		check(c.family != null and c.life.panel == "pets", "B after furniture")
		key(c, KEY_ESCAPE)
		tick(c, 4)
		check(c.family == null, "preview closes")
		key(c, KEY_Q)
		check(c.agenda_page == "choose" and c.life.panel == "agenda", "Q after furniture")
		key(c, KEY_B)
		check(c.family == null and c.agenda_page == "choose", "agenda blocks B")
		key(c, KEY_ESCAPE)
		key(c, KEY_I)
		tick(c, 8)
		check(c.closet != null and c.life.panel == "closet", "I after furniture")
		key(c, KEY_B)
		check(c.closet != null and c.family == null, "closet blocks B")
		key(c, KEY_ESCAPE)
		tick(c, 12)
		act(c, "wash")
		check(c.life.flags.has("wash") and c.can_pet(), "wash after furniture")
		check(stock_of(c) == stock and c.flat.positions.get("plant") == PLANT, "furniture keeps stock")
		c.free()

func pause_resume() -> void:
	var c = wake_home()
	adopt_puppy(c)
	leave_pets(c)
	tick(c, 20)
	check(c.companion != null, "puppy in room")
	var age: float = c.companion.age
	var feet: Vector2 = c.companion.feet
	c.request("pause")
	check(c.paused, "pause opens")
	tick(c, 40)
	check(c.companion.age == age and c.companion.feet == feet, "pause freezes puppy")
	c.request("pause")
	check(not c.paused, "pause closes")
	tick(c, 40)
	check(c.companion.age > age, "puppy continues after pause")
	key(c, KEY_B)
	key(c, KEY_F)
	tick(c, 20)
	var t: float = c.family.t
	c.request("pause")
	check(c.paused and c.family != null, "pause during pets")
	tick(c, 30)
	check(c.family != null and c.family.t == t, "pause freezes pet care")
	if c.paused:
		c.request("pause")
	tick(c, 20)
	check(c.family != null and c.family.t > t, "pet care continues after pause")
	leave_pets(c)
	c.free()

func hotel_weekend() -> void:
	var c = saturday_home()
	plant_stock(c)
	dress(c)
	var stock := stock_of(c)
	adopt_puppy(c)
	care_day(c)
	leave_pets(c)
	act(c, "wash")
	act(c, "out")
	act(c, "leave_pair")
	check(c.on_date() and not c.companion, "puppy stays home")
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
	c.life.lease = true # 和 morning_hotel 一样，显式开启跨天房租。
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
	c.request("sat_home")
	# 迎门只有 4.8 秒，不能等完整的 1450 帧逛街超时。
	for i in 1450:
		tick(c, 1)
		if c.life.place == "night" and c.companion: break
	check(c.life.place == "night" and c.mall.waiting == "", "Sunday home")
	tick(c, 20)
	check(c.companion != null and c.companion.kind == "dog" and c.companion.greeting, "puppy greets at door")
	var p: Dictionary = PetFamily.read(c.life)
	check(p.days == 1 and p.bond == 4 and p.last == 6, "hotel night keeps Saturday care")
	check(c.life.coins == 7 and c.shift.money == other and stock_of(c) == stock and hats_on(c), "home keeps wallets, stock and clothes")
	check(journal_pet(c, 6)[2] == "adopt", "Saturday diary stays adoption")
	key(c, KEY_B)
	check(c.family.kind == "dog" and not c.family.fed(7), "Sunday meal ready")
	key(c, KEY_F)
	tick(c, 225)
	check(c.family.data.days == 2 and c.family.data.bond == 5 and c.family.title() == "开始黏人", "Sunday care grows")
	leave_pets(c)
	check(journal_pet(c, 7)[2] == "eat" and stock_of(c) == stock, "Sunday diary and stock")
	c.free()

func old_and_broken() -> void:
	var c = night_home()
	c.life.souvenirs.erase("pet")
	plant_stock(c)
	dress(c)
	var stock := stock_of(c)
	key(c, KEY_F2)
	check(c.slot.exists(), "old save without pet")
	c.free()
	c = isolated()
	key(c, KEY_F3)
	tick(c, 8)
	check(c.life.place == "night" and c.life.day == 6, "old save loads")
	check(not c.life.souvenirs.has("pet") and c.companion == null and c.can_pet(), "old night has no puppy")
	adopt_puppy(c)
	leave_pets(c)
	check(c.companion != null and stock_of(c) == stock and hats_on(c), "old save can adopt")
	c.free()

	c = wake_home()
	c.life.souvenirs.pet = "dog"
	check(PetFamily.read(c.life).is_empty(), "broken pet ignored")
	key(c, KEY_B)
	check(c.family != null and c.family.data.is_empty(), "broken pet still previews")
	key(c, KEY_2)
	key(c, KEY_E)
	check(c.life.souvenirs.pet.kind == "dog", "broken pet can adopt")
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
		if await click_need(c, "pet_open", "click adopt"):
			check(c.family != null and c.life.panel == "pets", "click opens adopt")
			for i in 8:
				c.queue_redraw()
				await process_frame
			if await click_need(c, "pet_dog", "click puppy"):
				await click_need(c, "pet_back", "click leave preview")
				tick(c, 4)
		if c.family:
			key(c, KEY_ESCAPE)
			tick(c, 4)
		if await click_need(c, "plan_open", "click agenda"):
			check(c.agenda_page == "choose", "click opens agenda")
			await click_need(c, "plan_close", "click close agenda")
		if await click_need(c, "style_open", "click closet"):
			check(c.closet != null and c.family == null, "click closet only")
			key(c, KEY_ESCAPE)
			tick(c, 12)
		if await click_need(c, "wash", "click wash"):
			for i in 600:
				if c.life.flags.has("wash"):
					break
				tick(c, 1)
				await process_frame
			check(c.life.flags.has("wash") and c.family == null, "click wash only")
		c.free()

func click_welcome() -> void:
	var c = night_home()
	c.life.souvenirs.pet = {"kind": "dog", "name": "团子", "since": 6, "last": 6, "days": 1, "mask": 7, "bond": 3, "asleep": false}
	c.set_process(true)
	tick(c, 8)
	await process_frame
	check(c.companion != null and c.companion.greeting, "night greeting")
	await shot(c, "welcome_1120")
	if not await click_need(c, "pet_open", "click greet puppy"):
		c.free()
		return
	check(c.family != null, "greeting still opens pets")
	key(c, KEY_S)
	tick(c, 8)
	key(c, KEY_K)
	tick(c, 8)
	await process_frame
	check(c.companion != null and c.companion.action == "sleep", "sleep in room")
	await shot(c, "sleep_1120")
	if not await click_need(c, "pet_open", "click sleeping puppy"):
		c.free()
		return
	check(c.family != null and c.family.action == "sleep", "sleep still opens pets")
	c.free()

func live_name(prefix: String) -> String:
	var dir := DirAccess.open(folder)
	if dir == null:
		return ""
	dir.list_dir_begin()
	var found := ""
	var name := dir.get_next()
	while name != "":
		if name.begins_with(prefix) and name.ends_with(".png"):
			found = name
		name = dir.get_next()
	return found

func snap_puppy(c) -> String:
	await wait_ready(c)
	var before := live_name("puppy-")
	key(c, KEY_C)
	tick(c, 4)
	await process_frame
	await RenderingServer.frame_post_draw
	var name := ""
	if c.pet_view:
		name = c.pet_view.saved_basename
	if name == "":
		name = live_name("puppy-")
	check(name != "" and name != before and name.begins_with("puppy-"), "live puppy photo")
	if name != "":
		var image := Image.new()
		check(image.load(folder.path_join(name)) == OK and image.get_size() == Vector2i(1280, 720), "puppy is 1280x720")
	return name

func photo_load(first: String, second: String) -> void:
	var c = isolated()
	key(c, KEY_F3)
	tick(c, 8)
	check(c.life.place == "night" and c.companion != null and c.companion.kind == "dog", "restart keeps puppy")
	var entry: Array = journal_pet(c, c.life.day)
	check(entry.size() >= 3 and entry[0] == "dog" and entry[1] == "团子", "restart keeps diary text")
	check(c.Pages.picture(c, "pet", entry) == null, "deleted photos leave diary text")
	check(not FileAccess.file_exists(folder.path_join(first)) and not FileAccess.file_exists(folder.path_join(second)), "temp photos stay deleted")
	check(stock_of(c) == [1, 0, 0] and hats_on(c), "restart keeps stock and clothes")
	c.free()

func live_photos() -> void:
	if not graphical:
		check(true, "headless skips live photos")
		return
	var c = night_home()
	plant_stock(c)
	dress(c)
	adopt_puppy(c)
	c.testing = false
	c.set_process(true)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	var first := await snap_puppy(c)
	key(c, KEY_V)
	tick(c, 20)
	var second := await snap_puppy(c)
	check(first != "" and second != "" and first != second, "two puppy photos")
	check(journal_pet(c, 6).size() == 4 and journal_pet(c, 6)[3] == second, "diary keeps last photo")
	leave_pets(c)
	c.testing = true
	c.set_process(false)
	root.size = Vector2i(1120, 630)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	c.memories.restore(folder)
	key(c, KEY_P)
	c.request("phone_album")
	tick(c, 8)
	check(first in c.memories.names and second in c.memories.names, "album lists both puppy photos")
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
		check(c.draft.pair == [first, second], "frame takes both puppy photos")
		check(Catalogue.location(first).begins_with("家里的小狗"), "puppy frame label")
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
		"-s", "res://tests/morning_pets_wrap.gd", "--", "photo-load", path, folder, first, second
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
	key(duo, KEY_B)
	key(duo, KEY_2)
	key(duo, KEY_E)
	check(duo.life.souvenirs.pet.kind == "dog", "launcher adopts puppy")
	var f1 := InputEventKey.new()
	f1.keycode = KEY_F1
	f1.pressed = true
	root.push_input(f1, true)
	f1.pressed = false
	root.push_input(f1, true)
	await process_frame
	await process_frame
	check(app.active == -1 and not duo.is_inside_tree(), "F1 leaves pets to chooser")
	var resume := InputEventKey.new()
	resume.keycode = KEY_1
	resume.pressed = true
	root.push_input(resume, true)
	resume.pressed = false
	root.push_input(resume, true)
	await process_frame
	await process_frame
	check(app.morning == duo and duo.family != null and duo.life.souvenirs.pet.kind == "dog", "F1 return keeps puppy panel")
	key(duo, KEY_F)
	tick(duo, 225)
	check(duo.life.souvenirs.pet.bond == 1, "care continues after F1")
	app.free()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 5 and args[0] == "photo-load":
		path = args[1]
		folder = args[2]
		photo_load(args[3], args[4])
		print("PETS PHOTO LOAD ", checks, " checks, ", failures, " failures.")
		quit(1 if failures else 0)
		return
	folder = OS.get_temp_dir().path_join("pets-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	puppy_route()
	furniture_keys()
	pause_resume()
	hotel_weekend()
	old_and_broken()
	if graphical:
		await click_home()
		await click_welcome()
		await live_photos()
		await launcher_switch()

	print("PETS WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
