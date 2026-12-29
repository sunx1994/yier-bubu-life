extends "res://tests/morning_saturday.gd"
## Stage H wrap checks. Isolated album and checkpoint only. FIXTURE marks prepared state.
## Headless by default. With a window, pass -- OUTPUT for stills and live timings.

var shots := ""
var graphical := false
const SLOTS := [454., 580., 706., 832., 958.]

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

func saturday():
	var c = trial()
	c.album = folder
	c.slot.path = path
	c.life.day = 6
	for id in ["wake_pair", "wash", "out", "leave_pair"]:
		act(c, id)
	check(c.on_date(), "FIXTURE Saturday pair outing")
	return c

func to_crane(c) -> bool:
	if not venue(c, "sat_go", "mall", 1):
		return false
	if not venue(c, "es_up", "mall", 2):
		return false
	return venue(c, "crane", "mall", 2)

func five_toys() -> void:
	var toys: Array = ["蜂蜜小熊", "草莓兔", "薄荷猫", "布丁小鸭", "蓝莓企鹅"]
	for i in toys.size():
		var c = saturday()
		if not to_crane(c):
			c.free()
			continue
		try_slot(c, SLOTS[i])
		check(c.mall.machine.result == 1 and c.mall.machine.prize == toys[i], "caught " + toys[i])
		if i % 2 == 0:
			c.request("sat_give")
		else:
			c.request("sat_keep")
		c.request("sat_give")
		tick(c, 270)
		var entry = c.life.souvenirs.pair_owners.get(toys[i], {})
		check(entry.get("owner", "") in ["一二", "布布"] and c.life.souvenirs.get("display_toy") == toys[i], "kept or gifted " + toys[i])
		venue(c, "crane", "mall", 2)
		check(c.life.panel == "toys", "collection shows " + toys[i])
		c.request("mall_close")
		c.free()

func try_slot(c, x: float) -> void:
	if c.mall.machine.result < 0:
		c.request("claw_drop")
		tick(c, 2)
	for i in 720:
		if absf(c.mall.machine.x - x) < 4.:
			break
		tick(c, 1)
	c.request("claw_drop")
	key(c, KEY_TAB)
	tick(c, 240)

func gifts_and_retry() -> void:
	var c = saturday()
	if not to_crane(c):
		c.free()
		return
	var t: int = c.life.minutes
	try_slot(c, 516.)
	check(c.mall.machine.result < 0 and c.life.minutes == t, "first miss free")
	try_slot(c, 516.)
	check(c.mall.machine.result < 0 and not c.bubu_first(), "second miss same driver")
	key(c, KEY_TAB)
	check(c.bubu_first() and c.mall.machine.result == 0, "swap after misses")
	try_slot(c, SLOTS[2])
	check(c.mall.machine.result == 1, "Bubu catches after swap")
	c.request("sat_give")
	c.request("sat_give")
	c.request("sat_keep")
	tick(c, 270)
	check(c.life.souvenirs.pair_owners["薄荷猫"].giver == "布布" and c.life.souvenirs.pair_owners["薄荷猫"].owner == "一二", "one gift despite repeat clicks")
	venue(c, "crane", "mall", 2)
	check(c.life.panel == "toys" and c.life.minutes == t + 15, "same day cannot take another toy")
	c.request("mall_close")
	c.free()

	c = saturday()
	if not to_crane(c):
		c.free()
		return
	try_slot(c, SLOTS[0])
	c.request("sat_keep")
	tick(c, 270)
	check(c.life.souvenirs.pair_owners["蜂蜜小熊"].owner == "一二" and c.life.souvenirs.pair_owners["蜂蜜小熊"].giver == "一二", "Yier keeps own toy")
	c.free()

	c = saturday()
	if not to_crane(c):
		c.free()
		return
	try_slot(c, SLOTS[2])
	c.request("sat_give")
	tick(c, 270)
	check(c.life.souvenirs.pair_owners["薄荷猫"].giver == "一二" and c.life.souvenirs.pair_owners["薄荷猫"].owner == "布布", "Yier gives toy to Bubu")
	c.free()

func routes() -> void:
	var walk = saturday()
	check(walk.on_date() and walk.life.position.distance_to(walk.store.pal.feet) < 170., "walk out together")
	venue(walk, "sat_go", "mall", 1)
	check(walk.on_date() and walk.room_pos.distance_to(walk.store.pal.feet) < 2.4, "walk into mall together")
	venue(walk, "mall_exit", "street")
	walk.free()

	var c = saturday()
	var coins: int = c.life.coins
	c.request("metro")
	tick(c, 380)
	check(c.life.panel == "metro", "metro panel")
	c.request("rail5")
	tick(c, 400)
	check(c.on_date() and c.life.coins == coins - c.city.FARE, "one fare together")
	if not venue(c, "mall", "mall", 1):
		c.free()
		return
	venue(c, "visit_flower", "store")
	check(c.on_date(), "shop keeps both")
	venue(c, "shop_exit", "mall", 1)
	c.request("directory")
	venue(c, "level3", "mall", 3)
	venue(c, "lift_to1", "mall", 1)
	venue(c, "es_up", "mall", 2)
	venue(c, "es_down", "mall", 1)
	venue(c, "mall_exit", "street")
	check(c.on_date() and c.life.position.distance_to(c.store.pal.feet) < 170., "leave mall together")
	venue(c, "sat_home", "night")
	check(c.life.place == "night" and not c.on_date(), "home after date")
	act(c, "out")
	check(c.life.place == "street", "can go out again")
	c.free()

func photos() -> void:
	var c = saturday()
	if not venue(c, "sat_go", "mall", 1):
		c.free()
		return
	venue(c, "es_up", "mall", 2)
	venue(c, "es_up", "mall", 3)
	var t: int = c.life.minutes
	venue(c, "photo", "mall", 3)
	check(c.life.panel == "postcard" and not c.life.souvenirs.photo.get("toy", ""), "empty hands photo")
	c.request("mall_close")
	venue(c, "photo", "mall", 3)
	check(c.life.minutes == t + 10, "retake no extra time")
	c.request("mall_close")
	c.free()

	c = saturday()
	var album := folder.path_join("date")
	DirAccess.make_dir_recursive_absolute(album)
	c.album = album
	if not to_crane(c):
		c.free()
		return
	try_claw(c, false)
	c.request("sat_give")
	tick(c, 270)
	venue(c, "es_up", "mall", 3)
	venue(c, "photo", "mall", 3)
	check(c.life.souvenirs.photo.get("toy") == "薄荷猫", "photo with toy")
	c.request("mall_close")
	c.request("directory")
	venue(c, "level1", "mall", 1)
	venue(c, "mall_exit", "street")
	venue(c, "sat_home", "night")
	var name := "mall-2026-04-02T08-57-00-24-d6-m537.png"
	if DisplayServer.get_name() == "headless":
		var photo := Image.create(1280, 720, false, Image.FORMAT_RGB8)
		photo.fill(Color("f0b089"))
		check(photo.save_png(album.path_join(name)) == OK, "FIXTURE mall photo")
	else:
		name = c.life.souvenirs.photo.get("file", "")
		check(name.begins_with("mall-") and FileAccess.file_exists(album.path_join(name)), "real mall photo saved")
	key(c, KEY_P)
	key(c, KEY_3)
	check(c.phone.page == "album" and c.memories.picture != null, "mall photo in album")
	c.request("album_star")
	c.request("album_frame")
	check(c.memories.framed.begins_with("mall-"), "pin mall photo")
	key(c, KEY_P)
	check(DirAccess.rename_absolute(album.path_join(c.memories.framed), album.path_join("gone.png")) == OK, "FIXTURE hide mall photo")
	c.request("frame_album")
	check(c.memories.framed == "" and not c.memories.print_image, "missing mall photo recovers")
	check(DirAccess.rename_absolute(album.path_join("gone.png"), album.path_join(name)) == OK, "FIXTURE restore mall photo")
	c.memories.restore(album)
	if c.memories.framed != name:
		c.memories.browse(album)
		c.memories.apply("album_frame")
	key(c, KEY_P)
	check(c.phone.page == "", "close album before save")
	key(c, KEY_F2)
	check(c.slot.exists(), "F2 after date")
	c.free()
	c = trial()
	c.album = album
	c.slot.path = path
	key(c, KEY_F3)
	tick(c, 3)
	check(c.life.place == "night" and c.memories.framed.begins_with("mall-"), "F3 restores mall frame")
	check(c.life.souvenirs.get("pair_owners", {}).get("薄荷猫", {}).get("owner", "") == "布布", "F3 restores gift owner")
	c.free()

func sunday_and_solo() -> void:
	var c = trial()
	c.life.day = 7
	for id in ["wake_pair", "wash", "out", "leave_pair"]:
		act(c, id)
	check(c.on_date() and c.life.weekend(), "Sunday pair outing")
	check(not c.life.flags.has("partner"), "Sunday date leaves colleague invite free")
	c.free()

	var solo = trial()
	solo.album = folder
	solo.life.day = 6
	for id in ["wake_pair", "wash", "out", "leave_alone"]:
		act(solo, id)
	check(solo.life.place == "street" and not solo.on_date(), "solo weekend unchanged")
	check(not solo.life.flags.has("bubu_date") and not solo.life.flags.has("partner"), "solo weekend keeps original outing")
	var solo_coins: int = solo.life.coins
	var solo_money: int = solo.shift.money
	var solo_minutes: int = solo.life.minutes
	solo.free()

	var pair = saturday()
	check(not pair.life.flags.has("partner"), "Saturday date leaves colleague invite free")
	check(pair.life.coins == solo_coins and pair.shift.money == solo_money, "pair outing keeps both wallets")
	check(pair.life.minutes == solo_minutes, "pair outing keeps the same morning clock")
	pair.free()

func evening_after_date() -> void:
	var c = saturday()
	venue(c, "sat_go", "mall", 1)
	venue(c, "mall_exit", "street")
	venue(c, "sat_home", "night")
	var coins: int = c.life.coins
	var money: int = c.shift.money
	c.request("dinner")
	c.request("share_meal")
	for i in 340:
		if c.breakfast.sharing:
			break
		tick(c, 1)
	tick(c, 360)
	check(c.life.flags.has("dinner") and c.life.coins == coins and c.shift.money == money, "dinner after date keeps wallets")
	c.request("night_sofa")
	for i in 800:
		if c.animation == "relax":
			break
		tick(c, 1)
	tick(c, 460)
	check(c.life.flags.has("relax"), "sofa after date")
	c.request("night_bed")
	for i in 800:
		if c.phase == c.Phase.BEDSIDE:
			break
		tick(c, 1)
	c.request("night_tuck")
	tick(c, 400)
	act(c, "next")
	act(c, "wake_pair")
	check(c.life.day == 7 and c.life.place == "home", "wake together next morning")
	check(c.life.souvenirs.get("display_toy", "") == "" and c.life.souvenirs.get("pair_owners", {}).is_empty(), "evening without toy stays empty")
	c.free()

	c = saturday()
	if to_crane(c):
		try_slot(c, SLOTS[2])
		c.request("sat_give")
		tick(c, 270)
		venue(c, "es_up", "mall", 3)
		venue(c, "photo", "mall", 3)
		c.request("mall_close")
		c.request("directory")
		venue(c, "level1", "mall", 1)
		venue(c, "mall_exit", "street")
		venue(c, "sat_home", "night")
		var gift_coins: int = c.life.coins
		var gift_money: int = c.shift.money
		c.request("dinner")
		c.request("share_meal")
		for i in 340:
			if c.breakfast.sharing:
				break
			tick(c, 1)
		tick(c, 360)
		check(c.life.flags.has("dinner") and c.life.coins == gift_coins and c.shift.money == gift_money, "dinner after gift keeps wallets")
		c.request("night_sofa")
		for i in 800:
			if c.animation == "relax":
				break
			tick(c, 1)
		tick(c, 460)
		check(c.life.flags.has("relax"), "sofa after gift")
		c.request("night_bed")
		for i in 800:
			if c.phase == c.Phase.BEDSIDE:
				break
			tick(c, 1)
		c.request("night_tuck")
		tick(c, 400)
		act(c, "next")
		act(c, "wake_pair")
		check(c.life.day == 7 and c.life.souvenirs.get("display_toy") == "薄荷猫", "toy kept next morning")
		check(c.life.souvenirs.get("pair_owners", {}).get("薄荷猫", {}).get("owner", "") == "布布", "gift owner kept next morning")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("saturday-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		shots = args[0]
		DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	mixed_album()
	five_toys()
	gifts_and_retry()
	routes()
	photos()
	sunday_and_solo()
	evening_after_date()

	if graphical:
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var stills := folder.path_join("stills")
		DirAccess.make_dir_recursive_absolute(stills)
		var c = saturday()
		c.album = stills
		c.set_process(true)
		venue(c, "sat_go", "mall", 1)
		await shot(c, "mall_1280")
		await sample(2.0, "mall_1280")
		c.request("es_up")
		tick(c, 90)
		await shot(c, "escalator_1280")
		tick(c, 535)
		check(c.mall.level == 2, "escalator arrives floor 2")
		venue(c, "crane", "mall", 2)
		try_slot(c, 516.)
		await shot(c, "miss_1280")
		key(c, KEY_TAB)
		try_slot(c, SLOTS[2])
		await shot(c, "caught_1280")
		c.request("sat_give")
		tick(c, 50)
		await shot(c, "gift_1280")
		await sample(2.0, "gift_1280")
		tick(c, 220)
		venue(c, "es_up", "mall", 3)
		c.request("photo")
		await watch(c, 625)
		check(c.life.panel == "postcard", "photo postcard ready")
		await shot(c, "photo_1280")
		c.request("mall_close")
		c.request("directory")
		venue(c, "level1", "mall", 1)
		venue(c, "mall_exit", "street")
		venue(c, "sat_home", "night")
		key(c, KEY_P)
		key(c, KEY_3)
		c.request("album_frame")
		key(c, KEY_P)
		await shot(c, "home_1280")
		key(c, KEY_P)
		key(c, KEY_3)
		await shot(c, "album_1280")
		c.free()

		c = saturday()
		c.album = stills
		c.set_process(true)
		venue(c, "sat_go", "mall", 1)
		await shot(c, "mall_1120", Vector2i(1120, 630))
		c.request("es_up")
		tick(c, 90)
		await shot(c, "escalator_1120", Vector2i(1120, 630))
		tick(c, 535)
		check(c.mall.level == 2, "1120 escalator arrives floor 2")
		venue(c, "crane", "mall", 2)
		try_slot(c, 516.)
		await shot(c, "miss_1120", Vector2i(1120, 630))
		key(c, KEY_TAB)
		try_slot(c, SLOTS[2])
		await shot(c, "caught_1120", Vector2i(1120, 630))
		c.request("sat_keep")
		tick(c, 50)
		await shot(c, "keep_1120", Vector2i(1120, 630))
		tick(c, 220)
		venue(c, "es_up", "mall", 3)
		c.request("photo")
		await watch(c, 625)
		check(c.life.panel == "postcard", "1120 photo postcard ready")
		await shot(c, "photo_1120", Vector2i(1120, 630))
		c.request("mall_close")
		c.request("directory")
		venue(c, "level1", "mall", 1)
		venue(c, "mall_exit", "street")
		venue(c, "sat_home", "night")
		key(c, KEY_P)
		key(c, KEY_3)
		c.request("album_frame")
		key(c, KEY_P)
		await shot(c, "home_1120", Vector2i(1120, 630))
		await sample(2.0, "home_1120")
		key(c, KEY_P)
		key(c, KEY_3)
		await shot(c, "album_1120", Vector2i(1120, 630))
		c.free()

	print("MORNING_SATURDAY_WRAP ", checks, " checks, ", failures, " failures.")
	quit(1 if failures else 0)
