extends "res://tests/bear3d_phase9_check.gd"
## House dressing, cameras, leftover kitchen toys and original 2D handoff.
## Does not replace the 86/91 core replay. Fixtures are printed as FIXTURE.
const Doors = preload("res://scripts/bear3d_lab/hybrid/doors.gd")
var open_ms := 0.0
var cut_ms := 0.0

func capture(label: String, size := Vector2i(1280, 720)) -> void:
	if folder.is_empty():
		return
	if DisplayServer.get_name() != "headless":
		root.size = size
		DisplayServer.window_set_size(size)
		step(0.15)
	c.queue_redraw()
	await process_frame
	await process_frame
	await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png(folder.path_join(label + ".png")) == OK, label + " captured")
	if DisplayServer.get_name() != "headless":
		check(img.get_size() == size, "size " + label)

func tap_ui(id: String) -> void:
	if DisplayServer.get_name() == "headless":
		c.request(id)
		return
	c.queue_redraw()
	await process_frame
	for b in c.buttons:
		if b.id != id:
			continue
		var e := InputEventMouseButton.new()
		e.position = b.rect.get_center()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		c._input(e)
		return
	check(false, "no button " + id)

func flush_keys() -> void:
	for code in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_R, KEY_C, KEY_E, KEY_TAB]:
		var ev := InputEventKey.new()
		ev.keycode = code
		Input.parse_input_event(ev)
		Input.flush_buffered_events()

func reset_cam() -> void:
	if not k:
		return
	k.yaw = 0
	k.pitch = 0.52
	k.zoom = 1.0
	k.view = 0

func x(goal: float) -> void:
	reset_cam()
	for i in 8:
		var delta := goal - k.actors[k.lead].position.x
		if absf(delta) < 0.32:
			return
		walk(KEY_D if delta > 0 else KEY_A, minf(absf(delta), 3.4))

func z(goal: float) -> void:
	reset_cam()
	for i in 8:
		var delta := goal - k.actors[k.lead].position.z
		if absf(delta) < 0.32:
			return
		walk(KEY_S if delta > 0 else KEY_W, minf(absf(delta), 3.4))

func dressed() -> void:
	var found := false
	for child in home.suite.get_children():
		if child.get_script() == preload("res://scripts/bear3d_lab/home/decor.gd"):
			found = true
	check(found, "decor mounted")
	check(k.interior.extras.chair_idx.size() == 2, "chairs unchanged")
	check(k.nav.project(Vector3(7.75, 0, 1.04), k.RADIUS).is_equal_approx(Vector3(7.75, 0, 1.04)), "living aisle clear")

func to_hall() -> void:
	reset_cam()
	var p: Vector3 = k.actors[k.lead].position
	match home.area(p):
		"卧室":
			x(17.58)
			z(1.04)
			x(7.75)
		"浴室":
			z(8.55)
			x(7.75)
			z(1.04)
		"厨房":
			z(-0.85)
			x(7.75)
			z(1.04)
		_:
			x(7.75)
			z(1.04)

func to_fridge() -> void:
	to_hall()
	z(-0.85)
	x(-1.5)
	z(0.06)
	x(-4.4)
	at("fridge")

func house_act(id: String) -> void:
	c.request(id)
	settle()

func jump_clock(place: String, minutes: int) -> void:
	c.life.place = place
	c.life.minutes = minutes
	var today = s.life
	today.ticks = (c.life.day - 1) * today.DAY + minutes * today.MINUTE
	today.yier.fullness = c.life.needs[0]
	today.yier.energy = c.life.needs[1]
	c.sync_camera()

func house_round() -> void:
	key(KEY_E)
	settle()
	step(0.5)
	k = g.kitchen
	home = k
	check(g.in_kitchen and k != null, "wake in 3D house")
	if not k:
		return
	dressed()
	check(home.suite.lamps[0].light_energy < 0.3, "day lamps dim")
	await shot("bedroom")
	key(KEY_V)
	step(0.12)
	check(k.view == 1, "follow camera")
	await shot("follow")
	var t1 := Time.get_ticks_usec()
	key(KEY_V)
	step(0.2)
	cut_ms = float(Time.get_ticks_usec() - t1) / 1000.0
	check(k.cam.projection == Camera3D.PROJECTION_ORTHOGONAL, "overview")
	await shot("home_day")
	await capture("hud_1120", Vector2i(1120, 630))
	if DisplayServer.get_name() != "headless":
		root.size = Vector2i(1280, 720)
		DisplayServer.window_set_size(Vector2i(1280, 720))
	await capture("hud_1280", Vector2i(1280, 720))
	key(KEY_V)
	step(0.1)
	check(k.cam.projection == Camera3D.PROJECTION_PERSPECTIVE, "wide camera")
	reset_cam()
	key(KEY_TAB)
	z(6.7)
	check(k.actors[0].position == home.START[0], "independent feet")
	key(KEY_TAB)
	x(17.58)
	z(1.04)
	x(7.75)
	z(-0.85)
	x(-1.5)
	z(0.06)
	x(-4.4)
	at("fridge")
	use()
	use()
	check(k.holder == 0 and item() == "hand", "yier holds egg")
	key(KEY_G)
	check(k.holder == 0, "distance rejects pass")
	key(KEY_TAB)
	x(17.58)
	z(1.04)
	x(7.75)
	check(home.area(k.actors[1].position) == "客厅", "bubu living side")
	key(KEY_TAB)
	check(home.area(k.actors[0].position) == "厨房", "yier kitchen side")
	key(KEY_G)
	check(k.holder == 0, "refuse pass through wall")
	key(KEY_TAB)
	z(-0.85)
	x(-2.2)
	z(0.4)
	check(k.valid_pair(k.actors[0].position, k.actors[1].position), "squeeze past chairs")
	key(KEY_TAB)
	check(k.lead == 0 and k.holder == 0, "yier holds to pass")
	key(KEY_G)
	step(0.5)
	check(k.holder == 1 and item() == "hand", "pass to bubu")
	key(KEY_TAB)
	key(KEY_G)
	step(0.5)
	check(k.holder == 0 and item() == "hand", "pass back to yier")
	key(KEY_TAB)
	await shot("passed")
	z(-0.85)
	x(-4.4)
	z(0.06)
	at("fridge")
	use()
	check(item() == "fridge" and k.holder < 0, "egg home")
	key(KEY_TAB)
	z(-0.85)
	x(7.75)
	z(1.04)
	x(17.58)
	z(3.7)
	x(23.55)
	key(KEY_TAB)
	k.yaw = PI
	step(0.25)
	await shot("kitchen_back")
	k.yaw = 0
	x(-1.55)
	z(7.2)
	x(0.33)
	at("wash")
	var washed: int = c.life.minutes
	use()
	check(c.life.flags.has("wash") and c.life.minutes == washed + 15, "one wash")
	use()
	check(c.life.minutes == washed + 15, "wash stays once")
	await shot("bath")
	z(9.55)
	x(-3.1)
	k.yaw = 2.4
	step(0.2)
	check(k.cam.current, "camera against bath wall")
	k.yaw = 0
	z(8.55)
	x(7.75)
	z(6.21)
	x(11.7)
	at("relax")
	await shot("living")
	key(KEY_SPACE)
	var parked: Vector3 = k.actors[k.lead].position
	walk(KEY_D, 1.1)
	check(k.actors[k.lead].position == parked, "space pauses")
	key(KEY_SPACE)
	c.resting = false
	key(KEY_P)
	step(0.1)
	check(c.phone.page != "", "phone in house")
	for i in 6:
		if c.phone.page == "":
			break
		key(KEY_ESCAPE)
		key(KEY_P)
		step(0.05)
	c.phone.page = ""
	check(c.phone.page == "" and g.in_kitchen, "phone closed")
	var hold := InputEventKey.new()
	hold.keycode = KEY_W
	hold.pressed = true
	Input.parse_input_event(hold)
	Input.flush_buffered_events()
	key(KEY_K)
	hold = hold.duplicate()
	hold.pressed = false
	Input.parse_input_event(hold)
	Input.flush_buffered_events()
	flush_keys()
	c.resting = false
	check(not g.in_kitchen and c.life.place in ["home", "night"], "leave while holding W")
	key(KEY_K)
	step(0.3)
	k = g.kitchen
	home = k
	check(g.in_kitchen, "back to 3D")
	reset_cam()
	to_fridge()
	use()
	use()
	x(-1.55)
	z(-1.23)
	x(-1.42)
	at("prep")
	use()
	x(1.48)
	at("stove")
	use()
	check(item() == "plate", "3D cooked")
	key(KEY_K)
	step(0.4)
	check(not g.in_kitchen and item() == "plate", "plate shared with 2D")
	house_act("breakfast")
	check(c.life.flags.has("breakfast") and item() != "plate", "2D ate 3D meal")
	print("FIXTURE night 19:30, erase cook/dinner/ingredient for 2D cook → 3D eat")
	c.life.flags.erase("cook")
	c.life.flags.erase("dinner")
	c.life.flags.erase("ingredient")
	c.flat.door_open = false
	jump_clock("night", 19 * 60 + 30)
	house_act("fridge")
	house_act("fridge")
	house_act("prep")
	house_act("stove")
	check(item() == "plate", "2D cooked")
	key(KEY_K)
	step(0.35)
	k = g.kitchen
	home = k
	check(g.in_kitchen, "night 3D")
	check(home.suite.lamps[0].light_energy > 0.5, "evening lamps")
	reset_cam()
	key(KEY_V)
	key(KEY_V)
	step(0.15)
	await shot("home_night")
	key(KEY_V)
	reset_cam()
	x(1.84)
	z(1.78)
	at("table")
	var clock: int = c.life.minutes
	use()
	check(c.life.flags.has("cook") and c.life.minutes == clock + 25, "3D ate 2D meal")
	await shot("dinner")
	to_hall()
	z(8.55)
	x(-3.1)
	z(9.55)
	at("bath")
	clock = c.life.minutes
	use()
	check(c.life.flags.has("bath") and c.life.minutes == clock + 20, "one bath")
	use()
	check(c.life.minutes == clock + 20, "bath stays once")
	await shot("tub")
	to_hall()
	x(17.58)
	z(7.2)
	x(21.2)
	at("play")
	clock = c.life.minutes
	use()
	check(c.life.flags.has("play") and c.life.minutes == clock + 75, "one play")
	await shot("computer")
	print("FIXTURE library=[0] owned book, finish reader for once-a-day read")
	c.life.library.append(0)
	x(17.58)
	z(-1.85)
	x(18.15)
	at("read")
	clock = c.life.minutes
	use()
	check(c.life.panel == "library" and not g.in_kitchen, "choose owned book")
	key(KEY_E)
	check(c.life.panel == "reader", "reader")
	key(KEY_E)
	key(KEY_E)
	step(0.5)
	check(c.life.flags.has("read") and c.life.minutes == clock + 25, "finish reader reward")
	check(g.in_kitchen, "return after read")
	k = g.kitchen
	home = k
	c.life.library.clear()
	to_hall()
	z(-1.95)
	x(13.8)
	at("visit")
	clock = c.life.minutes
	use()
	check(c.life.flags.has("visit") and c.life.minutes == clock + 25, "night invite once")
	use()
	check(c.life.minutes == clock + 25, "invite stays once")
	await shot("foyer")
	to_hall()
	x(17.66)
	z(3.4)
	x(21.82)
	at("sleep")
	use()
	check(c.life.place == "report" and not g.in_kitchen, "sleep to report")
	if c.life.place == "report":
		act("next")
		act("wake")
		check(g.in_kitchen and c.life.day == 2, "new day")
		k = g.kitchen
		home = k
		print("FIXTURE day=3 for morning phone event")
		c.life.day = 3
		to_hall()
		z(-1.95)
		x(13.8)
		at("visit")
		clock = c.life.minutes
		use()
		use()
		check(c.life.minutes == clock + 10 and c.life.flags.has("event"), "daily event once")
	print("HOUSE_VIEW_CUT_MS ", snapped(cut_ms, 0.1))

func approach_pass() -> void:
	for i in 18:
		if k.can_pass():
			return
		var other: Vector3 = k.actors[1 - k.lead].position
		var p: Vector3 = k.actors[k.lead].position
		var gap := p.distance_to(other)
		if k.can_pass():
			return
		if gap <= k.GAP + 0.2:
			break
		var dir := other - p
		if absf(dir.x) >= absf(dir.z):
			x(p.x + signf(dir.x) * minf(absf(dir.x) - 2.35, 1.1))
		else:
			z(p.z + signf(dir.z) * minf(absf(dir.z) - 2.35, 1.1))
	check(k.can_pass(), "close enough to pass")

func weekend_round() -> void:
	print("FIXTURE day=6 start_weekend for Saturday out")
	c.life.day = 6
	c.life.minutes = 450
	c.life.start_weekend()
	key(KEY_E)
	settle()
	step(0.4)
	k = g.kitchen
	home = k
	check(g.in_kitchen and c.life.weekend(), "weekend wake")
	if not k:
		return
	reset_cam()
	key(KEY_TAB)
	z(6.7)
	key(KEY_TAB)
	x(17.58)
	z(1.04)
	x(7.75)
	z(-0.85)
	x(-1.55)
	z(7.2)
	x(0.33)
	at("wash")
	use()
	z(8.55)
	x(7.75)
	z(-2.42)
	x(9.25)
	at("out")
	use()
	check(c.outdoors and c.life.place == "street" and c.life.weekend(), "weekend out")
	await shot("weekend")

func remote_round() -> void:
	key(KEY_E)
	settle()
	step(0.4)
	k = g.kitchen
	home = k
	check(g.in_kitchen, "weekday wake")
	if not k:
		return
	reset_cam()
	key(KEY_TAB)
	z(6.7)
	key(KEY_TAB)
	x(17.58)
	z(1.04)
	x(7.75)
	z(-0.85)
	x(-1.55)
	z(7.2)
	x(0.33)
	at("wash")
	use()
	z(8.55)
	x(7.75)
	z(6.21)
	x(11.7)
	at("relax")
	key(KEY_P)
	key(KEY_3)
	key(KEY_2)
	key(KEY_3)
	key(KEY_P)
	check(home.solo and not k.actors[1].visible and s.life.bubu.order_id == "pine_01", "dispatch from living")
	var saved: Vector3 = k.actors[0].position
	key(KEY_TAB)
	check(c.outdoors and s.life.lead_id == "bubu", "remote street")
	await shot("remote")
	key(KEY_F2)
	await close_game()
	launch()
	await process_frame
	key(KEY_F3)
	step(0.3)
	check(c.outdoors and s.life.lead_id == "bubu", "remote cold load")
	key(KEY_TAB)
	step(0.3)
	k = g.kitchen
	home = k
	check(g.in_kitchen and home.solo and k.actors[0].position == saved, "tab home after cold load")
	x(7.75)
	z(0)
	x(9.25)
	z(-2.42)
	at("out")
	use()
	check(c.outdoors and c.life.place == "street", "front door")
	key(KEY_1)
	step(15)
	key(KEY_E)
	check(c.life.place == "lobby", "commute")
	for action in ["lift", "work", "lunch", "meeting", "work", "director", "team", "work", "leave"]:
		act(action)
	check(s.life.together and s.life.bubu.income == 18 and c.life.flags.has("paid"), "pickup paid once")
	key(KEY_1)
	step(15)
	key(KEY_E)
	step(0.4)
	check(g.in_kitchen and c.life.place == "night" and not home.solo, "return inside together")
	await shot("reunion")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name() != "headless":
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	scratch = OS.get_temp_dir().path_join("bear9w-" + str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	launch()
	await process_frame
	await house_round()
	DirAccess.remove_absolute(c.save_path)
	await close_game()
	launch()
	await process_frame
	await weekend_round()
	DirAccess.remove_absolute(c.save_path)
	await close_game()
	launch()
	await process_frame
	await remote_round()
	DirAccess.remove_absolute(c.save_path)
	await close_game()
	DirAccess.remove_absolute(scratch)
	print("BEAR_PHASE9_WRAP ", "PASS" if failures == 0 else "FAIL", " / ", checks)
	quit(0 if failures == 0 else 1)
