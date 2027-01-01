extends "res://tests/morning_clawmachine.gd"
## AM.2 independent wrap tests:
## 1) Headless suite:
##    - Sunday pair outing entry (`sun_start` -> mall L2)
##    - Solo (`alone()`) and busy / walking / wrong-floor / phone-open entry gates
##    - Mouse press-hold-release on directional buttons (`plush_left/right/up/down`)
##    - Pause (`KEY_PAUSE`) and focus-out pause (`NOTIFICATION_APPLICATION_FOCUS_OUT`)
##    - View toggle (`V`) and bear swap (`Tab`)
##    - Multi-direction (left / right / up / down) offset push & slip + extreme-corner no-clip bounds
##    - Same-day practice limit & next-day unlock
##    - Gift + photo album save + living-room twin photo frame + matched studio/pendant pair
##    - Old pre-AM.2 save compatibility & classic legacy isolation
## 2) Windowed suite (`-- windowed <w> <h>`):
##    - Real pointer clicks & holds, keyboard, focus-out pause, side-view occluder hide,
##      photo capture & shelf inspection, repeated enter/exit zero node/light leaks,
##      and live steady-speed FPS measurement at 1120x630 and 1280x720.

var player_marks := {}

func player_files() -> Array:
	var root_dir := OS.get_user_data_dir()
	return [
		root_dir.path_join("bear_pair_day_v1.bin"),
		root_dir.path_join("bear_day_v1.cfg"),
		root_dir.path_join("morning/river")
	]

func mark_player() -> void:
	player_marks.clear()
	for p in player_files():
		if FileAccess.file_exists(p):
			player_marks[p] = [FileAccess.get_modified_time(p), FileAccess.open(p, FileAccess.READ).get_length()]
		elif DirAccess.dir_exists_absolute(p):
			player_marks[p] = ["dir", DirAccess.get_files_at(p).size()]
		else:
			player_marks[p] = ["missing"]

func player_untouched() -> void:
	for p in player_files():
		var now
		if FileAccess.file_exists(p):
			now = [FileAccess.get_modified_time(p), FileAccess.open(p, FileAccess.READ).get_length()]
		elif DirAccess.dir_exists_absolute(p):
			now = ["dir", DirAccess.get_files_at(p).size()]
		else:
			now = ["missing"]
		check(now == player_marks.get(p), "player untouched " + p.get_file())

func cleanup_dir(dir_path: String) -> void:
	if dir_path == "" or not DirAccess.dir_exists_absolute(dir_path): return
	for sub in DirAccess.get_directories_at(dir_path):
		cleanup_dir(dir_path.path_join(sub))
	for f in DirAccess.get_files_at(dir_path):
		DirAccess.remove_absolute(dir_path.path_join(f))
	DirAccess.remove_absolute(dir_path)

func count_nodes(node: Node) -> int:
	if node == null: return 0
	var total := 1
	for child in node.get_children():
		total += count_nodes(child)
	return total

func count_lights(node: Node) -> int:
	if node == null: return 0
	var total := 1 if node is Light3D else 0
	for child in node.get_children():
		total += count_lights(child)
	return total

func make_temp_dir(tag: String) -> String:
	var dir := OS.get_temp_dir().path_join("am2-wrap-%s-%d-%d" % [tag, OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(dir)
	return dir

func isolated_at(dir: String):
	DirAccess.make_dir_recursive_absolute(dir)
	folder = dir
	path = dir.path_join("pair.bin")
	var c = isolated()
	c.album = dir.path_join("photos")
	return c

func run() -> void:
	mark_player()
	var args := OS.get_cmdline_user_args()
	if args.size() >= 3 and args[0] == "windowed":
		await run_windowed(int(args[1]), int(args[2]))
		return
	run_headless_suite()

func _go_mall_l2(c, start_btn: String, extra_after_start := []) -> void:
	c.start_profiles()
	c.save_action("load")
	var seq := [start_btn]
	seq.append_array(extra_after_start)
	seq.append_array(["wash", "out", "leave_pair", "sat_go", "service", "es_up"])
	for id in seq:
		act(c, id)
		if id == "sat_go": tick(c, 1000)
	tick(c, 60)

func run_headless_suite() -> void:
	var base := make_temp_dir("headless")

	# 1. 周日同行进入 + 独行 / 忙碌 / 楼层 / 手机拦截校验
	var c = isolated_at(base.path_join("sunday"))
	_go_mall_l2(c, "sun_start", ["sun_yes"])
	check(c.life.day == 7 and c.life.place == "mall" and c.mall.level == 2, "sunday reached mall L2")
	check(c.can_grab(), "sunday pair can_grab on L2")

	# 忙碌与状态拦截：timer>0、walking、in_lift、phone open、paused、wrong floor
	c.timer = 1.0
	check(not c.can_grab(), "busy timer blocks can_grab")
	c.timer = 0.0
	c.walking = true
	check(not c.can_grab(), "walking blocks can_grab")
	c.walking = false
	c.in_lift = true
	check(not c.can_grab(), "in_lift blocks can_grab")
	c.in_lift = false
	c.phone.page = "home"
	check(not c.can_grab(), "phone open blocks can_grab")
	c.phone.page = ""
	c.mall.level = 1
	check(not c.can_grab(), "mall L1 blocks can_grab")
	c.mall.level = 2

	# 正常周日进入娃娃机
	c.life.souvenirs.studio = {"wish": 1, "owned": [0, 1, 0]}
	key(c, KEY_F)
	check(c.pendant != null and c.life.panel == "pendant", "sunday F enters claw machine")
	var s = c.pendant

	# 2. 模拟鼠标长按方向键与松开（plush_left/right/up/down）
	var dir_cases := [
		["plush_right", "right", Vector2.RIGHT],
		["plush_left", "left", Vector2.LEFT],
		["plush_down", "down", Vector2.DOWN],
		["plush_up", "up", Vector2.UP],
	]
	for item in dir_cases:
		var btn_id: String = item[0]
		var dir_key: String = item[1]
		var expected: Vector2 = item[2]
		s.rig.rail = Vector2.ZERO
		s.rig.speed = Vector2.ZERO
		s.rig.swing = Vector2.ZERO
		var before_rail: Vector2 = s.rig.rail
		c.buttons.clear()
		c.buttons.append({"id": btn_id, "rect": Rect2(100, 100, 80, 40)})
		var down := InputEventMouseButton.new()
		down.button_index = MOUSE_BUTTON_LEFT
		down.pressed = true
		down.position = Vector2(140, 120)
		c._input(down)
		check(s.pointer == dir_key and s.direction().dot(expected) > .9, "mouse hold " + btn_id)
		tick(c, 18)
		var moved: Vector2 = s.rig.rail - before_rail
		check(moved.dot(expected) > .1, "mouse hold moves claw " + btn_id)
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		up.position = Vector2(140, 120)
		c._input(up)
		check(s.pointer == "" and s.direction() == Vector2.ZERO, "mouse release stops " + btn_id)

	# 3. 暂停与失焦暂停（NOTIFICATION_APPLICATION_FOCUS_OUT）
	key(c, KEY_D)
	check("right" in s.keys, "key D held before focus-out")
	var frozen_rail: Vector2 = s.rig.rail
	c.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(c.paused and s.keys.is_empty() and s.pointer == "", "focus-out pauses and clears input")
	tick(c, 30)
	check(s.rig.rail == frozen_rail, "claw stays frozen while focus-out paused")
	c.request("pause")
	check(not c.paused, "resume from focus-out pause")

	# 4. 切换视角（V）和换手（Tab）
	var p0: int = s.player
	var side0: bool = s.side
	key(c, KEY_V)
	check(s.side != side0, "V toggles view")
	key(c, KEY_TAB)
	check(s.player != p0, "Tab swaps player bear")
	key(c, KEY_V)
	check(s.side == side0, "V toggles back")

	# 5. 多方向（左/右/里/外）抓偏、推移与滑脱 + 极限角落防穿框几何约束
	# 5a. 左/右/外抓偏提起滑脱（不干净捕获） + 里向滑脱惯性效应验证
	for slip_case in [
		["left_slip", Vector2(-.28, 0.), -1],
		["right_slip", Vector2(.28, 0.), -1],
		["out_slip", Vector2(0., .24), -1],
		["in_slip_momentum", Vector2(0., -.28), 1],
	]:
		var r = Session.Rig.new()
		r.rail = r.START[1] + slip_case[1]
		r.drop()
		for _step in 420: r.advance(1. / 60., Vector2.ZERO)
		check(r.lifted and r.slip >= 1., "offset lifts then slips: " + slip_case[0])
		if slip_case[2] < 0:
			check(r.received < 0 and r.phase == "aim", "slipped toy missed exit: " + slip_case[0])
		else:
			check(r.received == 1, "in-offset slipped toy carries into exit: " + slip_case[0])
	# 5b. 四向（左/右/里/外）外爪尖接触推移测试（未抓起但将玩偶推离原位）
	for push_case in [
		["left_push", Vector2(-.52, 0.)],
		["right_push", Vector2(.52, 0.)],
		["in_push", Vector2(0., -.85)],
		["out_push", Vector2(0., .36)],
	]:
		var rp = Session.Rig.new()
		var start_p: Vector3 = rp.pos[1]
		rp.rail = rp.START[1] + push_case[1]
		rp.drop()
		for _step in 320: rp.advance(1. / 60., Vector2.ZERO)
		check(rp.received < 0 and rp.phase == "aim" and rp.pos[1].distance_to(start_p) > .01, "prong pushes missed toy: " + push_case[0])

	# 爪头几何防穿框（最外侧 rail + max swing + max OPEN 半径仍严控在机台内净宽 cx=3.50, cz=2.30 内）
	var max_rail := Session.Rig.LIMIT
	var max_swing := Vector2(.23, .23)
	var max_elbow_r := minf(Session.Rig.OPEN * .9 + .1, .72)
	var max_tip_r := Session.Rig.OPEN * .9
	check(max_rail.x + max_swing.x + maxf(max_elbow_r, max_tip_r) < 3.50, "X outer claw stays inside cabinet frame")
	check(max_rail.y + max_swing.y + maxf(max_elbow_r, max_tip_r) < 2.30, "Z outer claw stays inside cabinet frame")

	# 6. 同日获奖 -> 赠送 -> 同日练习不叠加 -> 跨日解锁 -> 同款手办配对 & 双联框相册兼容
	s.rig.rail = s.rig.START[1]
	s.rig.swing = Vector2.ZERO
	s.rig.speed = Vector2.ZERO
	key(c, KEY_E)
	tick(c, 420)
	check(s.mode == "prize" and s.show == 1 and s.data.count == [0, 1, 0], "sunday win captured strawberry chick")
	key(c, KEY_G)
	check(s.data.gift and s.data.given == [0, 1, 0], "sunday gift recorded")
	# 同日练习不增加 count
	key(c, KEY_R)
	check(s.mode == "play" and s.practice, "same day enters practice mode")
	s.rig.rail = s.rig.START[0]
	key(c, KEY_E)
	tick(c, 420)
	check(Session.read(c.life).count == [0, 1, 0], "same day practice does not grant extra toy")
	key(c, KEY_K)
	check(c.pendant == null and c.life.panel == "", "clean exit from claw machine")

	# 模拟合影入相册并收藏+上架客厅双联相框（album_star / album_frame）
	DirAccess.make_dir_recursive_absolute(c.album)
	var claw_photo := "claw-d%d-m%d.png" % [c.life.day, c.life.minutes]
	var img := Image.create(1280, 720, false, Image.FORMAT_RGBA8)
	img.fill(Color("ffeedd"))
	check(img.save_png(c.album.path_join(claw_photo)) == OK, "saved test claw photo")
	c.memories.browse(c.album)
	check(c.memories.current() == claw_photo and c.memories.location(claw_photo) == "松果精品娃娃机", "album recognizes claw photo")
	c.memories.apply("album_star")
	check(c.memories.stars.has(claw_photo), "claw photo starred in album")
	c.memories.apply("album_frame")
	check(c.memories.framed == claw_photo and c.memories.print_image != null, "claw photo placed in living-room twin frame")

	# 同款手办配对（studio.owned[1] == 1 且 pendants.count[1] == 1）
	var shelf := Session.new(c, true)
	check(shelf.paired == [false, true, false] and shelf.advice().contains("配成一对"), "matched studio+pendant pair detected")
	shelf.cmd(c, "pin")
	check(Session.read(c.life).hang == -1, "unpin from living-room rack")
	shelf.cmd(c, "pin")
	check(Session.read(c.life).hang == 1, "re-pin onto living-room rack")

	# 跨日解锁
	c.life.day += 1
	var next_day := Session.new(c)
	check(next_day.mode == "play" and next_day.data.count == [0, 1, 0], "next day unlocks new prize grab")
	c.free()

	# 7. 独行拦截（alone() 与非约会独行）
	var solo = isolated_at(base.path_join("solo"))
	solo.start_profiles()
	solo.save_action("load")
	act(solo, "sat_start")
	act(solo, "wash")
	act(solo, "out")
	act(solo, "leave_alone")
	tick(solo, 30)
	solo.life.flags["solo_focus"] = true
	check(not solo.on_date(), "solo outing has on_date=false")
	solo.life.place = "mall"
	solo.mall.level = 2
	check(not solo.can_grab(), "solo mode blocked from claw machine")
	key(solo, KEY_F)
	check(solo.pendant == null, "solo F cannot enter claw machine")
	solo.free()

	# 8. 旧档兼容 & 经典档隔离
	var old_c = isolated_at(base.path_join("old_save"))
	old_c.start_profiles()
	old_c.save_action("load")
	act(old_c, "sat_start")
	tick(old_c, 30)
	old_c.life.souvenirs.erase("pendants")
	check(old_c.slot.write(old_c), "write pre-AM2 save")
	var reload = isolated_at(base.path_join("old_save"))
	reload.slot.source = old_c.slot.path
	check(reload.slot.read_into(reload), "reload pre-AM2 save")
	var parsed := Session.read(reload.life)
	check(parsed.count == [0, 0, 0] and parsed.hang == -1 and parsed.last == -1, "pre-AM2 save defaults cleanly")
	old_c.free()
	reload.free()

	# 经典档隔离（legacy mode 下原版 2D 脚本不被娃娃机侵入）
	# 正常进树后，_ready 会接管音效节点，随场景一起释放。
	var legacy = load("res://main.tscn").instantiate()
	legacy.testing = true
	legacy.save_path = base.path_join("classic.cfg")
	root.add_child(legacy)
	check(not legacy.has_method("enter_pendant"), "classic 2D game.gd strictly isolated from AM.2")
	legacy.free()

	cleanup_dir(base)
	player_untouched()
	print("AM2 WRAP HEADLESS ", checks, " checks, ", failures, " failures")
	quit(int(failures != 0))

# ==================== Windowed Real-Input & FPS Suite ====================

func _win_wait(frames: int) -> void:
	for _i in frames:
		await process_frame

func _win_wait_until(pred: Callable, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if pred.call(): return true
		await process_frame
	return pred.call()

func _win_to_viewport(pt: Vector2) -> Vector2:
	return pt

func _win_click(pt: Vector2) -> void:
	var vp := _win_to_viewport(pt)
	var mv := InputEventMouseMotion.new()
	mv.position = vp
	root.push_input(mv, true)
	await _win_wait(2)
	var dn := InputEventMouseButton.new()
	dn.button_index = MOUSE_BUTTON_LEFT
	dn.pressed = true
	dn.position = vp
	root.push_input(dn, true)
	await _win_wait(3)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = vp
	root.push_input(up, true)
	await _win_wait(4)

func _win_hold_btn(g, id: String, frames: int) -> bool:
	var rect := Rect2()
	var deadline := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < deadline:
		for b in g.buttons:
			if b.id == id:
				rect = b.rect
				break
		if rect.size.x > 0: break
		await _win_wait(2)
	if rect.size.x <= 0:
		check(false, "windowed hold btn missing: " + id)
		return false
	var vp := _win_to_viewport(rect.get_center())
	var dn := InputEventMouseButton.new()
	dn.button_index = MOUSE_BUTTON_LEFT
	dn.pressed = true
	dn.position = vp
	root.push_input(dn, true)
	await _win_wait(frames)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = vp
	root.push_input(up, true)
	await _win_wait(4)
	return true

func _win_tap_btn(g, id: String) -> bool:
	var deadline := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < deadline:
		for b in g.buttons:
			if b.id == id:
				await _win_click(b.rect.get_center())
				return true
		await _win_wait(2)
	check(false, "windowed button missing: " + id)
	return false

func _win_key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	root.push_input(e, true)
	await _win_wait(2)
	e.pressed = false
	root.push_input(e, true)
	await _win_wait(3)

func run_windowed(w: int, h: int) -> void:
	var base := make_temp_dir("win_%dx%d" % [w, h])
	DisplayServer.window_set_size(Vector2i(w, h))
	root.size = Vector2i(w, h)
	var launcher = load("res://launcher.tscn").instantiate()
	root.add_child(launcher)
	await _win_wait(10)
	await _win_click(Vector2(416, 527))
	var deadline := Time.get_ticks_msec() + 12000
	while launcher.morning == null and Time.get_ticks_msec() < deadline:
		await _win_wait(4)
	var g = launcher.morning
	check(g != null, "windowed game loaded %dx%d" % [w, h])
	if g == null:
		cleanup_dir(base)
		quit(1)
		return
	g.album = base.path_join("photos")
	g.slot.path = base.path_join("pair.bin")
	g.start_profiles()
	g.save_action("load")
	for id in ["sat_start", "wash", "out", "leave_pair", "sat_go", "service", "es_up"]:
		act(g, id)
		if id == "sat_go": tick(g, 1000)
	tick(g, 60)
	g.life.souvenirs.studio = {"wish": 1, "owned": [0, 1, 0]}
	await _win_wait(6)
	var base_nodes := count_nodes(g)
	var base_lights := count_lights(g)
	check(await _win_tap_btn(g, "plush_open"), "click plush_open %dx%d" % [w, h])
	check(await _win_wait_until(func(): return g.pendant != null and g.pendant_view != null, 3000), "claw 3D active %dx%d" % [w, h])
	if g.pendant == null or g.pendant_view == null:
		launcher.free()
		cleanup_dir(base)
		quit(1)
		return
	var view_nodes := count_nodes(g.pendant_view)
	var view_lights := count_lights(g.pendant_view)
	check(view_lights == 4, "no extra Light3D added beyond base visit.gd rig (lights=%d)" % view_lights)

	# 真实窗口常速 FPS 实测（60 帧连续渲染计时）
	var t0 := Time.get_ticks_usec()
	await _win_wait(60)
	var elapsed_s := maxf(.001, float(Time.get_ticks_usec() - t0) / 1000000.0)
	var measured_fps := 60.0 / elapsed_s
	print("AM2 WINDOW %dx%d FPS=%.1f nodes=%d lights=%d" % [w, h, measured_fps, view_nodes, view_lights])
	check(measured_fps > 12.0, "smooth steady FPS %dx%d (%.1f)" % [w, h, measured_fps])

	# 真实鼠标长按方向键（右、外）并松开
	var rx0: float = g.pendant.rig.rail.x
	check(await _win_hold_btn(g, "plush_right", 14), "real mouse hold plush_right %dx%d" % [w, h])
	check(g.pendant.rig.rail.x > rx0 + .08 and g.pendant.pointer == "", "real mouse move & stop right %dx%d" % [w, h])
	var rz0: float = g.pendant.rig.rail.y
	check(await _win_hold_btn(g, "plush_down", 12), "real mouse hold plush_down %dx%d" % [w, h])
	check(g.pendant.rig.rail.y > rz0 + .05 and g.pendant.pointer == "", "real mouse move & stop down %dx%d" % [w, h])

	# 切换视角 V 验证近侧遮挡隐藏
	await _win_key(KEY_V)
	check(await _win_wait_until(func(): return g.pendant_view.angle >= .5, 2500), "side view rotated %dx%d" % [w, h])
	await _win_wait(4)
	var any_right_visible := false
	for rn in g.pendant_view.refs.side_right:
		if rn.visible: any_right_visible = true
	check(not any_right_visible, "side view hides right-side occluders %dx%d" % [w, h])
	await _win_key(KEY_V)
	check(await _win_wait_until(func(): return g.pendant_view.angle < .1, 2500), "front view restored %dx%d" % [w, h])

	# 换手 Tab + 失焦暂停 + 恢复
	var p_before: int = g.pendant.player
	await _win_key(KEY_TAB)
	check(g.pendant.player != p_before, "Tab swapped bear %dx%d" % [w, h])
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _win_wait(4)
	check(g.paused, "focus-out paused claw machine %dx%d" % [w, h])
	g.request("pause")
	await _win_wait(4)
	check(not g.paused, "resumed after focus-out %dx%d" % [w, h])

	# 精准对准抓起 -> 获奖 -> 赠送 -> 真实截图合影 -> 返回商场
	g.pendant.rig.rail = g.pendant.rig.START[1]
	g.pendant.rig.swing = Vector2.ZERO
	g.pendant.rig.speed = Vector2.ZERO
	check(await _win_tap_btn(g, "plush_drop"), "click plush_drop %dx%d" % [w, h])
	check(await _win_wait_until(func(): return g.pendant.mode == "prize", 12000), "real grab won prize %dx%d" % [w, h])
	check(await _win_tap_btn(g, "plush_give"), "click plush_give %dx%d" % [w, h])
	await _win_wait(25)
	check(await _win_wait_until(func(): return g.pendant.photo_ready <= 0., 2500), "photo cooldown ready %dx%d" % [w, h])
	check(await _win_tap_btn(g, "plush_photo"), "click plush_photo %dx%d" % [w, h])
	await _win_wait(6)
	check(g.pendant.data.photo != "" and FileAccess.file_exists(g.album.path_join(g.pendant.data.photo)), "real photo saved %dx%d" % [w, h])
	check(await _win_tap_btn(g, "plush_back"), "click plush_back %dx%d" % [w, h])
	await _win_wait(6)
	check(g.pendant == null and g.pendant_view == null, "clean exit to mall %dx%d" % [w, h])

	# 反复进出 4 次检验彻底释放、节点和灯光零泄漏
	for cycle in 4:
		check(await _win_tap_btn(g, "plush_open"), "re-enter cycle %d (%dx%d)" % [cycle, w, h])
		await _win_wait(6)
		check(count_nodes(g.pendant_view) == view_nodes and count_lights(g.pendant_view) == view_lights, "stable nodes/lights cycle %d" % cycle)
		await _win_key(KEY_K)
		await _win_wait(6)
	check(count_nodes(g) == base_nodes and count_lights(g) == base_lights, "zero node/light leaks %dx%d" % [w, h])

	launcher.free()
	await _win_wait(4)
	cleanup_dir(base)
	player_untouched()
	print("AM2 WRAP WINDOWED %dx%d: %d checks, %d failures" % [w, h, checks, failures])
	quit(int(failures != 0))
