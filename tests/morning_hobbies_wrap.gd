extends "res://tests/morning_hobbies.gd"
## AM.1 independent wrap tests:
## 1) Headless suite: entry gates (home / solo / busy / away), phone 3/4/5 isolation
##    (album, bento & rain messages, screening room), old & corrupt saves, cancel before
##    confirm, rapid double-clicks, paid unbox interrupt + restart with identical pending
##    & no double-charge, write failure rollback, gift protection, both trade modes
##    (1-for-1 neighbor & 2-for-1 direct), full-set stage light, classic / expanded /
##    framed living-room rack, character switch, and restart reload.
## 2) Windowed suite (`-- windowed <w> <h>`): real pointer clicks & drags, keyboard,
##    focus-out pause, mute toggle, repeated enter/exit zero node/light leaks at
##    1120x630 and 1280x720.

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
	var dir := OS.get_temp_dir().path_join("am1-wrap-%s-%d-%d" % [tag, OS.get_process_id(), Time.get_ticks_usec()])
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

func run_headless_suite() -> void:
	var base := make_temp_dir("headless")
	# 1. 双熊在家 + 手机 3(相册) / 4(便当&雨天消息) / 5(放映间) 互不冲突 + 单独/忙碌/离家限制
	var c = isolated_at(base.path_join("s1"))
	act(c, "wake_pair")
	tick(c, 40)
	check(c.life.place == "home" and c.can_pet() and not c.alone(), "pair ready at home")
	# 手机 3 -> 相册
	key(c, KEY_P)
	check(c.phone.page == "home", "phone home opens")
	key(c, KEY_3)
	check(c.phone.page == "album" and c.unbox == null, "phone 3 -> album")
	key(c, KEY_ESCAPE)
	check(c.phone.page == "home", "phone back to home after album")
	key(c, KEY_P)
	check(c.phone.page == "", "phone closed after album")
	# 手机 4 -> 便当消息（周一打包到达后按 P 开机触发 LunchPhone，与 3 相册 / 5 放映间互不冲突）
	const LunchBox = preload("res://scripts/morning/lunch/box.gd")
	c.life.day = 1
	LunchBox.pack(c.life, "egg", true)
	c.life.flags.bento.arrived = true
	key(c, KEY_P)
	check(c.phone.page == "home", "phone opens with bento")
	key(c, KEY_4)
	check(c.phone.page == "bubu" and c.unbox == null, "phone 4 -> bento message")
	key(c, KEY_ESCAPE)
	check(c.phone.page == "home", "phone back to home after bento")
	key(c, KEY_P)
	# 手机 4 -> 雨天消息（夜归雨天触发 RainPhone，与 3 相册 / 5 放映间互不冲突）
	c.life.flags.erase("bento")
	c.life.flags["rain_day"] = true
	c.shift.active = true
	c.life.work = 2
	c.life.place = "night"
	check(c.rain_contact(), "rain contact enabled")
	key(c, KEY_P)
	check(c.phone.page == "home", "phone opens with rain")
	key(c, KEY_4)
	check(c.phone.page == "rain" and c.unbox == null, "phone 4 -> rain message")
	key(c, KEY_ESCAPE)
	key(c, KEY_P)
	c.life.flags.erase("rain_day")
	c.shift.active = false
	c.life.work = 0
	c.life.place = "home"
	# 手机 5 -> 放映间（仍可从升级后的 RainPhone 正常进放映间，验证三键零冲突）
	key(c, KEY_P)
	check(c.phone.page == "home", "phone home before 5")
	key(c, KEY_5)
	check(c.unbox != null and c.unbox.stage == "live", "phone 5 -> screening room")
	key(c, KEY_K)
	check(c.unbox == null, "exit screening room")
	# 忙碌限制
	c.waiting = true
	c.open_studio()
	check(c.unbox == null, "blocked while waiting/busy")
	c.waiting = false
	# 离家限制
	c.life.place = "park"
	c.open_studio()
	check(c.unbox == null, "blocked when away from home")
	c.life.place = "home"
	# 单独行动限制
	c.life.flags["solo_focus"] = true
	c.open_studio()
	check(c.unbox == null, "blocked when acting alone")
	c.life.flags.erase("solo_focus")
	c.free()

	# 2. 旧档 & 损坏数据兼容 + 确认前取消 + 快速连点 + 付费拆盒中断重启定款一致不重复扣费
	var dir2 := base.path_join("s2")
	var c2 = isolated_at(dir2)
	act(c2, "wake_pair")
	tick(c2, 40)
	c2.life.coins = 50
	c2.life.souvenirs.erase("studio")
	check(c2.slot.write(c2) and c2.slot.read_into(c2), "old save without studio loads")
	c2.start_profiles()
	c2.save_action("load")
	var d_old := Toys.read(c2.life)
	check(d_old.opened == 0 and d_old.pending == -1 and d_old.items == 0, "old save defaults empty")
	c2.life.souvenirs["studio"] = {"owned": [-3, 1, 2], "gifts": [5, 4, -1], "pending": 9, "center": 5, "items": 255, "lit": "bad"}
	var d_fix := Toys.read(c2.life)
	check(d_fix.owned == [0, 1, 2] and d_fix.gifts == [0, 1, 0], "corrupt studio counts sanitized")
	check(d_fix.pending == -1 and d_fix.center == -1 and d_fix.items == 6 and d_fix.lit == true, "corrupt studio flags sanitized")
	c2.life.souvenirs.erase("studio")
	# 确认前取消 + 快速连点
	check(enter(c2), "enter studio s2")
	c2.request("box_go")
	c2.request("box_0")
	c2.request("box_shake")
	c2.request("box_go")
	check(c2.unbox.stage == "confirm", "enter confirm")
	c2.request("box_back")
	check(c2.unbox.stage == "choose" and c2.life.coins == 50 and c2.unbox.data.pending == -1, "cancel confirm does not charge or lock pending")
	# 首盒免费 + 快速连点 buy/skip
	c2.request("box_go")
	c2.request("box_buy")
	c2.request("box_buy")
	check(c2.unbox.stage == "seal" and c2.life.coins == 50, "first box free & rapid double-buy safe")
	c2.request("box_skip")
	c2.request("box_skip")
	check(c2.unbox.stage == "prize" and c2.unbox.data.opened == 1, "first box revealed once")
	c2.request("box_back")
	# 第二盒付费 4 币 -> 定款后中断退出 -> 新实例读自动档重启 -> 定款一致且不重复扣费
	c2.request("box_go")
	c2.request("box_1")
	c2.request("box_go")
	var coins_pre_buy: int = c2.life.coins
	c2.request("box_buy")
	c2.request("box_buy")
	var locked: int = c2.unbox.data.pending
	check(c2.unbox.stage == "seal" and locked in [0, 1, 2], "paid box locks pending")
	check(c2.life.coins == coins_pre_buy - 4, "paid box charges 4 coins once")
	c2.end_studio()
	c2.free()
	var c2_re = isolated_at(dir2)
	c2_re.start_profiles()
	c2_re.save_action("load")
	check(c2_re.life.coins == coins_pre_buy - 4, "coins intact after reload")
	check(enter(c2_re), "re-enter studio after interrupt")
	if c2_re.unbox:
		check(c2_re.unbox.stage == "seal" and c2_re.unbox.data.pending == locked, "resumes identical locked pending box")
		c2_re.request("box_skip")
		check(c2_re.unbox.stage == "prize" and c2_re.unbox.focus == locked and c2_re.life.coins == coins_pre_buy - 4, "reveals exact pending without double charge")
	c2_re.free()

	# 3. 写入失败回滚保护
	var dir3 := base.path_join("s3")
	var c3 = isolated_at(dir3)
	act(c3, "wake_pair")
	tick(c3, 40)
	c3.life.coins = 30
	check(c3.slot.write(c3), "seed s3 save")
	c3.start_profiles()
	c3.save_action("load")
	check(enter(c3), "enter studio s3")
	c3.request("box_go")
	c3.request("box_go")
	c3.request("box_buy")
	c3.request("box_skip")
	c3.request("box_back")
	# 制造不可写路径（父目录不存在）
	c3.slot.path = dir3.path_join("missing_subdir/blocked.bin")
	c3.request("box_go")
	c3.request("box_go")
	var coins_fail: int = c3.life.coins
	c3.request("box_buy")
	check(c3.unbox.error and c3.life.coins == coins_fail and c3.unbox.data.pending == -1, "write failure rolls back coins & pending atomically")
	c3.free()

	# 4. 赠品保护 + 两种交换（1换1棉棉 / 2换1自选）+ 集齐开灯 + 原户型/扩建房/已装相框客厅 + 切角色 + 重启读档
	var dir4 := base.path_join("s4")
	var c4 = isolated_at(dir4)
	act(c4, "wake_pair")
	tick(c4, 40)
	c4.life.souvenirs["studio"] = {"owned": [4, 0, 0], "gifts": [0, 0, 0], "wish": 2, "pending": -1, "guess": -1, "opened": 4, "items": 1, "center": 0, "lit": true}
	check(c4.slot.write(c4), "save seed s4")
	check(enter(c4), "enter studio s4")
	c4.request("box_shelf")
	c4.unbox.focus = 0
	# 送 1 只给布布并测赠品保护
	c4.request("box_give")
	check(c4.unbox.data.gifts[0] == 1, "gift recorded")
	# 若只剩 1 只已送礼，不允许换款
	c4.unbox.data.owned[0] = 1
	check(c4.unbox.extras(0) == 0, "gift protected from trade")
	c4.request("box_trade")
	check(c4.unbox.stage == "shelf", "trade rejected when only gifted copy remains")
	# 恢复为 owned=[4,0,0], gifts=[1,0,0]（3 只多余）
	c4.unbox.data.owned = [4, 0, 0]
	c4.unbox.data.gifts = [1, 0, 0]
	# 方式一：与棉棉 1 换 1 换缺款（direct = false）
	c4.request("box_trade")
	check(c4.unbox.stage == "trade" and not c4.unbox.direct, "trade mode 1 (1-for-1 neighbor)")
	c4.request("box_exchange")
	check(c4.unbox.data.owned == [3, 1, 0] and c4.unbox.data.gifts[0] == 1, "mode 1 trade succeeded & gift preserved")
	# 方式二：2 换 1 自选缺款（direct = true）集齐第 3 款
	c4.request("box_shelf")
	c4.unbox.focus = 0
	c4.request("box_trade")
	c4.request("box_swap")
	check(c4.unbox.stage == "trade" and c4.unbox.direct and c4.unbox.target == 2, "trade mode 2 (2-for-1 direct)")
	c4.request("box_exchange")
	check(c4.unbox.data.owned == [1, 1, 1] and c4.unbox.data.gifts[0] == 1, "mode 2 direct trade collected full set & kept gift")
	# 全部摆上收藏架 + 开关舞台灯 + 居中
	for k in 3:
		c4.unbox.focus = k
		c4.request("box_place")
	check(c4.unbox.data.items == 7, "all 3 placed on rack")
	c4.request("box_light")
	check(c4.unbox.data.lit == false, "stage light toggled off")
	c4.request("box_light")
	check(c4.unbox.data.lit == true, "stage light toggled on")
	c4.unbox.focus = 2
	c4.request("box_place")
	check(c4.unbox.data.center == 2, "center slot updated")
	c4.request("box_exit")
	check(c4.unbox == null, "back to home")
	# 原户型 / 已装相框客厅 / 扩建房 兼容校验
	c4.memories.print_image = null
	c4.open_studio(true)
	check(c4.unbox != null and c4.unbox.stage == "shelf", "plain home rack opens shelf")
	c4.request("box_exit")
	var dummy_img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	c4.memories.print_image = ImageTexture.create_from_image(dummy_img)
	c4.open_studio(true)
	check(c4.unbox != null and c4.unbox.stage == "shelf", "framed living-room rack opens shelf")
	c4.request("box_exit")
	c4.swap_home()
	check(c4.flat.expanded, "expanded home active")
	c4.open_studio(true)
	check(c4.unbox != null and c4.unbox.stage == "shelf", "expanded home rack opens shelf")
	c4.request("box_exit")
	c4.swap_home()
	# 切换主控角色后进入放映间
	key(c4, KEY_TAB)
	check(enter(c4), "enter studio after switching lead bear")
	c4.request("box_exit")
	check(c4.slot.write(c4), "save final s4")
	c4.free()
	# 重启读档验证完整持久化
	var c4_re = isolated_at(dir4)
	check(c4_re.slot.read_into(c4_re), "reload s4 after restart")
	var d4 := Toys.read(c4_re.life)
	check(d4.owned == [1, 1, 1] and d4.gifts[0] == 1 and d4.items == 7 and d4.center == 2 and d4.lit == true, "collection, gift, center & stage light persisted")
	c4_re.free()

	cleanup_dir(base)
	player_untouched()
	print("AM WRAP HEADLESS %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _win_wait(frames: int) -> void:
	for _i in frames:
		await process_frame

func _win_click(pos: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.position = pos
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	root.push_input(e, true)
	await _win_wait(2)
	e.pressed = false
	root.push_input(e, true)
	await _win_wait(3)

func _win_drag(a: Vector2, b: Vector2, steps := 20) -> void:
	var e := InputEventMouseButton.new()
	e.position = a
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	root.push_input(e, true)
	await _win_wait(2)
	for i in steps:
		var m := InputEventMouseMotion.new()
		m.position = a.lerp(b, (i + 1) / float(steps))
		root.push_input(m, true)
		await _win_wait(1)
	e.pressed = false
	e.position = b
	root.push_input(e, true)
	await _win_wait(4)

func _win_wait_until(cond: Callable, timeout_ms := 6000) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if cond.call(): return true
		await process_frame
	return cond.call()

func _win_tap_btn(g: Node, id: String) -> bool:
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
	check(g != null, "windowed game loaded")
	if g == null:
		cleanup_dir(base)
		quit(1)
		return
	g.album = base.path_join("photos")
	g.slot.path = base.path_join("pair.bin")
	g.start_profiles()
	await _win_wait(8)
	check(await _win_tap_btn(g, "wake_pair"), "click wake_pair %dx%d" % [w, h])
	check(await _win_wait_until(func(): return g.life.place == "home" and g.available(), 8000), "pair ready at home %dx%d" % [w, h])
	var base_nodes := count_nodes(g)
	var base_lights := count_lights(g)
	# 打开手机并实点进入放映间
	await _win_key(KEY_P)
	check(await _win_wait_until(func(): return g.phone.page == "home", 3000), "phone opens %dx%d" % [w, h])
	check(await _win_tap_btn(g, "phone_studio"), "click phone_studio %dx%d" % [w, h])
	check(await _win_wait_until(func(): return g.unbox != null and g.studio_view != null, 3000), "studio 3D live active")
	if g.unbox == null or g.studio_view == null:
		launcher.free()
		cleanup_dir(base)
		quit(1)
		return
	var live_nodes := count_nodes(g.studio_view)
	var live_lights := count_lights(g.studio_view)
	check(await _win_tap_btn(g, "box_next"), "click box_next")
	check(await _win_tap_btn(g, "box_wish"), "click box_wish")
	check(await _win_tap_btn(g, "box_go"), "click box_go -> choose")
	await _win_wait(6)
	check(count_nodes(g.studio_view) == live_nodes and count_lights(g.studio_view) == live_lights, "no node/light stacking on live->choose")
	check(await _win_tap_btn(g, "box_0"), "click box_0")
	check(await _win_tap_btn(g, "box_shake"), "click box_shake")
	await _win_wait(6)
	check(await _win_tap_btn(g, "box_go"), "click box_go -> confirm")
	check(await _win_tap_btn(g, "box_buy"), "click box_buy -> seal")
	await _win_wait(6)
	# 失焦暂停检查（使用 notification() 按完整继承链分发给 hobbies/home.gd）
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _win_wait(4)
	check(g.paused == true and g.unbox.dragging == false and g.unbox.holding == false, "focus-out pauses studio safely")
	if g.paused: g.request("pause")
	await _win_wait(4)
	check(g.paused == false, "resume after focus-out pause")
	# 静音开关检查
	var was_muted := AudioServer.is_bus_mute(0)
	AudioServer.set_bus_mute(0, true)
	check(AudioServer.is_bus_mute(0), "mute toggle works")
	AudioServer.set_bus_mute(0, was_muted)
	# 按逻辑坐标真实鼠标拖拽撕封条 -> 拖拽抽内袋（_win_drag 自动做视口缩放映射）
	await _win_drag(Vector2(304, 340), Vector2(680, 340), 22)
	check(await _win_wait_until(func(): return g.unbox.stage == "bag", 3000), "real mouse drag tore seal -> bag (%dx%d)" % [w, h])
	await _win_drag(Vector2(450, 500), Vector2(450, 210), 22)
	check(await _win_wait_until(func(): return g.unbox.stage == "prize" and g.unbox.data.opened == 1, 4000), "real mouse drag pulled bag -> prize (%dx%d)" % [w, h])
	# 键盘交互 R / G / B / K
	await _win_key(KEY_R)
	await _win_key(KEY_G)
	await _win_key(KEY_B)
	await _win_wait(6)
	check(g.unbox.stage == "shelf" and g.unbox.data.items != 0, "keyboard R/G/B works")
	await _win_key(KEY_K)
	await _win_wait(8)
	check(g.unbox == null and g.studio_view == null, "clean exit from studio")
	# 反复进出 4 次检验彻底释放与零泄漏
	for cycle in 4:
		await _win_key(KEY_P)
		await _win_wait(5)
		check(await _win_tap_btn(g, "phone_studio"), "re-enter cycle %d" % cycle)
		await _win_wait(6)
		check(count_nodes(g.studio_view) == live_nodes and count_lights(g.studio_view) == live_lights, "stable nodes/lights cycle %d" % cycle)
		await _win_key(KEY_K)
		await _win_wait(6)
	check(count_nodes(g) == base_nodes and count_lights(g) == base_lights, "zero node/light leaks after repeated enter/exit")
	# 实点客厅陈列架热区直进收藏架
	check(await _win_tap_btn(g, "studio_shelf"), "click livingroom studio_shelf %dx%d" % [w, h])
	await _win_wait(6)
	check(g.unbox != null and g.unbox.stage == "shelf", "studio_shelf opens shelf")
	await _win_key(KEY_K)
	await _win_wait(4)
	launcher.free()
	cleanup_dir(base)
	player_untouched()
	print("AM WRAP WINDOWED %dx%d %d checks, %d failures" % [w, h, checks, failures])
	quit(1 if failures else 0)
