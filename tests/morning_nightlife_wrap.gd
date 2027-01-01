extends "res://tests/morning_nightlife.gd"
## AL wrap verification: entry gates, old/corrupt saves, cross-process reload,
## classic isolation, rhythm/audio/focus/mute/low-fps, BBQ/order/wine rules,
## repeated venue switching node stability, and 1120x630 & 1280x720 windowed runs.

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

func image_luma(img: Image) -> float:
	if img == null or img.get_width() == 0 or img.get_height() == 0: return 0.
	var total := 0.
	var samples := 0
	var step_x := maxi(1, img.get_width() / 24)
	var step_y := maxi(1, img.get_height() / 16)
	for y in range(0, img.get_height(), step_y):
		for x in range(0, img.get_width(), step_x):
			var col := img.get_pixel(x, y)
			total += col.r * .299 + col.g * .587 + col.b * .114
			samples += 1
	return total / maxf(1., float(samples))

func click_btn(c, id: String) -> bool:
	c.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	for b in c.buttons:
		if b.id == id:
			var p: Vector2 = c.get_viewport().get_final_transform() * b.rect.get_center()
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = true
			ev.position = p
			ev.global_position = p
			root.push_input(ev)
			var rel := InputEventMouseButton.new()
			rel.button_index = MOUSE_BUTTON_LEFT
			rel.pressed = false
			rel.position = p
			rel.global_position = p
			root.push_input(rel)
			await process_frame
			return true
	return false

func check_buttons_clean(c, why: String) -> void:
	c.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var rects: Array[Rect2] = []
	for b in c.buttons:
		var r: Rect2 = b.rect
		check(r.position.x >= 0 and r.end.x <= 1280 and r.position.y >= 0 and r.end.y <= 720, why + " " + b.id + " inside canvas")
		for other in rects:
			check(not r.intersects(other), why + " " + b.id + " no overlap")
		rects.append(r)

func wait_frames(n: int) -> void:
	for i in n: await process_frame

func make_workday_street(with_bubu := true):
	var c = isolated()
	if with_bubu:
		for id in ["wake_pair", "wash", "out", "leave_pair"]: act(c, id)
	else:
		for id in ["wake", "wash", "out"]: act(c, id)
	tick(c, 30)
	return c

func check_entries_and_saves() -> void:
	# 1. 周一上班前（拦截不可进）
	var c = make_workday_street(true)
	check(not c.can_club(), "weekday before work blocked")
	key(c, KEY_K)
	check(c.club == null, "weekday before work key ignored")
	# 2. 下班会合（可进）
	for id in ["guide", "lift", "work", "pair_switch", "pair_order", "pair_pick", "pair_drop", "pair_meet", "pair_switch", "meeting", "lunch", "work", "director", "team", "work", "leave"]:
		act(c, id)
	tick(c, 30)
	check(c.can_club() and c.shift.meet == "met", "weekday after work together allowed")
	# 3. 单独行动（下班但未会合，不可进）
	c.shift.meet = "solo"
	check(not c.can_club(), "solo action blocked")
	# 4. 请假 + 会合 + 一起吃早餐（无电影约会）可进；已有周五电影约会则拦截
	c.shift.meet = "met"
	c.breakfast.accompanied = true
	c.life.flags["off"] = true
	check(c.can_club(), "leave day with partner allowed")
	var saved_day: int = c.life.day
	c.life.day = 5
	c.shift.active = true
	c.life.flags["film_offer"] = "yes"
	check(c.cinema_date() and not c.can_club(), "existing cinema date blocks club")
	c.life.flags.erase("film_offer")
	c.life.day = saved_day
	check(c.can_club(), "club restored without cinema date")
	c.free()

	# 5. 周末 + 旧双熊档（无 souvenirs.nightlife 字段）+ 损坏可选字段
	c = saturday_pair()
	tick(c, 30)
	c.life.souvenirs.erase("nightlife")
	check(c.slot.write(c), "write old pair save without nightlife")
	check(c.slot.read_into(c), "read old pair save without nightlife")
	check(c.can_club(), "old pair save can open club")
	# 注入多种损坏可选字段
	c.life.souvenirs["nightlife"] = "corrupted_string"
	var clean_a := Club.new(c.life)
	check(clean_a.rec.songs == 0 and clean_a.rec.best == [0, 0] and clean_a.rec.wine == 0, "string corruption sanitized")
	c.life.souvenirs["nightlife"] = {"best": [999, -5, 1], "last": 99, "songs": -4, "duck": "bad", "wine": c.life.day + 50, "grills": 10000000, "friends": -2}
	var clean_b := Club.new(c.life)
	check(clean_b.rec.best == [0, 0] and clean_b.rec.last == 1 and clean_b.rec.songs == 0 and clean_b.rec.duck == 0 and clean_b.rec.wine == 0 and clean_b.rec.grills == 0 and clean_b.rec.friends == 0, "dirty optional fields sanitized")
	# 6. 经典档隔离（切 classic 存档槽不污染双熊档）
	var pair_coins: int = c.life.coins
	var classic_path := folder.path_join("classic_isolated.cfg")
	var f := ConfigFile.new()
	f.set_value("game", "day", 3)
	f.set_value("game", "coins", 77)
	check(f.save(classic_path) == OK, "write isolated classic cfg")
	check(c.slot.read_into(c) and c.life.coins == pair_coins, "pair slot isolated from classic cfg")
	c.free()

func check_rhythm_and_audio() -> void:
	var c = saturday_pair()
	tick(c, 30)
	c.life.coins = 120
	key(c, KEY_K)
	var s = c.club
	check(s != null and s.stage == "invite", "entered KTV invite")
	# 反复切场（invite <-> stall 多次，并验证状态干净）
	for _k in 6:
		key(c, KEY_B)
		check(s.scene == 1 and s.stage == "stall", "switched to river stall")
		key(c, KEY_R)
		check(s.scene == 0 and s.stage == "invite", "switched back to KTV invite")

	# 测试两首歌各换一次领唱（song 0 lead 1 -> song 1 lead 0），包含短按/长按提前松开/漏拍/连点/暂停失焦/静音/低帧率
	for round_i in 2:
		var expected_song := round_i
		var expected_lead := 1 - round_i
		if s.song != expected_song: key(c, KEY_M)
		if s.lead != expected_lead: key(c, KEY_TAB)
		check(s.song == expected_song and s.lead == expected_lead, "song/lead combo " + str(round_i))
		var coins_before: int = c.life.coins
		var mins_before: int = c.life.minutes
		key(c, KEY_E)
		check(s.stage == "sing" and c.life.coins == coins_before - 6, "started song charged once")
		# 重复支付保护：唱歌中连按 E/Enter 不得重复扣钱
		for _spam in 4: key(c, KEY_E)
		check(c.life.coins == coins_before - 6, "no double pay during sing")
		s.live = false
		if s.player: s.player.stop()

		# 测试短按（第 0 拍 = 4.0 精准命中）
		s.age = 4.0 * Club.Song.BEAT[s.song]
		s.hit(true)
		s.hit(false)
		check(s.next == 1 and s.score == 2 and s.combo == 1, "short tap perfect " + str(round_i))
		# 测试连点防抖（90ms 内连按不重复计分、不跳拍）
		var prev_score: int = s.score
		var prev_next: int = s.next
		s.age = 4.03 * Club.Song.BEAT[s.song]
		s.hit(true)
		s.hit(false)
		check(s.score == prev_score and s.next == prev_next, "rapid double-tap debounced " + str(round_i))

		# 测试漏拍（第 1 拍 = 5.0 跳过，combo 归零）
		s.age = 5.45 * Club.Song.BEAT[s.song]
		s.sing(c, .05)
		check(s.next == 2 and s.streak == 0, "missed beat resets streak " + str(round_i))

		# 推进至第 5 个音符（第 10 拍 = 10.0，10 % 8 == 2，duration = 1.25 为长按音符）
		for b_idx in [2, 3, 4]:
			s.age = s.chart[b_idx][0] * Club.Song.BEAT[s.song]
			s.hit(true)
			s.hit(false)
		check(s.next == 5 and s.chart[5][1] > 1.0, "reached hold note at beat 10 " + str(round_i))
		# 测试长按提前松开（在 +0.4 拍提前松开判 0 分并退出 holding）
		s.age = s.chart[5][0] * Club.Song.BEAT[s.song]
		s.hit(true)
		check(s.holding, "hold started " + str(round_i))
		s.age = (s.chart[5][0] + .4) * Club.Song.BEAT[s.song]
		s.hit(false)
		check(not s.holding and s.next == 6 and s.streak == 0, "early hold release judged cleanly " + str(round_i))

		# 测试暂停与失焦（NOTIFICATION_APPLICATION_FOCUS_OUT）
		var age_paused: float = s.age
		c.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(c.paused, "focus out auto-pauses sing " + str(round_i))
		c._process(.25)
		check(is_equal_approx(s.age, age_paused), "paused freezes song clock " + str(round_i))
		key(c, KEY_E)
		check(not c.paused, "unpaused sing " + str(round_i))

		# 测试静音模式 + 低帧率（round 0 用 15fps，round 1 用 20fps）跑完剩余音符
		var old_mute := AudioServer.is_bus_mute(0)
		AudioServer.set_bus_mute(0, round_i == 1)
		c.life.muted = (round_i == 1)
		var low_dt: float = (1. / 15.) if round_i == 0 else (1. / 20.)
		var guard := 0
		while s.stage == "sing" and guard < 600:
			if s.next < s.chart.size():
				var note: Array = s.chart[s.next]
				var b: float = s.beat()
				if not s.holding and absf(b - note[0]) <= .16:
					s.hit(true)
					if note[1] <= 0.: s.hit(false)
				elif s.holding and b - note[0] >= note[1]:
					s.hit(false)
			s.tick(c, low_dt)
			guard += 1
		AudioServer.set_bus_mute(0, old_mute)
		c.life.muted = false
		check(s.stage == "result" and s.score > 40, "finished song under low-fps/mute " + str(round_i))
		check(c.life.minutes >= mins_before + 25, "song advanced time " + str(round_i))
		# 回到 invite 准备下一首
		key(c, KEY_E)
		check(s.stage == "invite", "back to invite after song " + str(round_i))
	check(s.rec.songs == 2 and s.rec.best[0] > 40 and s.rec.best[1] > 40, "both songs recorded")
	c.free()

func check_bbq_order_wine_and_edges() -> void:
	var c = saturday_pair()
	tick(c, 30)
	c.slot.path = path
	c.slot.source = path
	c.slot.write(c)
	c.start_profiles()
	if c.save_page == "welcome": c.save_action("load")
	tick(c, 10)
	c.life.coins = 100
	var bubu_wallet_start: int = c.shift.money
	key(c, KEY_K)
	var s = c.club
	# 约齐三位街坊
	for code in [KEY_1, KEY_2, KEY_3]: key(c, code)
	key(c, KEY_B)
	check(s.stage == "stall" and s.scene == 1, "at river stall")

	# 开烤：扣 9 币
	var coins0: int = c.life.coins
	key(c, KEY_E)
	check(s.stage == "cook" and c.life.coins == coins0 - 9, "start grill charged 9 once")
	# 重复支付保护：烤制中连按 E(翻面) 不再扣钱
	key(c, KEY_E)
	key(c, KEY_E)
	check(c.life.coins == coins0 - 9, "no double pay during grill")

	# 未熟拦截（第 0 串热力 < 0.74）
	key(c, KEY_D)
	check(s.served == 0 and s.hint.find("没熟透") >= 0, "undercooked skewer blocked")

	# 测试失焦暂停烧烤
	var heat_before: float = s.grill[0].heat[0]
	c.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(c.paused, "focus out pauses cook")
	c._process(2.0)
	check(is_equal_approx(s.grill[0].heat[0], heat_before), "paused freezes grill heat")
	key(c, KEY_E)
	check(not c.paused, "unpaused cook")

	# 三串同时控火 + 撒微辣 + 布布保温（第 1 串由布布自动保温，第 0 串故意烤焦 >1.28 验证焦糊反馈，第 2 串完美）
	key(c, KEY_S) # spice on
	key(c, KEY_H) # mate on
	check(s.spice and s.mate, "spice and bubu mate enabled")
	# 手动把第 0 串设为焦糊但两面熟（1.42, 0.92），第 1 串用 fire() 验证布布自动保温防焦，第 2 串完美（0.9, 0.9）
	s.grill[0].heat = [1.42, .92]
	s.grill[0].warm = true
	s.grill[1].heat = [.92, .85]
	s.grill[1].side = 0
	s.grill[2].heat = [.9, .9]
	s.grill[2].warm = true
	for _step in 30: s.fire(c, .1)
	check(s.grill[1].warm and s.grill[1].heat[0] <= 1.05, "bubu mate moves skewer to warm rack before burning")

	# 依次分餐给不同对象（含街坊棉棉/阿橘/麦吉），测试焦糊提示与全部 5 人轮选
	var seen_recipients := {}
	for _r in 5:
		seen_recipients[s.recipient] = true
		key(c, KEY_TAB)
	check(seen_recipients.size() == 5, "recipient cycles through all 5 characters")

	# 给棉棉(2) 分焦糊串 0
	for _k in 6:
		if s.recipient == 2: break
		key(c, KEY_TAB)
	s.selected = 0
	key(c, KEY_D)
	check(s.served == 1 and s.eat == 2 and s.hint.find("早点翻面") >= 0, "burnt skewer gives warning and feeds mianmian")

	# 给阿橘(3) 分保温完美串 1
	for _k in 6:
		if s.recipient == 3: break
		key(c, KEY_TAB)
	s.selected = 1
	key(c, KEY_D)
	check(s.served == 2 and s.eat == 3 and s.hint.find("刚刚好") >= 0, "warm perfect skewer feeds aju")

	# 给麦吉(4) 分串 2，完成三串进入 table
	for _k in 6:
		if s.recipient == 4: break
		key(c, KEY_TAB)
	s.selected = 2
	key(c, KEY_D)
	check(s.served == 3 and s.eat == 4 and s.stage == "table" and s.rec.grills == 1, "all 3 served enters table and feeds maiji")

	# 单点（卤鸭脚4 + 毛豆2）与二次加点（再点卤鸭脚4 + 白酒5）
	key(c, KEY_O)
	check(s.stage == "order", "entered order menu")
	var coins_ord: int = c.life.coins
	key(c, KEY_1) # 卤鸭脚 4
	key(c, KEY_3) # 毛豆 2
	check(c.life.coins == coins_ord - 6 and s.orders[0] == 1 and s.orders[2] == 1, "first order charged accurately")
	key(c, KEY_E) # 返回 table
	check(s.stage == "table", "back to table after first order")
	# 二次加点
	key(c, KEY_O)
	key(c, KEY_1) # 卤鸭脚 +4
	key(c, KEY_6) # 白酒 +5
	check(s.orders[0] == 2 and s.orders[5] == 1 and s.rec.duck == 2 and c.had_wine(), "second add-on order & wine")
	# 白酒当日重复购买保护（不扣钱）
	var coins_after_wine: int = c.life.coins
	key(c, KEY_6)
	check(c.life.coins == coins_after_wine and s.orders[5] == 1 and s.hint.find("喝过") >= 0, "wine repeat purchase blocked")

	# 余额不足拦截
	c.life.coins = 1
	key(c, KEY_1) # 卤鸭脚 4 币
	check(c.life.coins == 1 and s.orders[0] == 2 and s.hint.find("还差") >= 0, "insufficient balance blocked")

	# 临近午夜拦截（minutes=1438，点单需 5 分钟 >= 1440 被拒）
	c.life.coins = 40
	var saved_min: int = c.life.minutes
	c.life.minutes = 1438
	key(c, KEY_2) # 卤豆干 3 币 5 分钟
	check(c.life.coins == 40 and s.orders[1] == 0 and s.hint.find("太晚") >= 0, "near midnight order blocked")
	c.life.minutes = saved_min

	# 核对双钱包隔离（只扣一二钱包，布布 shift.money 不变）与日记写入
	check(c.shift.money == bubu_wallet_start, "bubu wallet untouched")
	var page = Club.Book.clean(c.life).days[c.life.day]
	check(page.has("bbq") and page.bbq[0] == 3 and page.bbq[1] == 2 and page.bbq[2] == 1, "diary bbq entry accurate")

	# 退出重进（离开回街道，验证饮酒当日换控、读档、骑车与驾车限制）
	key(c, KEY_E) # order -> table
	key(c, KEY_K) # close club -> street
	check(c.club == null and c.life.place == "street", "exited club to street")
	check(c.had_wine() and not c.can_motor() and not c.offer_ride(), "wine blocks scooter and car on same day")
	# 当日切换控制角色（一二 <-> 布布）仍然禁骑禁驾，直接点击骑车/开车指令也被拦截
	var prev_brown: bool = c.shift.brown
	c.shift.brown = not prev_brown
	check(c.had_wine() and not c.can_motor() and not c.offer_ride(), "wine block persists after switching controlled bear")
	c.request("bike")
	c.request("ride_start")
	c.request("motor_open")
	check(c.life.place == "street" and c.motoring == null, "bike/ride/motor requests blocked after wine")
	c.shift.brown = prev_brown

	# 保存手动档与自动档供跨进程 replay，并先验证本进程读档限制不丢
	c.slot.path = path
	c.slot.source = path
	check(c.slot.write(c), "write manual save after wine")
	if c.profiles: c.profiles.autosave(c)
	check(FileAccess.file_exists(c.slot.path + ".auto"), "auto save exists")
	check(c.slot.read_into(c) and c.had_wine() and not c.can_motor() and not c.offer_ride(), "same-process reload keeps wine block")

	# 退出重进夜生活（验证不残留脏烤串/脏点单）
	key(c, KEY_K)
	check(c.club != null and c.club.stage == "invite" and c.club.orders.max() == 0, "re-entering club starts clean")
	key(c, KEY_K)
	check(c.club == null, "closed cleanly")

	# 隔离次日自动存档，保留第 6 天晚上的手动档与自动档供跨进程 --replay 校验
	if c.profiles: c.profiles.base = folder.path_join("next_day.bin")
	c.slot.path = folder.path_join("next_day.bin")
	# 回家睡觉到次日，再走出街道，验证次日饮酒限制解除、骑车与驾车恢复
	act(c, "guide")
	check(c.life.place == "night", "returned home at night")
	for id in ["night_bed", "night_tuck", "next", "wake_pair", "sun_yes", "wash", "out", "leave_pair"]:
		act(c, id)
	tick(c, 30)
	check(not c.had_wine(), "next day clears wine flag")
	check(c.life.place == "street" and (c.offer_ride() or c.can_motor()), "next day restores riding/driving capability")
	c.free()

func run_replay(src: String) -> void:
	var c = isolated()
	for suffix in ["", ".auto"]:
		c.slot.source = src.path_join("pair.bin" + suffix)
		check(c.slot.read_into(c), "cross-process reload " + suffix)
		var rec := Club.new(c.life).rec
		check(rec.grills >= 1 and rec.duck == 2 and rec.wine == c.life.day, "cross-process rec preserved " + suffix)
		check(c.had_wine() and not c.can_motor() and not c.offer_ride(), "cross-process wine block preserved " + suffix)
		var page = Club.Book.clean(c.life).days[c.life.day]
		check(page.has("bbq") and page.bbq[1] == 2 and page.bbq[2] == 1, "cross-process diary preserved " + suffix)
	c.free()

func run_windowed() -> void:
	var c = saturday_pair()
	c.album = folder.path_join("photos")
	c.slot.path = path
	c.slot.source = path
	tick(c, 30)
	c.life.coins = 160
	await wait_frames(4)
	# 1. 窗口实点进入 KTV（双人独唱：不约街坊）
	check(await click_btn(c, "club_open"), "clicked club_open")
	await wait_frames(4)
	var s = c.club
	var v = c.club_view
	check(s != null and v != null, "club and 3D view created")
	# 检验双人独唱（guests 全 false）
	check(s.guests == [false, false, false], "duo start without guests")
	check(await click_btn(c, "club_go"), "clicked club_go duo")
	await wait_frames(5)
	# 音画同步与真实音频设备核查（以正常速度实时驱动 _process 与 CoreAudio 对齐）
	var driver := AudioServer.get_driver_name()
	if s.live and s.player and s.player.playing:
		c.testing = false
		c.set_process(true)
		var pos0: float = s.player.get_playback_position()
		await wait_frames(22)
		var pos1: float = s.player.get_playback_position()
		var drift: float = absf(s.age - pos1)
		c.testing = true
		c.set_process(false)
		print("AL_AUDIO driver=", driver, " live=", s.live, " playing=", s.player.playing, " pos=", snappedf(pos0, .001), "->", snappedf(pos1, .001), " age=", snappedf(s.age, .001), " drift=", snappedf(drift, .001))
		check(pos1 > pos0 and drift < .2, "audio-visual clock stays synced")
	else:
		print("AL_AUDIO driver=", driver, " live=", s.live, " playing=", s.player != null and s.player.playing)
	# 结束双人独唱（返回 invite 准备满员合唱）
	s.stop_audio()
	s.change("invite")
	await wait_frames(3)

	# 2. 满员（约齐三位街坊）+ 切歌换领唱 + 完整合唱 + 拍 KTV 合影
	await check_buttons_clean(c, "KTV invite")
	for id in ["club_0", "club_1", "club_2"]:
		check(await click_btn(c, id), "clicked " + id)
	check(s.guests == [true, true, true], "all 3 guests invited")
	check(await click_btn(c, "club_song"), "clicked song switch")
	check(await click_btn(c, "club_swap"), "clicked lead swap")
	check(await click_btn(c, "club_go"), "clicked club_go full house")
	s.live = false
	if s.player: s.player.stop()
	# 推进到副歌拍并确认街坊荧光棒与主唱音符均在正常范围
	s.age = 22.5 * Club.Song.BEAT[s.song]
	v.refresh(.05)
	await wait_frames(4)
	check(v.faces[0].visible and v.faces[1].visible and v.faces[2].visible, "all 3 glowsticks visible in KTV chorus")
	check(v.notes[0].visible and v.notes[1].visible, "both chorus singing notes visible")
	# 正常跑完到 result 并实点拍 KTV 合影
	while s.stage == "sing":
		if s.next < s.chart.size() and absf(s.beat() - s.chart[s.next][0]) <= .15:
			s.hit(true)
			if s.chart[s.next - (0 if s.holding else 1)][1] <= 0.: s.hit(false)
		elif s.holding and s.next < s.chart.size() and s.beat() - s.chart[s.next][0] >= s.chart[s.next][1]:
			s.hit(false)
		s.tick(c, .05)
	v.refresh(.05)
	await wait_frames(4)
	check(s.stage == "result", "reached KTV result")
	await check_buttons_clean(c, "KTV result")
	check(await click_btn(c, "club_photo"), "clicked KTV photo")
	await wait_frames(3)
	check(s.photos[0] != "" and FileAccess.file_exists(c.album.path_join(s.photos[0])), "KTV photo saved")
	var ktv_img := Image.load_from_file(c.album.path_join(s.photos[0]))
	check(ktv_img != null and image_luma(ktv_img) > .12, "KTV photo bright and valid")

	# 3. 反复切场（KTV <-> 河滩 8 次）验证节点数和灯光数严格恒定无泄漏
	check(await click_btn(c, "club_food"), "clicked to river stall")
	v.refresh(.05)
	await wait_frames(3)
	await check_buttons_clean(c, "river stall")
	var nodes_after_both := count_nodes(v.base)
	var lights_after_both := count_lights(v.base)
	for _sw in 4:
		check(await click_btn(c, "club_music"), "switch stall->invite")
		v.refresh(.05)
		check(await click_btn(c, "club_food"), "switch invite->stall")
		v.refresh(.05)
	check(count_nodes(v.base) == nodes_after_both, "no duplicate nodes on repeated venue switch")
	check(count_lights(v.base) == lights_after_both, "no duplicate lights on repeated venue switch")

	# 4. 河滩实点烧烤（开烤 -> 翻面 -> 保温 -> 撒微辣 -> 分餐全 3 串）+ 点卤鸭脚与汽水 + 拍河滩合影
	check(await click_btn(c, "club_go"), "clicked start BBQ")
	await wait_frames(3)
	await check_buttons_clean(c, "river cook")
	check(await click_btn(c, "club_spice"), "clicked spice")
	check(await click_btn(c, "club_help"), "clicked bubu mate")
	check(await click_btn(c, "club_go"), "clicked flip")
	v.refresh(.05)
	for i in 3: s.grill[i].heat = [.92, .92]
	for i in 3:
		s.selected = i
		check(await click_btn(c, "club_serve"), "clicked serve skewer " + str(i))
		v.refresh(.05)
	check(s.stage == "table", "reached river table")
	await check_buttons_clean(c, "river table")
	check(await click_btn(c, "club_order"), "clicked open order menu")
	await check_buttons_clean(c, "river order")
	check(await click_btn(c, "club_0"), "clicked duck feet")
	check(await click_btn(c, "club_4"), "clicked soda")
	check(await click_btn(c, "club_go"), "clicked finish order")
	v.refresh(.05)
	await wait_frames(4)
	check(v.active_room.dishes[0].visible and v.active_room.dishes[4].visible, "ordered dishes visible on table")
	# 检查双熊手持食物高于桌面不穿桌
	check(v.bites[0].position.y > 1.0 and v.bites[1].position.y > 1.0, "held skewers safely above table")
	check(await click_btn(c, "club_photo"), "clicked BBQ photo")
	await wait_frames(3)
	check(s.photos[1] != "" and FileAccess.file_exists(c.album.path_join(s.photos[1])), "BBQ photo saved")
	var bbq_img := Image.load_from_file(c.album.path_join(s.photos[1]))
	check(bbq_img != null and image_luma(bbq_img) > .12, "BBQ photo bright and valid")

	# 5. 离开回街道 -> 打开相册翻阅 2 张合影并设床头框 -> 回家查卧室双联框与日记 -> 走回街道
	check(await click_btn(c, "club_back"), "exit river back to street")
	check(c.club == null and c.life.place == "street", "returned to street")
	c.memories.browse(c.album)
	check(c.memories.names.size() == 2 and c.memories.picture != null, "album has both nightlife photos")
	c.memories.apply("album_frame")
	check(c.memories.framed != "", "bedroom frame pinned from nightlife photo")
	c.memories.turn(1)
	check(c.memories.picture != null, "album turns cleanly to second photo")
	# 回家查看卧室双联框与日记（确认 karaoke 与 bbq 两页都在日记里且有图）
	act(c, "guide")
	check(c.life.place == "night", "returned home for wall frame & diary")
	c.memories.restore(c.album)
	check(c.memories.print_image != null, "bedroom wall frame renders nightlife photo")
	check(c.memories.location(s.photos[0]) == "松果 KTV" and c.memories.location(s.photos[1]) == "河滩烧烤", "album labels both nightlife venues")
	var page = Club.Book.clean(c.life).days[c.life.day]
	check(page.has("karaoke") and page.karaoke.size() == 4, "diary has karaoke entry with photo")
	check(page.has("bbq") and page.bbq.size() == 4, "diary has bbq entry with photo")
	c.diary.open(c)
	check("karaoke" in c.diary.kinds and "bbq" in c.diary.kinds, "diary displays both karaoke and bbq kinds")
	c.diary.command(c, "log_close")
	# 睡到次日再走回街道
	for id in ["night_bed", "night_tuck", "next", "wake_pair", "sun_yes", "wash", "out", "leave_pair"]:
		act(c, id)
	tick(c, 30)
	check(c.life.place == "street", "walked back out to street cleanly")
	c.free()

func run() -> void:
	mark_player()
	var args := OS.get_cmdline_user_args()
	if args.size() == 2 and args[0] == "--replay":
		folder = args[1]
		path = folder.path_join("pair.bin")
		run_replay(folder)
		player_untouched()
		print("NIGHTLIFE_WRAP_REPLAY ", checks, " checks, ", failures, " failures")
		quit(int(failures != 0))
		return

	var keep_replay_dir := ""
	if args.size() == 2 and args[0] == "--save-dir":
		keep_replay_dir = args[1]
		folder = keep_replay_dir
	else:
		folder = OS.get_temp_dir().path_join("al-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")

	if args.has("--window"):
		await run_windowed()
		player_untouched()
		cleanup_dir(folder)
		print("NIGHTLIFE_WRAP_WINDOW ", DisplayServer.window_get_size(), " ", checks, " checks, ", failures, " failures")
		quit(int(failures != 0))
		return

	check_entries_and_saves()
	check_rhythm_and_audio()
	check_bbq_order_wine_and_edges()
	player_untouched()
	if keep_replay_dir == "":
		cleanup_dir(folder)
	print("NIGHTLIFE_WRAP_HEADLESS ", checks, " checks, ", failures, " failures")
	quit(int(failures != 0))
