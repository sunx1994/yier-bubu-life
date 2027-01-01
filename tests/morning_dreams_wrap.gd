extends "res://tests/morning_dreams.gd"
## AI wrap checks. Isolated profiles, album and stills only.
## Headless by default. Windowed clicks stay outside the project.

const Deed = preload("res://scripts/morning/villa/deed.gd")
const SIGNED := {"fund": 0, "kind": 0, "signed": 1, "share": 0, "moved": 0, "water": 0, "flowers": 0, "cocoa": 0, "read": 0}
const MOVED := {"fund": 0, "kind": 0, "signed": 1, "share": 0, "moved": 1, "water": 0, "flowers": 0, "cocoa": 0, "read": 0}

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
	check(c.can_view_villa() and c.life.place == "home", "home workshop day " + str(day))
	return c

func open_dreams(c):
	key(c, KEY_F11)
	check(c.dreams != null and c.life.panel == "dreams", "F11 opens workshop")
	return c.dreams

func finish_go(c) -> void:
	tick(c, 27)
	key(c, KEY_E)

func close_page(c) -> void:
	tick(c, 39)
	key(c, KEY_E)
	check(c.dreams != null and c.dreams.mode == "desk", "back to desk")

func match_brief(c) -> void:
	var s = c.dreams
	key(c, KEY_1 + s.wants())
	while c.dreams.copy != c.dreams.slogan():
		key(c, KEY_T)

func spawn_restore(kind: String) -> void:
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://tests/morning_dreams_wrap.gd", "--", "restore-load", path, folder, kind
	]), out, true)
	for line in out:
		print(str(line).strip_edges())
	check(code == 0, "new process " + kind)

func restore_load(kind: String) -> void:
	var c = boot()
	match kind:
		"unsigned":
			check(not c.life.souvenirs.has("villa") and c.dreams == null, "unsigned old save")
			check(c.life.souvenirs.get("dreams", {}).get("roles", [0, 1])[0] == 1, "unsigned kept illustrator")
		"signed":
			check(Deed.state(c.life).signed == 1 and Deed.state(c.life).moved == 0, "signed not moved")
			check(c.life.souvenirs.get("dreams", {}).get("roles", [0, 1])[0] == 2, "signed kept writer")
		"moved":
			check(Deed.state(c.life).moved == 1 and not c.life.lease, "moved keeps house")
			check(c.life.souvenirs.get("dreams", {}).get("roles", [0, 1])[0] == 1, "moved kept illustrator")
		"founded":
			check(c.life.souvenirs.get("dreams", {}).get("founded", 0) == 1, "restart after founding")
			var coins: int = c.life.coins
			key(c, KEY_F11)
			key(c, KEY_B)
			check(c.dreams.mode == "shop" and c.life.coins == coins, "founding cannot charge twice")
		"sold":
			check(c.life.souvenirs.get("dreams", {}).get("sales", 0) == c.life.day, "restart after sale")
			var coins: int = c.life.coins
			var money: int = c.shift.money
			key(c, KEY_F11)
			key(c, KEY_B)
			check(c.dreams.mode == "ledger" and c.life.coins == coins and c.shift.money == money, "sale cannot pay twice")
		_:
			check(false, "unknown restore " + kind)
	if kind in ["unsigned", "signed", "moved"]:
		key(c, KEY_F11)
		check(c.dreams != null, "workshop after restart")
		key(c, KEY_K)
		check(c.can_view_villa(), "home after restart")
	c.free()

func old_states() -> void:
	var rows := [
		["unsigned", {}, 1],
		["signed", SIGNED, 2],
		["moved", MOVED, 1]
	]
	for row in rows:
		path = folder.path_join(row[0] + ".bin")
		var c = home_ready(1)
		if row[0] == "unsigned":
			c.life.job = 2
		else:
			c.life.souvenirs.villa = row[1].duplicate(true)
			if row[0] == "moved":
				c.life.lease = false
		check(c.slot.write(c), "write " + row[0])
		c.free()
		c = boot()
		check(c.can_view_villa(), row[0] + " can open workshop")
		var s = open_dreams(c)
		key(c, KEY_R)
		key(c, KEY_1 + row[2])
		check(s.role() == row[2] and c.life.job == row[2], row[0] + " daytime job switch")
		key(c, KEY_K)
		check(c.slot.write(c), "save " + row[0])
		c.flush_progress()
		c.free()
		spawn_restore(row[0])

func entries_and_slots() -> void:
	path = folder.path_join("keys.bin")
	var c = home_ready(1)
	key(c, KEY_F10)
	check(c.villa != null and c.dreams == null, "F10 opens villa")
	key(c, KEY_F11)
	key(c, KEY_Q)
	check(c.villa != null and c.dreams == null and c.life.panel == "villa", "villa owns F11 and Q")
	key(c, KEY_K)
	key(c, KEY_F11)
	check(c.dreams != null and c.villa == null, "F11 opens workshop")
	key(c, KEY_F10)
	key(c, KEY_Q)
	key(c, KEY_V)
	check(c.dreams != null and c.villa == null and c.life.panel == "dreams", "workshop owns F10 Q V")
	key(c, KEY_K)
	key(c, KEY_Q)
	check(c.life.panel == "agenda" and c.dreams == null, "Q planner at home")
	key(c, KEY_ESCAPE)
	c.free()

	c = office()
	c.slot.path = path
	key(c, KEY_F10)
	key(c, KEY_F11)
	check(not c.villa and not c.dreams and c.can_tour() and c.plan_available(), "office ignores F10 F11")
	key(c, KEY_V)
	check(c.tour != null, "office V panorama")
	key(c, KEY_V)
	key(c, KEY_Q)
	check(c.life.panel == "agenda" and c.tour == null, "office Q planner")
	key(c, KEY_ESCAPE)
	c.free()

	var classic = fresh(true)
	classic.save_path = folder.path_join("classic.cfg")
	var before := take(classic)
	key(classic, KEY_F11)
	key(classic, KEY_F10)
	check(take(classic) == before and not classic.has_method("dream_checkpoint"), "classic F11 F10 unchanged")
	classic.free()

	path = folder.path_join("slots.bin")
	c = home_ready(1)
	var s = open_dreams(c)
	key(c, KEY_R)
	key(c, KEY_2)
	check(s.role() == 1, "slot 1 illustrator")
	key(c, KEY_K)
	key(c, KEY_F2)
	check(c.slot.last_ok, "slot 1 manual")
	key(c, KEY_ESCAPE)
	c.save_action("manage")
	key(c, KEY_2)
	c.save_action("copy")
	check(c.profiles.current == 2, "copied slot 2")
	s = open_dreams(c)
	key(c, KEY_R)
	key(c, KEY_3)
	check(s.role() == 2, "slot 2 writer")
	key(c, KEY_K)
	key(c, KEY_F2)
	key(c, KEY_ESCAPE)
	c.save_action("manage")
	key(c, KEY_3)
	c.save_action("new")
	check(c.profiles.current == 3 and not c.life.souvenirs.has("dreams"), "fresh slot 3")
	act(c, "wake_pair")
	act(c, "wash")
	s = open_dreams(c)
	check(s.role() == c.life.next_job() and s.points(0) == 0, "slot 3 starts clean")
	key(c, KEY_K)
	key(c, KEY_ESCAPE)
	c.save_action("manage")
	key(c, KEY_1)
	c.save_action("load")
	c.save_action("yes")
	check(c.profiles.current == 1 and c.life.souvenirs.get("dreams", {}).get("roles", [0])[0] == 1, "slot 1 isolated")
	key(c, KEY_ESCAPE)
	c.save_action("manage")
	key(c, KEY_2)
	c.save_action("load")
	c.save_action("yes")
	check(c.profiles.current == 2 and c.life.souvenirs.get("dreams", {}).get("roles", [0])[0] == 2, "slot 2 isolated")
	c.free()

func jobs_reviews_orders() -> void:
	path = folder.path_join("jobs.bin")
	var c = home_ready(1)
	var s = open_dreams(c)
	var coins: int = c.life.coins
	var clock: int = c.life.minutes
	key(c, KEY_P)
	key(c, KEY_K)
	check(s.mode == "desk" and c.life.minutes == clock and c.life.coins == coins, "cancel practice costs nothing")
	key(c, KEY_R)
	key(c, KEY_2)
	check(c.life.job == 1 and c.life.next_job() == 1, "daytime switch is immediate")
	key(c, KEY_P)
	key(c, KEY_2)
	finish_go(c)
	check(s.mode == "result" and s.points(0) == 1 and c.life.minutes == clock + 20, "practice once")
	close_page(c)
	key(c, KEY_F)
	match_brief(c)
	check(s.matches() == 2, "full brief match")
	coins = c.life.coins
	clock = c.life.minutes
	finish_go(c)
	check(s.points(0) == 3 and s.level(0) == 2 and c.life.coins > coins and c.life.minutes == clock + 40, "level up on matched order")
	close_page(c)
	key(c, KEY_R)
	key(c, KEY_3)
	check(s.points(0) == 0 and s.data.xp[0][1] == 3, "switch keeps old skill")
	key(c, KEY_R)
	key(c, KEY_2)
	check(s.points(0) == 3 and s.level(0) == 2, "return keeps level")
	key(c, KEY_F)
	check(s.hint != "" and s.mode == "desk", "daily order cap")
	key(c, KEY_K)
	c.life.new_day()
	act(c, "wake_pair")
	act(c, "wash")
	s = open_dreams(c)
	key(c, KEY_F)
	key(c, KEY_G)
	check(s.offer == 1 and s.level(0) >= 2, "premium unlocked")
	match_brief(c)
	clock = c.life.minutes
	coins = c.life.coins
	finish_go(c)
	check(c.life.minutes == clock + 60 and c.life.coins > coins, "premium order time and pay")
	close_page(c)
	key(c, KEY_TAB)
	key(c, KEY_R)
	key(c, KEY_3)
	key(c, KEY_F)
	key(c, KEY_1 + ((c.dreams.wants() + 1) % 3))
	while c.dreams.copy == c.dreams.slogan():
		key(c, KEY_T)
	check(c.dreams.matches() < 2, "mismatched brief")
	var bubu: int = c.shift.money
	coins = c.life.coins
	clock = c.life.minutes
	finish_go(c)
	check(c.shift.money > bubu and c.life.coins == coins and c.life.minutes == clock + 40, "Bubu fee stays independent")
	close_page(c)
	key(c, KEY_K)
	c.free()

	c = evening()
	c.slot.path = folder.path_join("night.bin")
	c.life.work = 3
	c.life.flags.paid = 88
	c.life.job = 0
	key(c, KEY_F11)
	s = c.dreams
	key(c, KEY_H)
	check(s.points(0) == 1, "office review once")
	key(c, KEY_H)
	check(s.points(0) == 1, "office review cap")
	key(c, KEY_R)
	key(c, KEY_3)
	check(c.life.job == 0 and c.life.next_job() == 2 and c.life.flags.paid == 88, "night switch waits and keeps pay")
	key(c, KEY_TAB)
	c.life.souvenirs.roastery = {"day": c.life.day, "scores": []}
	check(s.review_source(c) == "", "unsettled cafe")
	c.life.souvenirs.roastery = {"day": c.life.day, "scores": [1]}
	check(s.review_source(c) == "咖啡店", "settled cafe")
	key(c, KEY_H)
	check(s.points(1) == 1 and s.data.review[1] == c.life.day, "cafe review after settle")
	c.shift.order = "paid"
	check(s.review_source(c) == "", "delivery review waits until tomorrow")
	key(c, KEY_K)
	c.life.new_day()
	check(c.life.job == 2, "night switch next morning")
	c.free()

	c = evening()
	c.slot.path = folder.path_join("delivery.bin")
	c.shift.order = "paid"
	key(c, KEY_F11)
	key(c, KEY_TAB)
	key(c, KEY_H)
	check(c.dreams.points(1) == 1, "delivery review")
	key(c, KEY_K)
	c.free()

	c = home_ready(1)
	s = open_dreams(c)
	c.life.needs[1] = 0
	key(c, KEY_F)
	clock = c.life.minutes
	coins = c.life.coins
	finish_go(c)
	check(s.mode == "order" and c.life.minutes == clock and c.life.coins == coins, "low energy blocks order")
	key(c, KEY_K)
	c.life.needs[1] = 80
	c.life.minutes = 1430
	key(c, KEY_F)
	finish_go(c)
	check(s.mode == "order" and c.life.minutes == 1430, "midnight blocks order")
	key(c, KEY_K)
	c.free()

func shop_and_diary() -> void:
	path = folder.path_join("shop.bin")
	var c = home_ready(1)
	c.start_profiles()
	var s = open_dreams(c)
	key(c, KEY_R)
	key(c, KEY_2)
	key(c, KEY_P)
	finish_go(c)
	close_page(c)
	key(c, KEY_F)
	match_brief(c)
	finish_go(c)
	close_page(c)
	check(s.level(0) >= 2, "ready to found")
	key(c, KEY_B)
	c.life.coins = 23
	finish_go(c)
	check(not s.data.founded and c.life.coins == 23, "founding fee short")
	c.life.coins = 50
	finish_go(c)
	check(s.data.founded == 1 and c.life.coins == 26, "founded")
	close_page(c)
	c.flush_progress()
	c.free()
	spawn_restore("founded")

	c = boot()
	s = open_dreams(c)
	key(c, KEY_B)
	c.life.coins = 5
	finish_go(c)
	check(s.mode == "shop" and not s.data.sales and c.life.coins == 5, "print fee short")
	c.life.coins = 26
	key(c, KEY_G)
	var units: int = s.units()
	var net: int = units * Dreams.PRICE[1] - Dreams.COST[1]
	var bubu_before: int = c.shift.money
	finish_go(c)
	check(s.data.sales == 1 and s.data.profit == net, "first sale recorded")
	if net < 0:
		check(c.shift.money == bubu_before and c.life.coins == 26 + net, "loss stays with Yier")
		check(s.data.profit < 0, "loss day")
	close_page(c)
	var coins: int = c.life.coins
	var money: int = c.shift.money
	key(c, KEY_B)
	check(s.mode == "ledger" and c.life.coins == coins and c.shift.money == money, "ledger no second pay")
	key(c, KEY_K)
	key(c, KEY_K)
	c.flush_progress()
	c.free()
	spawn_restore("sold")

	c = boot()
	c.life.day = 2
	c.life.minutes = 500
	c.life.needs[1] = 80
	c.breakfast.needs[1] = 80
	s = open_dreams(c)
	key(c, KEY_B)
	key(c, KEY_G)
	var day2_units: int = s.units()
	check(day2_units != units or s.trend() != 1, "next day demand can change")
	var before_y: int = c.life.coins
	var before_b: int = c.shift.money
	finish_go(c)
	var net2: int = s.data.profit - net
	var share := maxi(0, net2 / 2)
	check(c.shift.money == before_b + share and c.life.coins == before_y + net2 - share, "odd or even split")
	close_page(c)
	key(c, KEY_K)
	for day in range(3, 8):
		c.life.day = day
		c.life.minutes = 500
		c.life.needs[1] = 90
		c.breakfast.needs[1] = 90
		c.life.coins = maxi(c.life.coins, 20)
		s = open_dreams(c)
		key(c, KEY_B)
		key(c, KEY_1 + s.trend())
		finish_go(c)
		close_page(c)
		key(c, KEY_K)
	check(c.life.souvenirs.dreams.repute == 5, "repute caps at 5")
	key(c, KEY_J)
	tick(c, 8)
	check(c.diary.kind == "dreams" and c.diary.day == 7, "diary last shop day")
	key(c, KEY_1)
	tick(c, 4)
	check(c.diary.day == 1 and "dreams" in c.diary.kinds, "diary turns back to day 1")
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

func wait_atelier(c) -> void:
	c.testing = false
	c.set_process(true)
	for i in 120:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		if c.atelier and c.dreams and c.dreams.age >= .35:
			var image: Image = c.atelier.get_texture().get_image()
			if image and image.get_pixel(640, 360).v > .12:
				return

func wait_mode(c, mode: String) -> void:
	var need := .55 if mode == "result" else .35
	for i in 120:
		if c.dreams and c.dreams.mode == mode and c.dreams.age >= need:
			return
		tick(c, 1)
		await process_frame
	check(c.dreams != null and c.dreams.mode == mode, "wait " + mode)

func click_workshop(size: Vector2i) -> void:
	if not graphical:
		return
	set_window(size)
	path = folder.path_join("click-%dx%d.bin" % [size.x, size.y])
	var c = home_ready(1)
	c.set_process(true)
	await buttons_apart(c, ["dream_open"], "home " + str(size))
	if not await click_need(c, "dream_open", "click workshop"):
		c.free()
		return
	await wait_atelier(c)
	await shot(c, "desk-%dx%d" % [size.x, size.y], size)
	await buttons_apart(c, ["dream_swap", "dream_role", "dream_practice", "dream_order", "dream_shop", "dream_back"], "desk " + str(size))
	await click_need(c, "dream_role", "click role")
	await click_need(c, "dream_two", "click illustrator")
	await click_need(c, "dream_practice", "click practice")
	await wait_mode(c, "practice")
	await click_need(c, "dream_three", "click night theme")
	await click_need(c, "dream_go", "click finish practice")
	await wait_mode(c, "result")
	await click_need(c, "dream_go", "click collect practice")
	await wait_mode(c, "desk")
	await click_need(c, "dream_order", "click order")
	await wait_mode(c, "order")
	await click_need(c, "dream_one" if c.dreams.wants() == 0 else ("dream_two" if c.dreams.wants() == 1 else "dream_three"), "click wanted theme")
	for i in 3:
		if c.dreams.copy == c.dreams.slogan():
			break
		await click_need(c, "dream_copy", "click copy")
	check(c.dreams.copy == c.dreams.slogan(), "matched copy")
	await click_need(c, "dream_go", "click submit")
	await wait_mode(c, "result")
	await click_need(c, "dream_go", "click collect order")
	await wait_mode(c, "desk")
	await click_need(c, "dream_shop", "click found")
	await wait_mode(c, "found")
	await click_need(c, "dream_go", "click confirm found")
	await wait_mode(c, "result")
	await click_need(c, "dream_go", "click collect found")
	await wait_mode(c, "desk")
	await click_need(c, "dream_shop", "click stall")
	await wait_mode(c, "shop")
	await shot(c, "shop-%dx%d" % [size.x, size.y], size)
	await buttons_apart(c, ["dream_one", "dream_two", "dream_three", "dream_option", "dream_go", "dream_back"], "shop " + str(size))
	await click_need(c, "dream_go", "click print")
	await wait_mode(c, "result")
	check(c.dreams.data.sales == 1, "click sold once")
	await click_need(c, "dream_go", "click collect sale")
	await wait_mode(c, "desk")
	var coins: int = c.life.coins
	await click_need(c, "dream_shop", "click ledger")
	check(c.dreams.mode == "ledger" and c.life.coins == coins, "click ledger no second pay")
	await click_need(c, "dream_back", "click back desk")
	await click_need(c, "dream_back", "click leave workshop")
	check(c.dreams == null and c.life.place == "home", "click returns home")
	c.free()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 4 and args[0] == "restore-load":
		path = args[1]
		folder = args[2]
		restore_load(args[3])
		print("DREAMS RESTORE ", checks, " checks, ", failures, " failures.")
		quit(1 if failures else 0)
		return
	mark_player()
	folder = OS.get_temp_dir().path_join("dreams-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	old_states()
	entries_and_slots()
	jobs_reviews_orders()
	shop_and_diary()
	if graphical:
		for size in [Vector2i(1120, 630), Vector2i(1280, 720)]:
			await click_workshop(size)
	player_untouched()

	print("DREAMS WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
