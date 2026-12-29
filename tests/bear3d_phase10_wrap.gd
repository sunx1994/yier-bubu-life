extends "res://tests/bear3d_phase10_check.gd"
## Office dressing, cameras, jobs and original 2D handoff.
## Does not replace the 51/53 core replay. Fixtures are printed as FIXTURE.
const Social = preload("res://scripts/colleagues.gd")
var open_ms := 0.0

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
	c.request(id)

func flush_keys() -> void:
	for code in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_C, KEY_E, KEY_TAB, KEY_K]:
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
		if not k:
			return
		var delta := goal - k.actors[k.lead].position.x
		if absf(delta) < 0.32:
			return
		walk(KEY_D if delta > 0 else KEY_A, minf(absf(delta), 3.4))

func z(goal: float) -> void:
	reset_cam()
	for i in 8:
		if not k:
			return
		var delta := goal - k.actors[k.lead].position.z
		if absf(delta) < 0.32:
			return
		walk(KEY_S if delta > 0 else KEY_W, minf(absf(delta), 3.4))

func hold(code: Key, seconds: float) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	for i in roundi(seconds * 60.0):
		c._process(1.0 / 60.0)
	ev = InputEventKey.new()
	ev.keycode = code
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	c._process(0.05)

func go(id: String) -> void:
	c.request(id)
	settle()

func click_floor(point: Vector2) -> void:
	var r = game.office
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.position = r.cam.unproject_position(r.Floor.world(point))
	tap.pressed = true
	c._input(tap)
	settle()

func commute_to_lobby() -> void:
	key(KEY_E)
	settle()
	step(0.4)
	k = g.kitchen
	check(g.in_kitchen and k != null, "house in private slot")
	if not k:
		return
	x(17.58)
	z(1.04)
	x(7.75)
	z(8.55)
	x(0.33)
	z(7.1)
	at("wash")
	use()
	z(8.55)
	x(7.75)
	z(0)
	x(9.25)
	z(-2.42)
	at("out")
	key(KEY_P)
	key(KEY_3)
	key(KEY_2)
	key(KEY_3)
	key(KEY_P)
	use()
	check(c.outdoors and s.life.bubu.order_id == "pine_01", "dispatch and leave")
	key(KEY_1)
	step(15)
	key(KEY_E)
	check(c.life.place == "lobby", "reach company")

func lift_in() -> void:
	key(KEY_E)
	settle()
	step(0.5)
	var r = game.office
	check(r != null and c.life.place == "office" and r.visible and r.cam.current, "lift to office")
	if r:
		check(not s.visible and not k.visible, "no other world")

func dressed() -> void:
	var r = game.office
	var found := false
	for child in r.suite.get_children():
		if child.get_script() == preload("res://scripts/bear3d_lab/office/decor.gd"):
			found = true
	check(found, "decor mounted")
	check(r.suite.colleagues.size() == 7, "seven colleagues")
	check(r.suite.partitions.size() == 3, "cutaway walls")
	check(c.hq.can_stand(Vector2(7.625, 4.75)), "aisle still walkable")
	check(not c.hq.can_stand(Vector2(3, 8)), "desk interior still blocked")

func fixture_minutes(minutes: int) -> void:
	print("FIXTURE minutes=", minutes)
	c.life.minutes = minutes
	s.life.ticks = (c.life.day - 1) * s.life.DAY + minutes * s.life.MINUTE

func fixture_job(job: int) -> void:
	print("FIXTURE job=", job)
	c.life.job = job

func admin_day() -> void:
	launch()
	await process_frame
	commute_to_lobby()
	lift_in()
	var r = game.office
	if not r:
		return
	dressed()
	check(c.life.job_index() == 0 and c.life.work_name() == "整理邮件", "admin first task")
	key(KEY_V)
	check(r.overview, "overview")
	await shot("office")
	await capture("hud_1120", Vector2i(1120, 630))
	if DisplayServer.get_name() != "headless":
		root.size = Vector2i(1280, 720)
		DisplayServer.window_set_size(Vector2i(1280, 720))
	await capture("hud_1280", Vector2i(1280, 720))
	var t1 := Time.get_ticks_usec()
	key(KEY_V)
	step(0.2)
	open_ms = float(Time.get_ticks_usec() - t1) / 1000.0
	check(not r.overview, "follow")
	await shot("follow")
	var yaw0: float = r.yaw
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_RIGHT
	down.pressed = true
	c._input(down)
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(120, 16)
	c._input(motion)
	down.pressed = false
	c._input(down)
	check(not is_equal_approx(r.yaw, yaw0), "orbit yaw")
	var point := Vector2(7.625, 4.75)
	click_floor(point)
	check(c.room_pos.distance_to(point) < 0.2, "orbit then click floor")
	var start := c.room_pos
	key(KEY_K)
	check(not r.visible and c.room_pos == start, "original HQ")
	key(KEY_K)
	check(r.visible and c.room_pos == start, "back at same feet")
	key(KEY_ESCAPE)
	check(c.paused, "escape pauses")
	hold(KEY_D, 0.25)
	check(c.room_pos == start, "paused blocks walk")
	key(KEY_ESCAPE)
	check(not c.paused, "resume")
	key(KEY_P)
	step(0.1)
	check(c.phone.page != "", "phone in office")
	key(KEY_P)
	step(0.1)
	check(c.phone.page == "" and r.visible, "phone closes")
	go("chat")
	check(c.life.flags.has("chat"), "chat once")
	var social: int = int(c.life.needs[3])
	go("chat")
	check(int(c.life.needs[3]) == social, "chat stays once")
	key(KEY_E)
	for i in 200:
		if c.timer > 0:
			break
		c._process(0.05)
	check(c.animation == "work" and r.suite.chair.visible, "work at seat")
	await shot("desk")
	var feet := c.room_pos
	var left: float = c.timer
	hold(KEY_A, 0.35)
	check(c.animation == "work" and c.timer < left and c.room_pos == feet, "input during work")
	settle()
	check(c.life.work == 1 and s.life.bubu.income == 18, "first assignment")
	go("rest")
	check(c.life.flags.has("office_coffee"), "coffee")
	await shot("break")
	var remote_feet := c.room_pos
	key(KEY_TAB)
	check(c.outdoors and not r.visible and s.life.lead_id == "bubu", "remote")
	await shot("remote")
	key(KEY_TAB)
	check(r.cam.current and c.room_pos == remote_feet, "return to office")
	key(KEY_C)
	check(c.life.panel == "roster", "original roster")
	await shot("roster")
	key(KEY_1)
	check(c.life.panel == "pal" and Social.who(c.life) == 0, "pick 小满")
	key(KEY_3)
	settle()
	check(c.life.flags.has("lunch") and int(c.life.flags.get("lunch_pal", -1)) == 0, "lunch invite")
	go("assist")
	check(c.life.flags.has("assist") and c.life.coins == 58, "assist once")
	go("assist")
	check(c.life.coins == 58, "no second help payment")
	office_step("meeting")
	check(c.life.flags.has("meeting"), "briefing")
	await shot("meeting")
	office_step("work")
	check(c.life.panel == "" and c.life.office_task() == "director", "manager calls")
	office_step("director")
	check(c.life.panel == "boss", "assignment")
	await shot("boss")
	key(KEY_1)
	settle()
	check(c.life.flags.has("bonus") and not c.life.flags.has("team"), "bonus via boss")
	office_step("work")
	check(c.life.work == 3 and int(c.life.flags.get("paid", 0)) == 120 and c.life.coins == 178, "bonus salary once")
	act("work")
	check(c.life.coins == 178 and s.life.bubu.income == 18, "no duplicate salary")
	print("FIXTURE rank=1 for raise")
	c.life.rank = 1
	go("raise")
	check(c.life.raised == 1 and c.life.coins == 178, "raise does not change today")
	go("raise")
	check(c.life.raised == 1, "raise stays once")
	key(KEY_E)
	settle()
	check(c.outdoors and not r.visible and s.life.together, "reunion after shift")
	key(KEY_1)
	step(15)
	key(KEY_E)
	step(0.4)
	k = g.kitchen
	check(g.in_kitchen and g.kitchen.cam.current and c.life.place == "night", "back in 3D apartment")
	await shot("reunion")
	x(7.75)
	z(1.04)
	x(17.66)
	z(3.4)
	x(21.82)
	at("sleep")
	use()
	settle()
	check(c.life.place == "report", "sleep to report")
	act("next")
	check(c.life.day == 2 and c.life.work == 0 and c.life.place == "bed", "new day")
	DirAccess.remove_absolute(c.save_path)
	await close_game()

func late_design() -> void:
	launch()
	await process_frame
	fixture_job(1)
	commute_to_lobby()
	fixture_minutes(541)
	lift_in()
	var r = game.office
	if not r:
		return
	check(c.life.flags.has("late") and int(c.life.flags.get("lift_wait", 0)) == 12, "late queue")
	check(c.life.job_index() == 1 and c.life.work_name() == "挑选配色", "design first task")
	key(KEY_TAB)
	check(c.outdoors and not r.visible and s.life.lead_id == "bubu", "remote from design")
	key(KEY_TAB)
	check(r.cam.current, "return to design floor")
	office_step("work")
	check(c.life.work == 1, "design assignment")
	DirAccess.remove_absolute(c.save_path)
	await close_game()

func editor_shift() -> void:
	launch()
	await process_frame
	fixture_job(2)
	commute_to_lobby()
	lift_in()
	var r = game.office
	if not r:
		return
	check(c.life.job_index() == 2 and c.life.work_name() == "初审来稿", "editor first task")
	check(c.hq.can_stand(Vector2(c.HQ.DESKS[2], 6.375)), "editor desk edge")
	office_step("work")
	check(c.life.work == 1, "editor assignment")
	key(KEY_F2)
	var saved := c.room_pos
	await close_game()
	launch()
	await process_frame
	key(KEY_F3)
	r = game.office
	check(r != null and r.visible and c.room_pos == saved and c.life.work == 1 and c.life.job == 2, "cold editor restore")
	DirAccess.remove_absolute(c.save_path)
	await close_game()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name() != "headless":
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	scratch = OS.get_temp_dir().path_join("bear10w-" + str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	await admin_day()
	await late_design()
	await editor_shift()
	DirAccess.remove_absolute(scratch)
	print("BEAR_PHASE10_WRAP ", "PASS" if failures == 0 else "FAIL", " / ", checks)
	print("OFFICE_VIEW_CUT_MS ", snapped(open_ms, 0.1))
	quit(0 if failures == 0 else 1)
