extends "res://tests/morning_grocery.gd"
## Stage L wrap checks. Isolated album and checkpoint only. FIXTURE marks prepared state.
## Headless by default. With a window, pass -- OUTPUT for stills and live timings.

const Basket = preload("res://scripts/morning/grocery/basket.gd")
var shots := ""
var graphical := false
var folder := ""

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

func watch(c, n: int) -> void:
	for i in n:
		c._process(1. / 60.)
		await process_frame
		await RenderingServer.frame_post_draw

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

func button_rect(c, id: String) -> Rect2:
	var found := Rect2()
	for item in c.buttons:
		if item.id == id:
			found = item.rect
	return found

func has_id(c, id: String) -> bool:
	return button_rect(c, id).size != Vector2.ZERO

func inside_screen(r: Rect2) -> bool:
	return r.position.x >= 0 and r.position.y >= 0 and r.end.x <= 1280 and r.end.y <= 720

func overlaps(a: Rect2, b: Rect2) -> bool:
	return a.intersects(b)

func shop_ready(booked := true):
	var c = gate(3, booked)
	act(c, "veg_go")
	check(c.basket.scene == "first" and c.at_mart(), "FIXTURE arrive at Wednesday stall")
	return c

func pick_to_bill(c, x: int, y: int) -> void:
	c.request("veg_left" if x == 0 else "veg_right")
	tick(c, 65)
	c.request("veg_left" if y == 2 else "veg_right")
	tick(c, 65)
	c.request("veg_bill")

func speakers() -> void:
	var c = shop_ready()
	if c.basket.scene != "first":
		c.free()
		return
	c.request("veg_left")
	tick(c, 65)
	check(c.basket.scene == "second" and c.basket.picks == [0, -1], "Yier pick hands over to Bubu")
	c.request("veg_again")
	check(c.basket.scene == "first" and c.basket.picks == [-1, -1], "start over returns to Yier")
	c.request("veg_right")
	tick(c, 65)
	c.request("veg_left")
	tick(c, 65)
	check(c.basket.scene == "review" and c.basket.picks == [1, 2], "corn and mushroom review")
	c.request("veg_edit")
	check(c.basket.scene == "second" and c.basket.picks == [1, -1], "change side dish keeps soup base")
	c.request("veg_right")
	tick(c, 65)
	c.request("veg_again")
	check(c.basket.scene == "first", "review restart returns to first speaker")
	c.free()

func bills() -> void:
	for pair in [[0, 3], [1, 2], [0, 2], [1, 3]]:
		var c = shop_ready()
		pick_to_bill(c, pair[0], pair[1])
		var split: Vector2i = Basket.prices(pair, "veg_split")
		check(c.basket.scene == "bill" and split == Vector2i(Basket.PRICES[pair[0]], Basket.PRICES[pair[1]]), "split amounts follow each pick")
		c.life.coins = 2
		c.shift.money = 2
		var minutes: int = c.life.minutes
		for method in Basket.PAY:
			c.request(method)
			check(c.basket.scene == "bill" and c.basket.notice != "" and c.life.coins == 2 and c.shift.money == 2 and c.life.minutes == minutes, "short wallet keeps bill")
		check(c.basket.notice.contains("零钱不够"), "shortfall notice stays visible")
		c.life.coins = 150
		c.shift.money = 18
		c.request("veg_split")
		check(c.basket.scene == "paid" and c.life.coins == 150 - split.x and c.shift.money == 18 - split.y, "retry split after shortfall")
		c.request("veg_split")
		check(c.life.coins == 150 - split.x and c.shift.money == 18 - split.y, "paid click does not debit twice")
		c.free()

func departments() -> void:
	for job in 3:
		var c = office()
		c.life.job = job
		c.life.day = 3
		c.life.work = 3
		c.life.minutes = c.shift.end(c.life)
		c.life.flags.paid = 100
		c.life.coins = 150
		c.shift.order = "paid"
		c.shift.money = 18
		c.shift.accepted = 3
		c.shift.order_id = c.shift.JOB.id
		c.shift.ready_at = 594
		c.request("pair_meet")
		act(c, "leave")
		check(c.shift.meet == "met" and c.can_shop(), "department %d can shop after work" % job)
		act(c, "veg_go")
		check(c.basket.scene == "first", "department %d reaches the stall" % job)
		c.free()

func occupancy() -> void:
	var c = gate(3, false)
	check(c.can_ask() and c.shift.meet == "none", "no earlier reservation")
	c.shift.order = "pickup"
	c.request("veg_go")
	check(not c.has_route and not c.can_ask() and c.basket.scene == "", "pickup keeps the street")
	c.shift.order = "deliver"
	c.request("veg_go")
	check(not c.has_route and c.basket.scene == "", "delivery keeps the street")
	c.shift.order = "paid"
	c.life.flags.partner = 1
	c.request("veg_go")
	check(not c.has_route, "colleague walk is not replaced")
	c.life.flags.erase("partner")
	act(c, "veg_go")
	check(c.basket.scene == "first" and c.shift.meet == "met", "invite then shop without a booking")
	c.free()

func home_route() -> void:
	var c = shop_ready()
	pick_to_bill(c, 0, 3)
	c.request("veg_bubu")
	check(c.basket.scene == "paid" and c.life.coins == 150 and c.shift.money == 10, "Bubu treats")
	key(c, KEY_ESCAPE)
	check(c.life.flags.get("groceries", {}).get("state") == "bag" and c.life.place == "street", "bag stays after leaving stall")
	c.request("veg_home")
	tick(c, 40)
	check(c.has_route and c.life.place == "street", "carrying groceries home")
	c.stop_route()
	tick(c, 5)
	check(not c.has_route and c.life.flags.groceries.state == "bag" and c.life.coins == 150, "interrupt keeps the bag")
	if not reach(c, "veg_home", func(): return c.life.place == "night" and c.timer <= 0):
		c.free()
		return
	check(c.kitchen_action() == "veg_cook" and c.life.flags.groceries.items == [0, 3], "resume brings the same bag home")
	c.free()

func ordinary_supper() -> void:
	var c = shop_ready()
	pick_to_bill(c, 1, 2)
	c.request("veg_yier")
	key(c, KEY_ESCAPE)
	if not reach(c, "veg_home", func(): return c.life.place == "night" and c.timer <= 0):
		c.free()
		return
	check(c.kitchen_action() == "veg_cook", "soup still offered")
	var coins: int = c.life.coins
	var bubu: int = c.shift.money
	for action in ["fridge", "fridge", "prep", "stove"]:
		act(c, action)
	check(c.Flat.ingredient(c.life) == "plate" and c.kitchen_action() == "", "plain noodles replace the soup offer")
	act(c, "cook")
	act(c, "share_meal")
	check(c.life.flags.has("cook") and c.life.flags.groceries.state == "bag", "ordinary supper leaves unused groceries")
	check(c.life.souvenirs.get("last_soup", {}).get("state", "") != "shared", "uneaten soup is not a shared memory")
	check(c.life.coins == coins and c.shift.money == bubu, "ordinary supper does not repay groceries")
	c.free()

func kitchen_flow() -> void:
	var c = shop_ready()
	pick_to_bill(c, 0, 2)
	c.request("veg_split")
	key(c, KEY_ESCAPE)
	if not reach(c, "veg_home", func(): return c.life.place == "night" and c.timer <= 0):
		c.free()
		return
	var before: int = c.life.minutes
	act(c, "veg_cook")
	check(c.basket.scene == "board", "board after both arrive")
	act(c, "veg_cut")
	check(c.basket.scene == "add", "cut leads to adding vegetables")
	act(c, "veg_add")
	check(c.basket.scene == "stir", "pour leads to stirring")
	c.request("veg_stir")
	tick(c, 141)
	check(c.basket.scene == "serve" and c.life.minutes == before + 10, "simmer becomes serving")
	c.free()

func other_modes() -> void:
	var classic = load("res://main.tscn").instantiate()
	classic.testing = true
	root.add_child(classic)
	classic.set_process(false)
	key(classic, KEY_E)
	tick(classic, 185)
	check(classic.life.place == "home", "classic 2D still wakes")
	classic.free()

	var tue = trial()
	act(tue, "rain_start")
	check(tue.life.day == 2 and tue.life.place == "home" and tue.breakfast.active, "Tuesday pair still starts")
	tue.request("veg_go")
	check(tue.basket.scene == "" and not tue.wednesday(), "Tuesday has no grocery stall")
	tue.free()

	var c = gate()
	check(c.offer_ride() and c.offer_stroll(), "Wednesday meeting still offers ride and river")
	c.request("ride_start")
	tick(c, 80)
	check(c.ride != null and c.stage != null, "ride still enters from the gate")
	c.request("ride_back")
	tick(c, 80)
	check(c.ride == null and c.life.place == "street", "ride returns to the same street")
	c.request("walk_start")
	tick(c, 80)
	check(c.stroll != null and c.stage != null, "river still enters from the gate")
	c.free()

func pause_resume() -> void:
	var scratch := folder.path_join("launcher")
	DirAccess.make_dir_recursive_absolute(scratch)
	var app = load("res://launcher.tscn").instantiate()
	app.get_node("Session").child_entered_tree.connect(func(game):
		if game.scene_file_path == "res://morning.tscn":
			game.slot.path = scratch.path_join("pair.bin")
			game.album = scratch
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
	duo.life.place = "office"
	duo.life.day = 3
	duo.life.work = 3
	duo.life.minutes = 1050
	duo.life.flags.wash = true
	duo.life.flags.paid = 100
	duo.life.coins = 150
	duo.shift.active = true
	duo.shift.order = "paid"
	duo.shift.money = 18
	duo.shift.accepted = 3
	duo.shift.order_id = duo.shift.JOB.id
	duo.shift.ready_at = 594
	duo.request("pair_meet")
	duo.request("leave")
	tick(duo, 600)
	duo.request("veg_go")
	tick(duo, 600)
	check(duo.basket.scene == "first", "FIXTURE stall before F1")
	var coins: int = duo.life.coins
	var f1 := InputEventKey.new()
	f1.keycode = KEY_F1
	f1.pressed = true
	root.push_input(f1, true)
	f1.pressed = false
	root.push_input(f1, true)
	await process_frame
	await process_frame
	check(app.active == -1 and not duo.is_inside_tree(), "F1 leaves to the chooser")
	var resume := InputEventKey.new()
	resume.keycode = KEY_1
	resume.pressed = true
	root.push_input(resume, true)
	resume.pressed = false
	root.push_input(resume, true)
	await process_frame
	await process_frame
	check(app.morning == duo and duo.basket.scene == "first" and duo.life.coins == coins, "F1 return keeps the stall")
	app.free()

func hits(c, ids: Array, label: String) -> void:
	var seen: Array[Rect2] = []
	for id in ids:
		var r := button_rect(c, id)
		check(r.size.x >= 32 and r.size.y >= 28 and inside_screen(r), label + " hit " + id)
		for other in seen:
			check(not overlaps(r, other), label + " no overlap " + id)
		seen.append(r)

func run() -> void:
	folder = OS.get_temp_dir().path_join("grocery-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		shots = args[0]
		DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	speakers()
	bills()
	departments()
	occupancy()
	home_route()
	ordinary_supper()
	kitchen_flow()
	other_modes()
	await pause_resume()

	if graphical:
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var c = shop_ready()
		c.set_process(true)
		await shot(c, "pick_1280")
		await sample(2.0, "pick_1280")
		hits(c, ["veg_left", "veg_right", "veg_exit"], "pick_1280")
		c.request("veg_left")
		tick(c, 65)
		await shot(c, "second_1280")
		hits(c, ["veg_left", "veg_right", "veg_again", "veg_exit"], "second_1280")
		c.request("veg_right")
		tick(c, 65)
		await shot(c, "review_1280")
		c.request("veg_bill")
		await shot(c, "bill_1280")
		hits(c, ["veg_yier", "veg_split", "veg_bubu", "veg_again", "veg_exit"], "bill_1280")
		c.life.coins = 2
		c.shift.money = 2
		c.request("veg_split")
		await shot(c, "short_1280")
		c.life.coins = 150
		c.shift.money = 18
		c.request("veg_split")
		await shot(c, "bag_1280")
		hits(c, ["veg_home", "veg_exit"], "bag_1280")
		key(c, KEY_ESCAPE)
		if reach(c, "veg_home", func(): return c.life.place == "night" and c.timer <= 0):
			act(c, "veg_cook")
			await shot(c, "board_1280")
			hits(c, ["veg_cut", "veg_exit"], "board_1280")
			act(c, "veg_cut")
			await shot(c, "add_1280")
			act(c, "veg_add")
			await shot(c, "stir_1280")
			c.request("veg_stir")
			tick(c, 141)
			await shot(c, "serve_1280")
			hits(c, ["veg_serve", "veg_exit"], "serve_1280")
		c.free()

		c = shop_ready()
		c.set_process(true)
		await shot(c, "pick_1120", Vector2i(1120, 630))
		hits(c, ["veg_left", "veg_right", "veg_exit"], "pick_1120")
		c.request("veg_right")
		tick(c, 65)
		await shot(c, "second_1120", Vector2i(1120, 630))
		hits(c, ["veg_left", "veg_right", "veg_again"], "second_1120")
		c.request("veg_left")
		tick(c, 65)
		c.request("veg_bill")
		await shot(c, "bill_1120", Vector2i(1120, 630))
		hits(c, ["veg_yier", "veg_split", "veg_bubu", "veg_again"], "bill_1120")
		c.life.coins = 3
		c.shift.money = 0
		c.request("veg_bubu")
		await shot(c, "short_1120", Vector2i(1120, 630))
		c.life.coins = 150
		c.request("veg_yier")
		await shot(c, "bag_1120", Vector2i(1120, 630))
		key(c, KEY_ESCAPE)
		if reach(c, "veg_home", func(): return c.life.place == "night" and c.timer <= 0):
			act(c, "veg_cook")
			await shot(c, "board_1120", Vector2i(1120, 630))
			act(c, "veg_cut")
			await shot(c, "add_1120", Vector2i(1120, 630))
			await sample(2.0, "kitchen_1120")
		c.free()

	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	print("MORNING_GROCERY_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
