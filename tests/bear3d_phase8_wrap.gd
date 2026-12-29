extends "res://tests/bear3d_phase8_check.gd"
## Kitchen furniture, toys, cameras and leftover 07 shop clicks. Does not replace 74/82.
const Doors = preload("res://scripts/bear3d_lab/hybrid/doors.gd")
const Social = preload("res://scripts/colleagues.gd")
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

func slide(code: Key, meters: float) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	for i in roundi(meters / 2.9 * 60):
		c._process(1.0 / 60)
	ev = InputEventKey.new()
	ev.keycode = code
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	c._process(0.05)

func _axis_key(local: Vector3, prefer_x: bool) -> Key:
	if prefer_x:
		return KEY_D if local.x > 0.0 else KEY_A
	return KEY_S if local.z > 0.0 else KEY_W

func steer(target: Vector3, tries := 24, required := true) -> void:
	target.y = 0.0
	for i in tries:
		var pos: Vector3 = k.actors[k.lead].position
		pos.y = 0.0
		var gap := pos.distance_to(target)
		if gap <= 0.58:
			return
		var local := (target - pos).rotated(Vector3.UP, -k.yaw)
		var prefer_x := absf(local.x) >= absf(local.z)
		var code := _axis_key(local, prefer_x)
		slide(code, minf(gap, 0.9))
		var now: Vector3 = k.actors[k.lead].position
		now.y = 0.0
		if now.distance_to(pos) < 0.03:
			slide(_axis_key(local, not prefer_x), minf(gap, 0.9))
	var end: Vector3 = k.actors[k.lead].position
	end.y = 0.0
	if required and end.distance_to(target) > 1.28:
		print("STEER want ", target, " at ", end, " lead=", k.lead, " other=", k.actors[1 - k.lead].position)
		check(false, "steer " + str(target))
	elif required:
		check(true, "steer " + str(target))

func aisle() -> Vector3:
	return Vector3(-2.28, 0.0, -1.16)

func go_aisle() -> void:
	var pos: Vector3 = k.actors[k.lead].position
	if pos.z > -1.16:
		steer(Vector3(pos.x, 0.0, -1.16), 24, false)
	pos = k.actors[k.lead].position
	if pos.x < -2.28:
		steer(Vector3(-2.28, 0.0, -1.16), 24, false)
	steer(aisle())

func go_fridge() -> void:
	steer(Vector3(-2.2, 0.0, k.actors[k.lead].position.z))
	steer(Vector3(-2.2, 0.0, 0.4))
	steer(k.STATIONS.fridge)

func go_table() -> void:
	steer(Vector3(1.84, 0.0, k.actors[k.lead].position.z))
	steer(k.STATIONS.table)

func approach_partner() -> void:
	for i in 14:
		if k.can_pass():
			return
		steer(k.actors[1 - k.lead].position, 4, false)
	check(k.can_pass(), "close enough to pass")

func walk_street(spot: Vector3, budget := 24.0) -> void:
	var d = s.day_state
	d.manual = true
	for i in roundi(budget * 40):
		if d.yier.pos.distance_to(spot) <= 1.2:
			break
		var dir: Vector3 = spot - d.yier.pos
		dir.y = 0.0
		d.step(dir.normalized(), true)
	d.to_room(c.life)
	s._sync(0.0, true)

func wheel(up: bool) -> void:
	var e := InputEventMouseButton.new()
	e.pressed = true
	e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
	k.mouse_input(e)

func kitchen_round() -> void:
	key(KEY_K)
	check(not g.in_kitchen, "need wake first")
	key(KEY_E)
	settle()
	step(0.3)
	var t0 := Time.get_ticks_usec()
	key(KEY_K)
	step(0.35)
	open_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	k = g.kitchen
	check(g.in_kitchen and k != null and k.interior.extras != null, "kitchen extras")
	if not k:
		return
	var extras = k.interior.extras
	check(extras.seats.size() == 2 and extras.chair_idx.size() == 2, "two chairs")
	check(k.valid_pair(k.SPAWN[0], k.SPAWN[1]), "default spawn clear")
	check(k.nav.project(k.STATIONS.table, k.RADIUS).is_equal_approx(k.STATIONS.table), "left dining clear")
	check(k.nav.project(k.STATIONS.fridge, k.RADIUS).is_equal_approx(k.STATIONS.fridge), "fridge stand clear")
	await shot("home")
	await capture("hud_kitchen_1120", Vector2i(1120, 630))
	if DisplayServer.get_name() != "headless":
		root.size = Vector2i(1280, 720)
		DisplayServer.window_set_size(Vector2i(1280, 720))
	var t1 := Time.get_ticks_usec()
	key(KEY_V)
	step(0.25)
	cut_ms = float(Time.get_ticks_usec() - t1) / 1000.0
	check(k.view == 1, "follow camera")
	await shot("follow")
	key(KEY_V)
	step(0.2)
	check(k.view == 2, "top camera")
	await shot("top")
	key(KEY_V)
	check(k.view == 0, "wide camera")
	k.yaw = PI
	step(0.25)
	await shot("back")
	k.yaw = 0
	k.zoom = 1.0
	flush_keys()
	step(0.2)
	wheel(false)
	check(k.zoom > 1.0, "zoom out")
	wheel(true)
	wheel(true)
	check(k.zoom <= 1.0, "zoom in")
	k.zoom = 1.0
	go_aisle()
	steer(extras.SINK_STAND)
	check(extras.near_sink(k.actors[k.lead].position), "at sink")
	flush_keys()
	key(KEY_R)
	step(0.4)
	check(extras.tap_on and extras.water.visible, "tap on")
	await shot("sink")
	flush_keys()
	key(KEY_R)
	step(0.35)
	check(not extras.tap_on, "tap off")
	steer(extras.CUP_STAND)
	key(KEY_C)
	step(0.2)
	check(extras.cup_held and extras.cup_bearer == 0, "cup in yier paw")
	await shot("cup")
	key(KEY_C)
	step(0.15)
	check(not extras.cup_held and extras.cup.position.is_equal_approx(extras.CUP_HOME), "cup home")
	key(KEY_K)
	check(not g.in_kitchen, "leave resets")
	key(KEY_K)
	check(g.in_kitchen and not extras.tap_on and not extras.cup_held, "toys reset on reenter")
	key(KEY_TAB)
	check(k.lead == 1, "bubu leads")
	go_fridge()
	check(k.nearest() == "fridge", "bubu at fridge")
	use()
	use()
	check(item() == "hand" and k.holder == 1, "bubu took egg")
	approach_partner()
	key(KEY_G)
	step(0.5)
	check(k.holder == 0 and item() == "hand", "reverse pass")
	await shot("passed")
	steer(k.SPAWN[1], 24, false)
	key(KEY_TAB)
	check(k.lead == 0, "yier holds")
	go_fridge()
	use()
	check(item() == "fridge" and k.holder < 0, "put egg back")
	use()
	use()
	steer(k.STATIONS.prep)
	use()
	check(item() == "board", "placed")
	use()
	check(item() == "hand" and k.holder == 0, "took from board")
	use()
	check(item() == "board", "board again")
	key(KEY_P)
	key(KEY_5)
	key(KEY_5)
	key(KEY_P)
	check(not k.actors[1].stars_on, "wardrobe in kitchen")
	key(KEY_TAB)
	steer(Vector3(-2.2, 0, 1.6))
	var gap := k.actors[0].position.distance_to(k.actors[1].position)
	check(gap >= k.GAP - 0.05, "door squeeze keeps gap")
	var run := InputEventKey.new()
	run.keycode = KEY_SHIFT
	run.pressed = true
	Input.parse_input_event(run)
	Input.flush_buffered_events()
	walk(KEY_S, 2.4)
	run = run.duplicate()
	run.pressed = false
	Input.parse_input_event(run)
	Input.flush_buffered_events()
	check(k.valid_pair(k.actors[0].position, k.actors[1].position), "edge run")
	key(KEY_TAB)
	go_table()
	check(k.nearest() == "table" and k.actors[k.lead].position.x < 2.05, "table from the west")
	await shot("table")
	extras.set_layout(k, "gather")
	check(extras.layout == "gather", "second layout")
	check(k.valid_pair(k.SPAWN[0], k.SPAWN[1]), "gather keeps spawn")
	go_table()
	check(k.nearest() == "table", "gather still reaches table")
	go_fridge()
	check(k.nearest() == "fridge", "gather still reaches fridge")
	extras.set_layout(k, "default")
	key(KEY_SPACE)
	var parked: Vector3 = k.actors[k.lead].position
	walk(KEY_D, 1.2)
	check(k.actors[k.lead].position == parked, "space pauses")
	key(KEY_SPACE)
	key(KEY_P)
	key(KEY_3)
	key(KEY_2)
	key(KEY_P)
	check(s.life.bubu.order_id == "", "kitchen blocks dispatch")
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
	check(not g.in_kitchen and c.life.place in ["home", "night"], "leave while holding W")
	c.life.place = "night"
	c.life.minutes = 19 * 60 + 30
	c.life.flags.erase("cook")
	c.life.flags.erase("dinner")
	c.life.flags.erase("ingredient")
	c.flat.door_open = false
	c.sync_camera()
	key(KEY_K)
	check(g.in_kitchen and item() == "fridge", "night kitchen")
	go_fridge()
	use()
	use()
	steer(k.STATIONS.prep)
	use()
	steer(k.STATIONS.stove)
	use()
	go_table()
	var clock: int = c.life.minutes
	use()
	check(c.life.flags.has("cook") and c.life.minutes == clock + 25, "dinner in 3D")
	await shot("dinner")
	key(KEY_K)
	key(KEY_P)
	key(KEY_3)
	key(KEY_2)
	key(KEY_P)
	check(s.life.bubu.order_id != "", "dispatch in living room")
	key(KEY_K)
	check(not g.in_kitchen, "busy bubu not recalled")
	print("KITCHEN_OPEN_MS ", snapped(open_ms, 0.1), " VIEW_CUT_MS ", snapped(cut_ms, 0.1))

func street_round() -> void:
	key(KEY_E)
	settle()
	act("wash")
	act("out")
	check(c.outdoors, "street for shops")
	key(KEY_M)
	check(c.phone.page == "map", "map open")
	await tap_ui("go_cafe")
	check(c.phone.page == "" and s.life.yier.leisure == "cafe", "map click cafe")
	await capture("map_cafe")
	for i in 220:
		if s.life.at_place(s.life.yier, "cafe"):
			break
		c._process(0.1)
	check(Doors.nearby(s.life) == "cafe", "cafe curb")
	key(KEY_E)
	check(c.life.place == "store" and c.store.kind == "cafe", "weekday cafe alone")
	await capture("cafe")
	c.request("shop_exit")
	settle()
	c.interact("reset")
	c.life.day = 6
	c.life.minutes = 450
	c.life.bonds["0"] = 40
	c.life.start_weekend()
	c.new_pair()
	act("wake")
	act("wash")
	act("out")
	check(c.life.weekend() and c.life.flags.has("off"), "weekend street")
	walk_street(s.world.get_location("cafe").get("entrance", s.world.get_location("cafe").position), 28.0)
	for i in 80:
		if Doors.nearby(s.life) == "cafe":
			break
		c._process(0.1)
	key(KEY_E)
	check(c.life.panel == "outing" and c.outdoors, "weekend invite")
	await capture("outing")
	key(KEY_ESCAPE)
	check(c.life.panel == "" and c.outdoors, "cancel outing")
	key(KEY_E)
	key(KEY_E)
	check(c.life.place == "store" and not c.life.flags.has("partner"), "enter shop alone")
	await capture("hud_1280", Vector2i(1280, 720))
	if c.life.place == "store":
		c.request("shop_exit")
		settle()
	await capture("hud_1120", Vector2i(1120, 630))

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name() != "headless":
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	scratch = OS.get_temp_dir().path_join("bear8w-" + str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	launch()
	await process_frame
	await kitchen_round()
	DirAccess.remove_absolute(c.save_path)
	await close_game()
	launch()
	await process_frame
	await street_round()
	DirAccess.remove_absolute(c.save_path)
	await close_game()
	DirAccess.remove_absolute(scratch)
	print("BEAR_PHASE8_WRAP ", "PASS" if failures == 0 else "FAIL", " / ", checks)
	quit(0 if failures == 0 else 1)
