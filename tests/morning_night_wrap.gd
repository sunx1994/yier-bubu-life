extends "res://tests/morning_night.gd"
## Stage G wrap checks. Isolated checkpoint and album only. FIXTURE marks prepared state.
## Headless by default. With a window, pass -- OUTPUT for stills and live timings.

var shots := ""
var graphical := false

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

func furnish(c, upgraded: bool) -> void:
	c.life.sofa = upgraded
	c.life.lamp = true
	c.life.shelf = true
	c.life.plant = true
	c.flat.setup(c.life)
	c.sync_camera()

func both_leads() -> void:
	var c = evening()
	c.request("night_sofa")
	c.request("night_sofa")
	tick(c, 4)
	check(c.phase == c.Phase.WALK, "Yier sofa click stays walking")
	key(c, KEY_ESCAPE)
	check(c.phase == c.Phase.FREE, "Yier can cancel sofa walk")
	key(c, KEY_TAB)
	check(c.lead_bubu, "Bubu leads")
	c.request("night_bed")
	tick(c, 4)
	check(c.phase == c.Phase.WALK, "Bubu can start goodnight")
	key(c, KEY_ESCAPE)
	check(c.phase == c.Phase.FREE, "Bubu can cancel bed walk")
	c.request("night_sofa")
	if until(c, "relax"):
		tick(c, 460)
		check(c.life.flags.has("relax") and not c.evening.resting, "Bubu sofa rest once")
	c.free()

func meals_and_sleep() -> void:
	var skip = evening()
	var solo = evening()
	skip.life.lease = true
	solo.life.lease = true
	var start: int = skip.life.minutes
	skip.request("night_bed")
	until(skip, "bedside")
	skip.request("night_tuck")
	tick(skip, 400)
	act(solo, "sleep")
	check(skip.life.place == "report" and take(skip) == take(solo), "skip dinner still one report")
	act(skip, "next")
	act(solo, "next")
	check(skip.life.day == 2 and skip.life.coins == solo.life.coins and skip.shift.money == 18, "rent once without dinner")
	skip.free()
	solo.free()

	var c = evening()
	start = c.life.minutes
	var coins: int = c.life.coins
	var money: int = c.shift.money
	c.request("dinner")
	c.request("share_meal")
	for i in 340:
		if c.breakfast.sharing:
			break
		tick(c, 1)
	tick(c, 360)
	check(c.life.flags.has("dinner") and c.life.minutes == start + 30, "shared dinner before rest")
	c.request("night_sofa")
	until(c, "relax")
	tick(c, 460)
	check(c.life.minutes == start + 50 and c.life.coins == coins and c.shift.money == money, "dinner then sofa keeps wallets")
	c.free()

	c = evening()
	var d = evening()
	start = c.life.minutes
	act(c, "relax")
	act(d, "relax")
	check(take(c) == take(d) and c.life.minutes == start + 20, "solo sofa matches original")
	act(c, "sleep")
	act(d, "sleep")
	check(c.life.place == "report" and take(c) == take(d) and not c.evening.shared_bed, "solo sleep stays original")
	c.free()
	d.free()

func furniture() -> void:
	for upgraded in [false, true]:
		var c = evening()
		furnish(c, upgraded)
		check(c.flat.can_stand(c.room_pos) and c.flat.can_stand(c.bubu), "furnished stands " + str(upgraded))
		c.request("night_sofa")
		tick(c, 5)
		check(c.phase == c.Phase.WALK, "walk around furniture " + str(upgraded))
		key(c, KEY_ESCAPE)
		check(c.phase == c.Phase.FREE, "cancel furniture walk " + str(upgraded))
		c.request("night_sofa")
		if until(c, "relax"):
			tick(c, 460)
			check(c.life.flags.has("relax"), "furnished sofa settles " + str(upgraded))
		c.request("night_bed")
		until(c, "bedside")
		check(c.phase == c.Phase.BEDSIDE, "furnished bedside " + str(upgraded))
		c.free()

func eggs_pause_repeat() -> void:
	var c = evening()
	c.life.flags.ingredient = "hand"
	var before := take(c)
	c.request("night_sofa")
	c.request("night_bed")
	check(c.phase == c.Phase.FREE and take(c) == before and c.Flat.ingredient(c.life) == "hand", "held egg blocks night pair")
	c.life.flags.erase("ingredient")
	c.request("night_bed")
	tick(c, 4)
	key(c, KEY_ESCAPE)
	check(c.phase == c.Phase.FREE, "cancel mid furniture walk")
	c.request("night_bed")
	until(c, "bedside")
	c.request("night_again")
	c.request("night_again")
	check(c.phase == c.Phase.HUG, "repeat hug click stays hugging")
	until(c, "bedside")
	key(c, KEY_ESCAPE)
	check(c.phase == c.Phase.FREE and not c.evening.shared_bed, "stay up after hug")
	c.request("night_bed")
	until(c, "bedside")
	c.request("night_tuck")
	tick(c, 40)
	key(c, KEY_ESCAPE)
	var remaining: float = c.timer
	tick(c, 20)
	check(c.paused and c.timer == remaining, "pause holds tuck")
	key(c, KEY_ESCAPE)
	tick(c, 360)
	check(c.life.place == "report", "resume finishes one report")
	c.free()

func weekend_and_wake() -> void:
	var c = evening()
	c.life.day = 6
	c.life.flags.weekend = true
	c.life.lease = true
	c.request("night_bed")
	until(c, "bedside")
	c.request("night_tuck")
	tick(c, 400)
	check(c.life.place == "report", "weekend report")
	act(c, "next")
	check(c.life.day == 7 and c.life.place == "bed" and c.evening.shared_bed, "cross weekend in shared bed")
	act(c, "snooze")
	check(c.life.minutes == 480 and c.evening.shared_bed, "weekend snooze")
	c.free()

	c = evening()
	c.request("night_bed")
	until(c, "bedside")
	c.request("night_tuck")
	tick(c, 400)
	act(c, "next")
	act(c, "wake")
	check(not c.breakfast.active and not c.evening.shared_bed and c.life.minutes == 455, "ordinary wake after shared bed")
	c.free()

	c = evening()
	c.slot.path = path
	c.request("night_bed")
	until(c, "bedside")
	c.request("night_tuck")
	tick(c, 400)
	act(c, "next")
	key(c, KEY_F2)
	check(c.slot.exists() and c.life.place == "bed", "F2 on shared morning")
	c.free()
	c = trial()
	c.album = folder
	key(c, KEY_F3)
	tick(c, 3)
	check(c.evening.shared_bed and c.life.place == "bed", "F3 cold shared bed")
	act(c, "wake_pair")
	check(c.breakfast.active and c.bubu == c.Evening.BEDSIDE, "pair wake lands by bed")
	act(c, "wash")
	key(c, KEY_TAB)
	check(c.lead_bubu, "switch Bubu next morning")
	act(c, "fridge")
	check(c.flat.door_open, "Bubu fridge after night")
	key(c, KEY_TAB)
	act(c, "fridge")
	c.offer_egg()
	act(c, "accept_egg")
	act(c, "prep")
	act(c, "stove")
	c.request("breakfast")
	c.request("share_meal")
	for i in 340:
		if c.breakfast.sharing:
			break
		tick(c, 1)
	tick(c, 360)
	check(c.life.flags.has("breakfast"), "shared breakfast next morning")
	act(c, "out")
	act(c, "leave_pair")
	check(c.life.place == "street", "leave together next morning")
	c.free()

	c = trial()
	c.album = folder
	tick(c, 3)
	check(c.life.day >= 1, "re-enter trial stays isolated")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("goodnight-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		shots = args[0]
		DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	both_leads()
	meals_and_sleep()
	furniture()
	eggs_pause_repeat()
	weekend_and_wake()
	compatibility()

	if graphical:
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var c = evening()
		c.set_process(true)
		await shot(c, "home_1280")
		await sample(2.0, "night_home_1280")
		c.request("night_sofa")
		until(c, "relax")
		tick(c, 200)
		await shot(c, "lean_1280")
		await sample(2.0, "lean_1280")
		tick(c, 380)
		c.request("night_bed")
		until(c, "hug")
		tick(c, 80)
		await shot(c, "hug_1280")
		until(c, "bedside")
		await shot(c, "bedside_1280")
		c.request("night_again")
		until(c, "bedside")
		c.request("night_tuck")
		tick(c, 150)
		await shot(c, "dream_1280")
		tick(c, 220)
		act(c, "next")
		await shot(c, "morning_1280")
		act(c, "wake_pair")
		await shot(c, "wake_1280")
		c.free()

		c = evening()
		c.set_process(true)
		await shot(c, "home_1120", Vector2i(1120, 630))
		c.request("night_sofa")
		until(c, "relax")
		tick(c, 200)
		await shot(c, "lean_1120", Vector2i(1120, 630))
		tick(c, 380)
		c.request("night_bed")
		until(c, "bedside")
		await shot(c, "bedside_1120", Vector2i(1120, 630))
		c.request("night_tuck")
		tick(c, 150)
		await shot(c, "dream_1120", Vector2i(1120, 630))
		await sample(2.0, "dream_1120")
		tick(c, 220)
		act(c, "next")
		await shot(c, "morning_1120", Vector2i(1120, 630))
		c.free()

	print("MORNING_NIGHT_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
