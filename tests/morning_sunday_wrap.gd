extends "res://tests/morning_sunday.gd"
## Stage I wrap checks. Isolated album and checkpoint only. FIXTURE marks prepared state.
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

func sunday():
	var c = trial()
	c.album = folder
	c.slot.path = path
	act(c, "sun_start")
	check(c.life.day == 7 and c.inviting == "ask", "FIXTURE Sunday invitation")
	return c

func memories() -> void:
	var c = trial()
	c.album = folder
	c.life.day = 7
	check(c.coffee.recall(c) == "今天不用赶时间，换我约你呀。", "no invented Saturday memory")
	# FIXTURE: both gift directions, self-keep, stale week and last coffee.
	c.life.souvenirs = {"display_toy": "薄荷猫", "pair_owners": {"薄荷猫": {"giver": "布布", "owner": "一二", "day": 6}}}
	check(c.coffee.recall(c).contains("昨天送你的薄荷猫"), "Bubu gift remembered")
	c.life.souvenirs.pair_owners["薄荷猫"] = {"giver": "一二", "owner": "布布", "day": 6}
	check(c.coffee.recall(c).contains("你送我的薄荷猫"), "Yier gift remembered")
	c.life.souvenirs.pair_owners["薄荷猫"] = {"giver": "一二", "owner": "一二", "day": 6}
	check(c.coffee.recall(c).contains("自己留着"), "kept toy remembered")
	c.life.souvenirs.pair_owners["薄荷猫"] = {"giver": "布布", "owner": "布布", "day": 6}
	check(c.coffee.recall(c).contains("我自己留着"), "Bubu remembers keeping her own toy")
	c.life.souvenirs.pair_owners["薄荷猫"].day = 5
	check(not c.coffee.recall(c).contains("昨天"), "older gift is not yesterday")
	c.life.souvenirs = {"coffee_date": {"day": 7, "yier": "coffee", "bubu": "cake", "shared": true}}
	c.life.day = 14
	check(c.coffee.recall(c).contains("拿铁"), "next Sunday remembers last coffee")
	c.free()

	c = trial()
	c.album = folder
	c.slot.path = path
	act(c, "sat_start")
	for id in ["wash", "out", "leave_pair"]:
		act(c, id)
	if venue(c, "sat_go", "mall", 1) and venue(c, "es_up", "mall", 2) and venue(c, "crane", "mall", 2):
		try_claw(c, false)
		c.request("sat_give")
		tick(c, 270)
		venue(c, "es_up", "mall", 3)
		venue(c, "photo", "mall", 3)
		c.request("mall_close")
		c.request("directory")
		venue(c, "level1", "mall", 1)
		venue(c, "mall_exit", "street")
		venue(c, "sat_home", "night")
		act(c, "night_bed")
		act(c, "night_tuck")
		act(c, "next")
		act(c, "wake_pair")
		check(c.life.day == 7 and c.inviting == "ask", "Sunday after real Saturday gift")
		check(c.coffee.recall(c).contains("你送我的薄荷猫"), "real Saturday gift remembered")
	c.free()

func invitations() -> void:
	var c = sunday()
	c.request("sun_later")
	act(c, "wash")
	check(c.inviting == "" and not c.cafe_invited(), "wait after later")
	act(c, "breakfast")
	act(c, "share_meal")
	check(c.inviting == "ask" and c.life.flags.get("sunday_invite") == "later", "breakfast asks again")
	c.request("sun_stay")
	check(c.inviting == "" and c.life.flags.get("sunday_invite") == "home", "decline after breakfast")
	act(c, "out")
	act(c, "leave_alone")
	check(c.life.place == "street" and not c.on_date(), "solo after decline")
	if venue(c, "shop1", "store"):
		act(c, "sun_table")
		check(c.life.panel != "sunday" and c.coffee.stage == "", "solo cafe stays original")
		venue(c, "shop_exit", "street")
	c.free()

	c = sunday()
	c.request("sun_yes")
	check(c.cafe_invited() and not c.lead_bubu, "accept keeps Yier leading at home")
	for id in ["wash", "out", "leave_pair"]:
		act(c, id)
	key(c, KEY_TAB)
	check(c.bubu_first() and c.on_date(), "Bubu can lead to cafe")
	if venue(c, "sun_go", "store"):
		check(c.store.kind == "cafe" and c.on_date(), "Bubu lead still arrives together")
	c.free()

	c = sunday()
	c.request("sun_stay")
	check(c.life.flags.get("sunday_invite") == "home" and c.inviting == "", "first decline")
	c.free()

func payments() -> void:
	var c = sunday()
	if not reach_table_from_invite(c):
		c.free()
		return
	var clock: int = c.life.minutes
	c.request("sun_pick0")
	c.request("sun_back")
	check(c.coffee.stage == "menu" and c.life.minutes == clock, "reselect returns to menu")
	c.request("sun_pick0")
	c.life.coins = 21
	c.request("sun_treat")
	check(c.coffee.stage == "bill" and c.coffee.notice.contains("还差") and c.life.coins == 21, "one coin short")
	c.life.coins = 22
	c.request("sun_treat")
	c.request("sun_treat")
	c.request("sun_split")
	check(c.coffee.stage == "table" and c.life.coins == 0 and c.life.minutes == clock + 15, "exact treat once")
	check(not c.life.flags.has("paid_cafe") and c.life.souvenirs.coffee_date.paid == [22, 0], "date pay is not counter pay")
	c.request("sun_leave")
	c.free()

	c = trial()
	c.album = folder
	c.life.day = 14
	c.shift.money = 30
	act(c, "wake_pair")
	if reach_table_from_invite(c):
		var coins: int = c.life.coins
		c.request("sun_pick2")
		c.request("sun_split")
		check(c.life.coins == coins - 8 and c.shift.money == 20, "split uses both wallets")
		c.request("sun_leave")
		check(not c.life.souvenirs.coffee_date.shared, "share can be skipped")
	c.free()

	c = trial()
	c.album = folder
	c.life.day = 14
	c.shift.money = 21
	act(c, "wake_pair")
	if reach_table_from_invite(c):
		c.request("sun_pick1")
		c.request("sun_bubu")
		check(c.coffee.stage == "bill" and c.coffee.notice.contains("布布还差"), "Bubu one coin short")
		c.shift.money = 22
		c.request("sun_bubu")
		check(c.coffee.stage == "table" and c.shift.money == 0 and c.life.souvenirs.coffee_date.paid == [0, 22], "Bubu exact treat")
		c.request("sun_leave")
	c.free()

func reach_table_from_invite(c) -> bool:
	if c.inviting == "ask":
		c.request("sun_yes")
	for id in ["wash", "out", "leave_pair"]:
		act(c, id)
	if not venue(c, "sun_go", "store"):
		return false
	act(c, "sun_table")
	check(c.coffee.stage == "menu", "invitation reaches cafe menu")
	return c.coffee.stage == "menu"

func cafe_and_photos() -> void:
	var c = sunday()
	if not reach_table_from_invite(c):
		c.free()
		return
	c.request("sun_pick0")
	c.request("sun_treat")
	c.request("sun_share")
	tick(c, 240)
	check(c.life.flags.has("shared_cake"), "shared cake")
	c.request("sun_chat")
	check(c.coffee.notice.contains("拿铁"), "chat uses actual order")
	if DisplayServer.get_name() == "headless":
		c.request("sun_snap")
		tick(c, 90)
		check(not c.life.flags.has("cafe_print"), "headless snap writes no photo")
	c.request("sun_leave")
	venue(c, "sat_home", "night")
	check(c.life.minutes < 1080 and not c.flat.night_light(c.life), "daylight home")
	var name := "cafe-2026-04-03T08-11-00-24-d7-m491.png"
	var mall := "mall-2026-04-02T08-57-00-24-d6-m537.png"
	var photo := Image.create(1280, 720, false, Image.FORMAT_RGB8)
	photo.fill(Color("d7efe8"))
	check(photo.save_png(folder.path_join(name)) == OK, "FIXTURE cafe photo")
	photo.fill(Color("f0b089"))
	check(photo.save_png(folder.path_join(mall)) == OK, "FIXTURE mall photo")
	key(c, KEY_P)
	key(c, KEY_3)
	check(c.phone.page == "album" and c.memories.names.size() >= 2, "mixed mall and cafe album")
	c.request("album_frame")
	check(c.memories.framed.begins_with("cafe-") or c.memories.framed.begins_with("mall-"), "pin first mixed photo")
	c.request("album_next")
	c.request("album_frame")
	check(c.memories.framed != "", "replace frame photo")
	key(c, KEY_P)
	var framed: String = c.memories.framed
	check(DirAccess.rename_absolute(folder.path_join(framed), folder.path_join("gone.png")) == OK, "FIXTURE hide framed photo")
	c.request("frame_album")
	check(c.memories.framed == "" and not c.memories.print_image, "missing cafe photo recovers")
	check(DirAccess.rename_absolute(folder.path_join("gone.png"), folder.path_join(framed)) == OK, "FIXTURE restore framed photo")
	c.memories.restore(folder)
	if c.memories.framed != framed:
		c.memories.browse(folder)
		c.memories.apply("album_frame")
	key(c, KEY_P)
	act(c, "out")
	check(c.life.place == "street", "go out again after cafe")
	venue(c, "sat_home", "night")
	c.request("night_sofa")
	for i in 800:
		if c.animation == "relax":
			break
		tick(c, 1)
	tick(c, 460)
	check(c.life.flags.has("relax") and c.flat.sofa_open(c).contains("草莓"), "sofa recalls shared cake")
	c.life.minutes = 1079
	check(not c.flat.night_light(c.life), "17:59 still daylight")
	c.life.minutes = 1080
	check(c.flat.night_light(c.life), "18:00 turns night")
	c.life.minutes = 1100
	c.request("night_bed")
	for i in 800:
		if c.phase == c.Phase.BEDSIDE:
			break
		tick(c, 1)
	c.request("night_tuck")
	tick(c, 400)
	key(c, KEY_F2)
	check(c.slot.exists(), "F2 after Sunday night")
	c.free()
	c = trial()
	c.album = folder
	c.slot.path = path
	key(c, KEY_F3)
	tick(c, 3)
	check(c.life.place == "report" or c.life.place == "night" or c.life.place == "bed", "F3 restores Sunday checkpoint")
	if c.life.place == "report":
		act(c, "next")
	elif c.life.place == "night":
		act(c, "sleep")
		act(c, "next")
	act(c, "wake_pair")
	check(c.life.day == 8 and c.life.souvenirs.get("coffee_date", {}).get("shared", false), "coffee memory kept next day")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("sunday-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		shots = args[0]
		DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	memories()
	invitations()
	payments()
	cafe_and_photos()

	if graphical:
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var stills := folder.path_join("stills")
		DirAccess.make_dir_recursive_absolute(stills)
		var c = sunday()
		c.album = stills
		c.set_process(true)
		await shot(c, "invite_1280")
		await sample(2.0, "invite_1280")
		c.request("sun_yes")
		for id in ["wash", "out", "leave_pair"]:
			act(c, id)
		venue(c, "sun_go", "store")
		await shot(c, "cafe_1280")
		act(c, "sun_table")
		await shot(c, "menu_1280")
		c.request("sun_pick0")
		await shot(c, "bill_1280")
		c.life.coins = 10
		c.request("sun_treat")
		await shot(c, "short_1280")
		c.life.coins = 80
		c.request("sun_treat")
		await shot(c, "table_1280")
		c.request("sun_share")
		await watch(c, 70)
		await shot(c, "share_1280")
		await watch(c, 170)
		c.request("sun_snap")
		await watch(c, 90)
		await shot(c, "photo_1280")
		c.request("sun_leave")
		venue(c, "sat_home", "night")
		await shot(c, "home_1280")
		await sample(2.0, "home_1280")
		c.free()

		c = sunday()
		c.album = stills
		c.set_process(true)
		await shot(c, "invite_1120", Vector2i(1120, 630))
		c.request("sun_later")
		act(c, "wash")
		act(c, "breakfast")
		act(c, "share_meal")
		await shot(c, "later_1120", Vector2i(1120, 630))
		c.request("sun_yes")
		for id in ["out", "leave_pair"]:
			act(c, id)
		venue(c, "sun_go", "store")
		act(c, "sun_table")
		await shot(c, "menu_1120", Vector2i(1120, 630))
		c.request("sun_pick1")
		await shot(c, "bill_1120", Vector2i(1120, 630))
		c.shift.money = 0
		c.request("sun_bubu")
		await shot(c, "short_1120", Vector2i(1120, 630))
		c.request("sun_back")
		c.request("sun_pick0")
		c.request("sun_treat")
		await shot(c, "table_1120", Vector2i(1120, 630))
		c.request("sun_share")
		await watch(c, 240)
		c.request("sun_snap")
		await watch(c, 90)
		await shot(c, "photo_1120", Vector2i(1120, 630))
		c.request("sun_leave")
		venue(c, "sat_home", "night")
		await shot(c, "home_1120", Vector2i(1120, 630))
		await sample(2.0, "home_1120")
		c.free()

	print("MORNING_SUNDAY_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
