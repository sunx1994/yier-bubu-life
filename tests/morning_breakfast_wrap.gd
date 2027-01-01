extends "res://tests/morning.gd"
## Stage B wrap checks. Keeps morning_breakfast assertions untouched.
## Headless by default. With a window, pass -- OUTPUT to save wrap stills and timings.

var folder := ""
var graphical := false

func act(c, id: String) -> void:
	c.request(id)
	tick(c, 600)

func washed_pair():
	var c = load("res://morning.tscn").instantiate()
	c.testing = true
	root.add_child(c)
	c.set_process(false)
	act(c, "wake_pair")
	check(c.life.place == "home" and c.phase == c.Phase.FREE and not c.lead_bubu, "wake together")
	act(c, "wash")
	check(c.life.flags.has("wash") and c.life.minutes == 470, "original wake and wash costs")
	return c

func get_egg(c) -> void:
	key(c, KEY_TAB)
	c.request("fridge")
	for i in 600:
		tick(c, 1)
		if c.flat.door_open:
			break
	act(c, "fridge")
	check(c.life.flags.get("ingredient") == "bubu" and c.lead_bubu, "Bubu holds the only egg")

func wait_phase(c, phase, limit := 480) -> bool:
	for i in limit:
		tick(c, 1)
		if c.phase == phase:
			return true
	return c.phase == phase

func shot(c, label: String, size := Vector2i(1280, 720)) -> void:
	if folder == "" or not graphical:
		return
	root.size = size
	DisplayServer.window_set_size(size)
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png(folder.path_join(label + ".png")) == OK, "shot " + label)

func measure(c, seconds: float, label: String) -> void:
	if not graphical:
		return
	var start := Time.get_ticks_usec()
	var previous := 0
	var peak := 0.0
	var count := 0
	while (Time.get_ticks_usec() - start) * 0.000001 < seconds:
		c.queue_redraw()
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if previous != 0:
			peak = maxf(peak, (now - previous) * 0.001)
		previous = now
		count += 1
	var elapsed := (Time.get_ticks_usec() - start) * 0.000001
	print(label, " fps=", snappedf(count / elapsed, 0.1), " peak_ms=", snappedf(peak, 0.1))

func two_way_and_refuse() -> void:
	var c = washed_pair()
	get_egg(c)
	var held := take(c)
	c.offer_egg()
	check(c.phase == c.Phase.OFFER, "offer asks first")
	act(c, "decline_egg")
	check(c.phase == c.Phase.FREE and c.lead_bubu and take(c) == held, "refuse keeps egg with Bubu")
	c.offer_egg()
	c.request("accept_egg")
	check(wait_phase(c, c.Phase.PASS), "walk into pass")
	tick(c, 150)
	check(c.phase == c.Phase.FREE and not c.lead_bubu and c.Flat.ingredient(c.life) == "hand", "Yier receives egg")
	c.offer_egg()
	act(c, "decline_egg")
	check(c.Flat.ingredient(c.life) == "hand" and not c.lead_bubu, "refuse keeps egg with Yier")
	c.offer_egg()
	c.request("accept_egg")
	check(wait_phase(c, c.Phase.PASS), "reverse walk into pass")
	tick(c, 150)
	check(c.lead_bubu and c.Flat.ingredient(c.life) == "bubu", "Bubu receives egg back")
	act(c, "fridge")
	check(c.Flat.ingredient(c.life) == "fridge" and not c.flat.door_open, "return egg to fridge")
	c.free()

func switch_keeps_item() -> void:
	var c = washed_pair()
	get_egg(c)
	key(c, KEY_TAB)
	check(not c.lead_bubu and c.Flat.ingredient(c.life) == "bubu", "switch to Yier does not move egg")
	key(c, KEY_TAB)
	check(c.lead_bubu and c.Flat.ingredient(c.life) == "bubu", "switch back keeps Bubu holding")
	c.offer_egg()
	c.request("accept_egg")
	wait_phase(c, c.Phase.FREE)
	tick(c, 20)
	check(c.Flat.ingredient(c.life) == "hand", "handoff complete")
	key(c, KEY_TAB)
	check(c.lead_bubu and c.Flat.ingredient(c.life) == "hand", "switch does not copy egg onto Bubu")
	key(c, KEY_TAB)
	check(not c.lead_bubu and c.Flat.ingredient(c.life) == "hand", "Yier still holds after second switch")
	c.free()

func cancel_and_pause() -> void:
	var c = washed_pair()
	get_egg(c)
	c.offer_egg()
	c.request("accept_egg")
	tick(c, 20)
	var waiting := [c.bubu, c.room_pos]
	check(c.phase == c.Phase.WALK and c.Flat.ingredient(c.life) == "bubu", "no remote handoff")
	c.request("pause")
	tick(c, 180)
	check(c.paused and waiting == [c.bubu, c.room_pos], "pause freezes approach")
	key(c, KEY_ESCAPE)
	tick(c, 8)
	check(not c.paused and c.phase == c.Phase.WALK, "resume approach")
	key(c, KEY_ESCAPE)
	waiting = [c.bubu, c.room_pos]
	tick(c, 240)
	check(c.phase == c.Phase.FREE and waiting == [c.bubu, c.room_pos] and c.Flat.ingredient(c.life) == "bubu",
		"cancel approach keeps egg")
	c.free()

func fridge_yield() -> void:
	var c = washed_pair()
	c.room_pos = c.Flat.SPOTS.fridge
	key(c, KEY_TAB)
	act(c, "fridge")
	check(c.phase == c.Phase.FREE and not c.flat.door_open and c.Flat.ingredient(c.life) == "fridge",
		"occupied fridge stays locked")
	c.room_pos = Vector2(2.625, 6.875)
	c.request("fridge")
	for i in 600:
		tick(c, 1)
		if c.flat.door_open:
			break
	check(c.flat.door_open, "after yield Bubu can open fridge")
	act(c, "fridge")
	check(c.Flat.ingredient(c.life) == "bubu", "after yield Bubu takes egg")
	c.free()

func modal_and_clicks() -> void:
	var c = washed_pair()
	get_egg(c)
	key(c, KEY_P)
	check(c.phone.page != "", "phone opens")
	key(c, KEY_TAB)
	c.request("offer_egg")
	check(c.phone.page != "" and c.lead_bubu and c.Flat.ingredient(c.life) == "bubu" and c.phase == c.Phase.FREE,
		"phone blocks switch and offer")
	key(c, KEY_P)
	tick(c, 4)
	check(c.phone.page == "", "phone closes")
	c.request("pause")
	c.offer_egg()
	check(c.paused and c.phase == c.Phase.FREE, "pause blocks offer")
	key(c, KEY_ESCAPE)
	tick(c, 4)
	c.offer_egg()
	c.offer_egg()
	c.request("accept_egg")
	c.request("accept_egg")
	check(c.phase != c.Phase.FREE, "first accept starts approach")
	wait_phase(c, c.Phase.FREE)
	tick(c, 20)
	check(c.Flat.ingredient(c.life) == "hand" and not c.lead_bubu, "repeat clicks hand off once")
	c.free()

func checkpoint_restore() -> void:
	var c = washed_pair()
	get_egg(c)
	var before := take(c)
	var spots := [c.bubu, c.room_pos, c.breakfast.needs.duplicate()]
	key(c, KEY_F2)
	c.offer_egg()
	c.request("accept_egg")
	wait_phase(c, c.Phase.FREE)
	tick(c, 20)
	check(c.Flat.ingredient(c.life) == "hand", "handoff before restore")
	key(c, KEY_F3)
	check(take(c) == before and c.lead_bubu and [c.bubu, c.room_pos] == [spots[0], spots[1]] \
		and c.Flat.ingredient(c.life) == "bubu" and c.breakfast.needs == spots[2],
		"F3 restores holder without copy")
	c.offer_egg()
	c.request("accept_egg")
	wait_phase(c, c.Phase.FREE)
	tick(c, 20)
	act(c, "prep")
	act(c, "stove")
	check(c.Flat.ingredient(c.life) == "plate", "cooked before second checkpoint")
	key(c, KEY_F2)
	act(c, "breakfast")
	c.request("share_meal")
	tick(c, 600)
	check(c.life.flags.has("breakfast"), "shared meal consumed")
	key(c, KEY_F3)
	check(c.Flat.ingredient(c.life) == "plate" and not c.life.flags.has("breakfast") \
		and c.life.minutes == 480 and c.breakfast.needs[0] == 42, "F3 restores both bears before meal")
	c.free()

func shared_and_solo_meals() -> void:
	var c = washed_pair()
	get_egg(c)
	c.offer_egg()
	c.request("accept_egg")
	wait_phase(c, c.Phase.FREE)
	tick(c, 20)
	act(c, "prep")
	act(c, "stove")
	var minutes: int = c.life.minutes
	var yier = c.life.needs[0]
	var bubu = c.breakfast.needs[0]
	act(c, "breakfast")
	c.request("share_meal")
	tick(c, 600)
	check(c.phase == c.Phase.FREE and c.life.flags.has("breakfast") and c.life.minutes == minutes + 20, "shared meal costs 20 once")
	check(c.life.needs[0] > yier and c.breakfast.needs[0] > bubu, "both bears recover")
	c.free()

	c = washed_pair()
	bubu = c.breakfast.needs[0]
	act(c, "breakfast")
	act(c, "eat_alone")
	check(c.life.flags.get("breakfast", false) and c.life.minutes == 490 and c.breakfast.needs[0] == bubu,
		"solo breakfast skips Bubu")
	c.free()

	c = washed_pair()
	var skip := take(c)
	act(c, "out")
	check(c.phase == c.Phase.EXIT and c.life.place == "home", "door asks after skip meal")
	act(c, "leave_alone")
	check(c.life.place == "street" and not c.breakfast.accompanied and not c.life.flags.has("breakfast"),
		"skip breakfast and leave alone")
	check(c.life.minutes == skip[2], "leave alone does not add meal time")
	c.free()

func leave_together() -> void:
	var c = washed_pair()
	act(c, "breakfast")
	c.request("share_meal")
	tick(c, 600)
	check(c.life.flags.has("breakfast") and c.life.minutes == 490, "simple shared meal")
	act(c, "out")
	check(c.phase == c.Phase.EXIT, "ask at door")
	act(c, "leave_pair")
	check(c.life.place == "street" and c.breakfast.accompanied, "leave together")
	c.free()

func stage_a_regression() -> void:
	var c = load("res://morning.tscn").instantiate()
	c.testing = true
	root.add_child(c)
	c.set_process(false)
	c.request("wake")
	key(c, KEY_TAB)
	tick(c, 185)
	check(c.life.place == "home" and not c.breakfast.active, "plain wake stays Stage A")
	c.request("wash")
	tick(c, 450)
	check(c.life.flags.has("wash") and c.life.minutes == 470, "Stage A wash")
	key(c, KEY_TAB)
	c.ask()
	key(c, KEY_E)
	check(wait_phase(c, c.Phase.HUG), "Stage A hug starts")
	tick(c, 204)
	check(c.phase == c.Phase.FREE, "Stage A hug ends")
	key(c, KEY_TAB)
	c.request("out")
	tick(c, 260)
	check(c.phase == c.Phase.EXIT, "solo wake can still invite Bubu")
	act(c,"leave_alone")
	check(c.life.place == "street" and c.life.coins == 50, "Stage A exit")
	c.free()

func trial_clears() -> void:
	var c = washed_pair()
	get_egg(c)
	key(c, KEY_F2)
	check(not c.breakfast.checkpoint.is_empty() and c.Flat.ingredient(c.life) == "bubu",
		"FIXTURE checkpoint stores the only egg")
	c.free()
	c = washed_pair()
	key(c, KEY_F3)
	check(c.breakfast.checkpoint.is_empty() and c.Flat.ingredient(c.life) == "fridge" \
		and not c.lead_bubu, "new trial has no temporary record")
	c.free()

func original_regression() -> void:
	var classic = fresh(true)
	var baseline := finish(classic)
	var trial = fresh(false)
	check(finish(trial) == baseline, "plain morning still matches original")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	graphical = DisplayServer.get_name() != "headless"

	two_way_and_refuse()
	switch_keeps_item()
	cancel_and_pause()
	fridge_yield()
	modal_and_clicks()
	checkpoint_restore()
	shared_and_solo_meals()
	leave_together()
	stage_a_regression()
	trial_clears()
	original_regression()

	if graphical:
		root.size = Vector2i(1280, 720)
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var c = washed_pair()
		await measure(c, 1.0, "home_idle_1280")
		await shot(c, "home_1280")
		get_egg(c)
		await shot(c, "bubu_egg_1280")
		c.offer_egg()
		await shot(c, "offer_1280")
		c.request("accept_egg")
		wait_phase(c, c.Phase.PASS)
		tick(c, 40)
		await shot(c, "pass_1280")
		tick(c, 90)
		await shot(c, "yier_egg_1280")
		act(c, "prep")
		act(c, "stove")
		act(c, "breakfast")
		await shot(c, "meal_ask_1280")
		c.request("share_meal")
		for i in 600:
			tick(c, 1)
			if c.breakfast.sharing and c.animation == "breakfast":
				break
		tick(c, 90)
		await measure(c, 0.8, "meal_1280")
		await shot(c, "meal_cooked_1280")
		tick(c, 400)
		act(c, "out")
		await shot(c, "door_1280")
		act(c, "leave_pair")
		await shot(c, "street_1280")
		c.free()

		c = washed_pair()
		act(c, "breakfast")
		c.request("share_meal")
		for i in 600:
			tick(c, 1)
			if c.breakfast.sharing and c.animation == "breakfast":
				break
		tick(c, 90)
		await shot(c, "meal_simple_1280")
		c.free()

		c = washed_pair()
		c.room_pos = c.Flat.SPOTS.fridge
		key(c, KEY_TAB)
		await shot(c, "fridge_busy_1280")
		c.free()

		root.size = Vector2i(1120, 630)
		DisplayServer.window_set_size(Vector2i(1120, 630))
		c = washed_pair()
		await measure(c, 1.0, "home_idle_1120")
		await shot(c, "home_1120", Vector2i(1120, 630))
		get_egg(c)
		await shot(c, "bubu_egg_1120", Vector2i(1120, 630))
		c.offer_egg()
		await shot(c, "offer_1120", Vector2i(1120, 630))
		c.free()

		c = washed_pair()
		c.room_pos = c.Flat.SPOTS.fridge
		key(c, KEY_TAB)
		await shot(c, "fridge_busy_1120", Vector2i(1120, 630))
		c.free()

		c = washed_pair()
		act(c, "breakfast")
		c.request("share_meal")
		for i in 600:
			tick(c, 1)
			if c.breakfast.sharing and c.animation == "breakfast":
				break
		tick(c, 90)
		await shot(c, "meal_simple_1120", Vector2i(1120, 630))
		c.free()

	print("MORNING_BREAKFAST_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
