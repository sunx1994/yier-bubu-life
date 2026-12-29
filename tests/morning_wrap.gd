extends SceneTree
## Stage A wrap checks. Keeps the original 40 morning assertions untouched.
## Headless by default. With a window, pass -- OUTPUT to save wrap stills and timings.

var failures := 0
var checks := 0
var folder := ""
var graphical := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("WRAP " + why)

func key(c, code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	c._input(e)

func tick(c, n: int) -> void:
	for i in n:
		c._process(1.0 / 60.0)

func take(c) -> Array:
	return [c.life.place, c.life.day, c.life.minutes, c.life.coins, c.life.needs.duplicate(),
		c.life.flags.duplicate(true), c.life.work, c.life.phone.duplicate(true)]

func fresh():
	var c = load("res://morning.tscn").instantiate()
	c.testing = true
	root.add_child(c)
	c.set_process(false)
	key(c, KEY_E)
	key(c, KEY_TAB)
	tick(c, 185)
	check(c.life.place == "home" and c.animation == "", "wake")
	return c

func release_wait(c) -> void:
	c.walk_room(1.0 / 60.0, Vector2.ZERO)

func walk_until_hug(c) -> bool:
	for i in 300:
		if c.phase != c.Phase.WALK:
			break
		tick(c, 1)
		if not c.flat.can_stand(c.bubu) or not c.flat.can_stand(c.room_pos):
			return false
	return c.phase == c.Phase.HUG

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
		c._process(1.0 / 60.0)
	var elapsed := (Time.get_ticks_usec() - start) * 0.000001
	print(label, "  fps=", snappedf(count / elapsed, 0.1), "  peak_ms=", snappedf(peak, 0.1))

func finish_morning(c) -> Array:
	c.request("wash")
	tick(c, 450)
	check(c.life.flags.has("wash"), "wash")
	var result := [take(c)]
	c.request("out")
	tick(c, 260)
	check(c.life.place == "street", "exit")
	result.append(take(c))
	return result

func run() -> void:
	var args := OS.get_cmdline_user_args()
	graphical = DisplayServer.get_name() != "headless"
	if not args.is_empty():
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)

	var classic = load("res://main.tscn").instantiate()
	classic.testing = true
	root.add_child(classic)
	classic.set_process(false)
	key(classic, KEY_E)
	key(classic, KEY_TAB)
	tick(classic, 185)
	var baseline := finish_morning(classic)
	classic.free()

	# Switch both ways, previous lead stops, positions stay.
	var c = fresh()
	var after_wake := take(c)
	var yier: Vector2 = c.room_pos
	var bubu: Vector2 = c.bubu
	key(c, KEY_TAB)
	check(c.lead_bubu and c.room_pos == yier and c.bubu == bubu, "tab to bubu keeps places")
	release_wait(c)
	c.walk_room(0.12, Vector2.LEFT)
	var moved: Vector2 = c.bubu
	check(moved != bubu and c.room_pos == yier, "bubu walks alone")
	key(c, KEY_TAB)
	check(not c.lead_bubu and c.bubu == moved, "tab back to yier")
	release_wait(c)
	c.walk_room(0.12, Vector2.ZERO)
	check(c.bubu == moved, "bubu stops after switch")
	c.walk_room(0.12, Vector2.LEFT)
	check(c.room_pos != yier and c.bubu == moved, "yier walks alone")
	c.free()

	c = fresh()
	await shot(c, "home")
	c.free()

	# Both bears can start a hug, including a longer furniture detour.
	for brown in [false, true]:
		c = fresh()
		c.room_pos = Vector2(12.5, 4.25)
		c.bubu = Vector2(5.875, 5.375)
		if brown:
			key(c, KEY_TAB)
		c.ask()
		key(c, KEY_E)
		check(c.phase == c.Phase.WALK, "detour starts brown=" + str(brown))
		check(walk_until_hug(c), "detour hug brown=" + str(brown))
		tick(c, 70)
		check(c.phase == c.Phase.HUG, "detour still hugging brown=" + str(brown))
		if brown:
			await shot(c, "hug_bubu_lead")
		else:
			await shot(c, "hug_yier_lead")
		tick(c, 134)
		check(c.phase == c.Phase.FREE and take(c) == after_wake, "detour release brown=" + str(brown))
		c.free()

	# Start across the room so there is still a walk to cancel after waking side by side.
	c = fresh()
	c.bubu = c.SOFA
	key(c, KEY_TAB)
	c.ask()
	key(c, KEY_E)
	key(c, KEY_E)
	check(c.phase == c.Phase.WALK, "double confirm stays walking")
	tick(c, 18)
	check(c.phase == c.Phase.WALK and c.bubu != c.SOFA, "still walking toward partner")
	key(c, KEY_ESCAPE)
	var stopped: Vector2 = c.bubu
	tick(c, 30)
	check(c.phase == c.Phase.FREE and c.bubu == stopped and c.lead_bubu, "cancel mid approach")
	await shot(c, "cancel")
	c.ask()
	key(c, KEY_E)
	check(walk_until_hug(c), "repeat hug after cancel")
	tick(c, 204)
	check(c.phase == c.Phase.FREE, "repeat hug releases")
	c.ask()
	key(c, KEY_E)
	check(walk_until_hug(c), "second repeat hug")
	tick(c, 204)
	check(take(c) == after_wake, "repeat hugs cost nothing")
	c.free()

	# Phone, pause, wake close-up and wash swallow pair input.
	c = fresh()
	key(c, KEY_P)
	key(c, KEY_TAB)
	check(c.phone.page != "" and not c.lead_bubu, "phone blocks tab")
	key(c, KEY_P)
	key(c, KEY_ESCAPE)
	key(c, KEY_TAB)
	check(c.paused and not c.lead_bubu, "pause blocks tab")
	key(c, KEY_ESCAPE)
	c.free()

	c = load("res://morning.tscn").instantiate()
	c.testing = true
	root.add_child(c)
	c.set_process(false)
	key(c, KEY_E)
	tick(c, 20)
	check(c.animation == "wake", "wake close-up")
	key(c, KEY_TAB)
	check(not c.lead_bubu, "wake blocks tab")
	tick(c, 170)
	c.free()

	c = fresh()
	c.request("wash")
	for i in 450:
		if c.animation == "wash":
			break
		tick(c, 1)
	check(c.animation == "wash", "wash cut-in starts")
	key(c, KEY_TAB)
	key(c, KEY_E)
	tick(c, 8)
	check(not c.lead_bubu and c.animation == "wash" and c.phase == c.Phase.FREE, "wash blocks pair input")
	tick(c, 450)
	check(c.life.flags.has("wash"), "wash completes")
	await shot(c, "wash")
	c.free()

	# Egg stays with Yier; hug is refused until paws are free.
	c = fresh()
	c.life.flags.ingredient = "hand"
	c.flat.door_open = true
	key(c, KEY_TAB)
	check(c.lead_bubu and c.life.flags.ingredient == "hand", "switch keeps egg")
	c.ask()
	check(c.phase == c.Phase.FREE and c.life.flags.ingredient == "hand", "egg blocks hug")
	key(c, KEY_TAB)
	check(not c.lead_bubu and c.life.flags.ingredient == "hand" and c.flat.door_open, "egg still yier's")
	c.free()

	# Skip greeting, then hug and return to Yier. Both mornings match the original.
	c = fresh()
	check(finish_morning(c) == baseline, "skip greeting matches original")
	c.free()
	c = fresh()
	key(c, KEY_TAB)
	c.ask()
	key(c, KEY_E)
	check(walk_until_hug(c), "hug before wash")
	tick(c, 204)
	key(c, KEY_TAB)
	check(not c.lead_bubu, "back to yier after hug")
	check(finish_morning(c) == baseline, "hug then wash matches original")
	c.free()

	# Display captures and timings.
	if graphical:
		root.size = Vector2i(1280, 720)
		DisplayServer.window_set_size(Vector2i(1280, 720))
		c = fresh()
		await measure(c, 1.2, "home_idle_1280")
		await shot(c, "home_1280")
		key(c, KEY_TAB)
		tick(c, 20)
		release_wait(c)
		c.bubu = Vector2(9.7, 6.35)
		for i in 16:
			c.walk_room(1.0 / 60.0, Vector2.RIGHT)
		await measure(c, 0.8, "bubu_walk_1280")
		await shot(c, "walk")
		c.room_pos = Vector2(7.2, 6.55)
		c.bubu = Vector2(8.6, 6.55)
		c.stepping = false
		await shot(c, "occlude_front")
		c.room_pos = Vector2(7.2, 5.05)
		c.bubu = Vector2(8.8, 5.05)
		await shot(c, "occlude_back")
		c.room_pos = Vector2(12.5, 4.25)
		c.bubu = Vector2(11.25, 4.5)
		c.ask()
		key(c, KEY_E)
		walk_until_hug(c)
		tick(c, 70)
		await shot(c, "hug")
		tick(c, 140)
		key(c, KEY_TAB)
		c.request("wash")
		tick(c, 450)
		await shot(c, "wash_ready")
		c.free()

		root.size = Vector2i(1120, 630)
		DisplayServer.window_set_size(Vector2i(1120, 630))
		c = fresh()
		await measure(c, 1.0, "home_idle_1120")
		await shot(c, "home_1120", Vector2i(1120, 630))
		key(c, KEY_TAB)
		tick(c, 24)
		await shot(c, "switch_1120", Vector2i(1120, 630))
		c.free()

	print("MORNING_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
