extends "res://tests/morning_roastery.gd"
## Z wrap checks. Isolated checkpoint, album and stills only.
## Headless by default. Windowed stills stay outside the project.

const Looks = preload("res://scripts/morning/closet/looks.gd")
const Keeps = preload("res://scripts/morning/gifts/book.gd")
const Isle = preload("res://scripts/morning/islet/passport.gd")
const HATS := {"yier": [1, 1, 1, 1, 0], "bubu": [2, 2, 2, 2, 0]}

func dress(c) -> void:
	c.life.souvenirs.closet = {"yier": HATS.yier.duplicate(), "bubu": HATS.bubu.duplicate()}

func hats_on(c) -> bool:
	var looks := Looks.read(c.life)
	return looks.size() == 2 and looks[0][3] == 1 and looks[1][3] == 2

func plant_keeps(c) -> void:
	var day: int = c.life.day
	c.life.souvenirs.qinghai = {
		"shells": [day, 0, 0],
		"gifts": [{"kind": 0, "day": day, "trip": day * 1440 + 80, "seen": true}],
		"cards": [{"kind": 2, "day": day, "trip": day * 1440 + 80, "seen": true}]
	}
	c.life.souvenirs.cloud_isle = {"marks": [day, 0, day], "fish": [day, 0, 0], "scoops": [0, 1], "favorite": 0}
	Local.new(c.life).save_visit(0, 1)

func keeps(c) -> Array:
	return [Keeps.read(c.life), Isle.read(c.life), c.life.souvenirs.get("neighbors", {}).duplicate(true)]

func same_keeps(c, before: Array, why: String) -> void:
	check(keeps(c) == before, why)

func wait_shop(c, phase: String) -> bool:
	for i in 400:
		if c.baristas and c.baristas.phase == phase:
			return true
		tick(c, 1)
	check(false, "missing shop phase %s from %s" % [phase, str(c.baristas.phase if c.baristas else c.life.panel)])
	return false

func enter_shop(c) -> bool:
	key(c, KEY_N)
	check(c.baristas != null and c.life.panel == "roastery", "N opens shop")
	return c.baristas != null

func settle_shop(c) -> void:
	if not c.baristas:
		return
	if c.baristas.ledger.scores.size() > c.baristas.ledger.paid:
		if c.baristas.phase != "close":
			key(c, KEY_K)
			tick(c, 4)
		key(c, KEY_E)
		tick(c, 4)

func leave_shop(c) -> void:
	settle_shop(c)
	for i in 4:
		if not c.baristas:
			break
		key(c, KEY_K)
		tick(c, 8)
	check(not c.baristas and c.life.panel == "" and c.can_open_shop(), "K leaves shop")

func restock(c) -> void:
	key(c, KEY_P)
	key(c, KEY_R)
	key(c, KEY_E)
	check(c.baristas and c.baristas.phase != "stock", "restock paid")

func brew(c, i: int) -> void:
	service(c, i)
	key(c, KEY_K)
	tick(c, 8)

func go_home(c) -> bool:
	c.request("sat_home")
	tick(c, 4300)
	check(c.life.place == "night" and c.can_read_accounts(), "home after shop")
	return c.life.place == "night"

func reload_home():
	var c = isolated()
	key(c, KEY_F3)
	tick(c, 30)
	check(c.life.place == "night", "F3 restores night home")
	return c

func live_name(prefix: String) -> String:
	var found := ""
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(prefix) and file.ends_with(".png"):
			found = file
	return found

func live_names(prefix: String) -> Array:
	var found := []
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(prefix) and file.ends_with(".png"):
			found.append(file)
	found.sort()
	return found

func snap_shop(c) -> String:
	tick(c, 36)
	if graphical:
		c.queue_redraw()
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
	key(c, KEY_C)
	tick(c, 4)
	if graphical:
		await process_frame
		await RenderingServer.frame_post_draw
	var names := live_names("roastery-")
	var name: String = names[-1] if names.size() > 0 else ""
	check(name != "", "live roastery photo")
	if name != "":
		var image := Image.new()
		check(image.load(folder.path_join(name)) == OK and image.get_size() == Vector2i(1280, 720), "roastery is 1280x720")
	return name

func sunday_invite() -> void:
	var c = sunday_pair()
	plant_keeps(c)
	var before := keeps(c)
	var start: int = c.life.minutes
	var wallet: int = c.life.coins
	var other: int = c.shift.money
	check(c.cafe_invited() and c.can_open_shop(), "Sunday cafe invite can open shop")
	check(enter_shop(c), "Sunday N entry")
	check(c.baristas.ledger.guest(0) == 1, "Sunday first guest is orange")
	restock(c)
	check(c.life.coins == wallet - 12 and c.baristas.ledger.stock == [2, 2, 1], "Sunday fill costs 12")
	service(c, 1)
	check(c.baristas.ledger.scores == [2] and c.life.minutes == start + 15, "Sunday first cup")
	check(c.baristas.ledger.stock == [1, 2, 1], "Sunday americano uses one bean")
	key(c, KEY_K)
	key(c, KEY_E)
	check(c.life.coins == wallet - 12 + 7 and c.shift.money == other + 4, "Sunday early close split")
	leave_shop(c)
	check(c.cafe_invited() and c.on_date(), "Sunday invitation remains")
	check(c.life.coins + c.shift.money == wallet + other - 1, "Sunday wallets after one cup")
	same_keeps(c, before, "Sunday shop keeps collections")
	c.free()

func saturday_dressed() -> void:
	var c = saturday_pair()
	dress(c)
	plant_keeps(c)
	var before := keeps(c)
	check(hats_on(c) and c.can_open_shop(), "dressed Saturday pair")
	check(enter_shop(c), "dressed Saturday N entry")
	check(c.baristas.ledger.guest(0) == 0, "Saturday first guest is cotton")
	restock(c)
	service(c, 0)
	check(c.baristas.ledger.stock == [1, 1, 1] and c.baristas.ledger.scores == [2], "latte consumes bean and milk")
	key(c, KEY_K)
	key(c, KEY_E)
	leave_shop(c)
	check(hats_on(c), "outfits stay after shop")
	same_keeps(c, before, "dressed Saturday keeps collections")
	c.free()

func stock_cap() -> void:
	var c = saturday_pair()
	plant_keeps(c)
	var wallet: int = c.life.coins
	enter_shop(c)
	key(c, KEY_P)
	for i in 9:
		key(c, KEY_1)
	check(c.baristas.ledger.basket == [9, 0, 0], "nine beans in basket")
	key(c, KEY_1)
	check(c.baristas.ledger.basket == [9, 0, 0] and "9 份" in c.baristas.notice, "tenth bean blocked")
	c.life.coins = 40
	key(c, KEY_E)
	check(c.baristas.ledger.stock == [9, 0, 0] and c.life.coins == 13, "buy nine beans")
	key(c, KEY_P)
	key(c, KEY_1)
	check(c.baristas.ledger.basket == [0, 0, 0] and "9 份" in c.baristas.notice, "stock cap blocks extra bean")
	key(c, KEY_2)
	key(c, KEY_E)
	check(c.baristas.ledger.stock == [9, 1, 0] and c.life.coins == 11, "milk still fits")
	key(c, KEY_P)
	key(c, KEY_2)
	key(c, KEY_V)
	check(c.baristas.ledger.basket == [0, 0, 0] and c.baristas.ledger.stock == [9, 1, 0], "clear keeps bought stock")
	key(c, KEY_K)
	check(c.baristas.phase == "ready" and c.life.coins == 11, "cancel stock returns")
	check(wallet >= 40, "Saturday starts with enough coins")
	c.free()

func one_cup_wallet() -> void:
	var c = saturday_pair()
	plant_keeps(c)
	var before := keeps(c)
	var start: int = c.life.minutes
	c.life.coins = 5
	c.shift.money = 0
	enter_shop(c)
	key(c, KEY_P)
	key(c, KEY_1)
	key(c, KEY_2)
	key(c, KEY_E)
	check(c.life.coins == 0 and c.baristas.ledger.stock == [1, 1, 0], "exactly five buys one latte")
	key(c, KEY_P)
	key(c, KEY_R)
	key(c, KEY_E)
	check(c.baristas.phase == "stock" and c.life.coins == 0, "zero coins cannot restock")
	key(c, KEY_K)
	service(c, 0)
	check(c.baristas.ledger.scores == [2] and c.baristas.ledger.stock == [0, 0, 0], "one cup served")
	check(c.life.minutes == start + 15, "one cup adds 15 minutes")
	key(c, KEY_E)
	tick(c, 95)
	check(c.baristas.phase == "order", "second guest arrives")
	key(c, KEY_2)
	check(c.baristas.phase == "stock" and c.life.coins == 0, "second guest blocked without stock")
	key(c, KEY_K)
	key(c, KEY_K)
	key(c, KEY_E)
	check(c.life.coins == 10 and c.shift.money == 4, "one latte split 10 and 4")
	leave_shop(c)
	same_keeps(c, before, "one cup keeps collections")
	c.free()

	c = sunday_pair()
	c.life.coins = 3
	c.shift.money = 4
	enter_shop(c)
	key(c, KEY_P)
	key(c, KEY_1)
	key(c, KEY_E)
	check(c.life.coins == 0 and c.baristas.ledger.stock == [1, 0, 0], "exactly three buys one americano")
	service(c, 1)
	key(c, KEY_K)
	key(c, KEY_E)
	check(c.life.coins == 7 and c.shift.money == 8, "Sunday one cup split")
	leave_shop(c)
	check(c.cafe_invited(), "one cup Sunday keeps invite")
	c.free()

func buy_then_home() -> void:
	var c = saturday_pair()
	dress(c)
	plant_keeps(c)
	var before := keeps(c)
	var start: int = c.life.minutes
	var wallet: int = c.life.coins
	var other: int = c.shift.money
	enter_shop(c)
	restock(c)
	check(c.life.coins == wallet - 12 and c.baristas.ledger.stock == [2, 2, 1], "bought before any cup")
	check(c.baristas.ledger.scores.is_empty() and c.life.minutes == start, "no cup yet")
	leave_shop(c)
	check(c.life.coins == wallet - 12 and c.shift.money == other, "Bubu wallet unchanged after buy")
	if not go_home(c):
		c.free()
		return
	key(c, KEY_N)
	check(c.cashbook != null and c.cashbook.stock == [2, 2, 1] and not c.slot.allowed(c, false), "home book shows stock")
	key(c, KEY_K)
	key(c, KEY_F2)
	check(c.slot.exists(), "F2 after unused stock")
	c.free()
	c = reload_home()
	var r := Register.new(c.life)
	check(c.life.coins == wallet - 12 and c.shift.money == other, "F3 keeps purchase wallets")
	check(r.stock == [2, 2, 1] and r.scores.is_empty() and c.life.minutes == start, "F3 keeps unused stock and time")
	check(hats_on(c), "F3 keeps outfits")
	same_keeps(c, before, "F3 keeps collections")
	c.free()

func spam_locked() -> void:
	var c = saturday_pair()
	plant_keeps(c)
	var start: int = c.life.minutes
	enter_shop(c)
	restock(c)
	key(c, KEY_E)
	tick(c, 95)
	check(c.baristas.phase == "order", "guest ready")
	key(c, KEY_1)
	tick(c, 45)
	check(c.baristas.phase == "pour" and c.baristas.exact(), "pour window")
	key(c, KEY_E)
	check(c.baristas.phase == "pass" and c.baristas.locked(), "handoff starts")
	for code in [KEY_E, KEY_1, KEY_2, KEY_3, KEY_K, KEY_P, KEY_TAB, KEY_C]:
		key(c, code)
	check(c.baristas.phase == "pass" and c.baristas.ledger.scores.is_empty(), "handoff spam stays locked")
	tick(c, 95)
	check(c.baristas.phase == "art", "handoff finishes once")
	key(c, KEY_1 + c.baristas.wish())
	tick(c, 152)
	check(c.baristas.phase == "serve", "art finishes")
	key(c, KEY_E)
	check(c.baristas.phase == "deliver" and c.baristas.locked(), "deliver starts")
	var minutes: int = c.life.minutes
	for code in [KEY_E, KEY_E, KEY_K, KEY_1, KEY_C, KEY_N]:
		key(c, code)
	check(c.baristas.phase == "deliver" and c.baristas.ledger.scores.size() == 1, "deliver spam stays locked")
	check(c.life.minutes == minutes and minutes == start + 15, "deliver spam does not add time")
	tick(c, 110)
	check(c.baristas.phase == "thanks" and c.baristas.ledger.scores == [2], "one cup after spam")
	leave_shop(c)
	c.free()

func early_close_relocate() -> void:
	var c = saturday_pair()
	dress(c)
	plant_keeps(c)
	var before := keeps(c)
	var start: int = c.life.minutes
	enter_shop(c)
	restock(c)
	service(c, 0)
	key(c, KEY_K)
	check(c.baristas.phase == "close", "early close preview")
	key(c, KEY_E)
	check(c.baristas.phase == "receipt" and c.baristas.ledger.paid == 1, "early close paid")
	leave_shop(c)
	var coins: int = c.life.coins
	var other: int = c.shift.money
	check(venue(c, "sat_go", "mall", 1), "leave street for mall")
	check(venue(c, "mall_exit", "street"), "return from mall")
	check(c.can_open_shop() and hats_on(c), "street again after mall")
	enter_shop(c)
	check(c.baristas.ledger.scores == [2] and c.baristas.ledger.stock == [1, 1, 1], "reopen keeps first cup")
	check(c.life.coins == coins and c.shift.money == other, "reopen does not repay")
	var reopen_at: int = c.life.minutes
	check(reopen_at >= start + 15, "mall trip keeps the first cup time")
	service(c, 1)
	service(c, 2)
	key(c, KEY_E)
	key(c, KEY_E)
	check(c.baristas.ledger.scores == [2, 2, 2], "finish remaining cups")
	check(c.life.minutes == reopen_at + 30, "remaining cups add 30 minutes")
	check(c.baristas.ledger.stock == [0, 0, 0], "all stock used")
	same_keeps(c, before, "relocate keeps collections")
	c.free()

func third_cup_group() -> void:
	var c = saturday_pair()
	dress(c)
	plant_keeps(c)
	var before := keeps(c)
	var start: int = c.life.minutes
	var wallet: int = c.life.coins
	var other: int = c.shift.money
	enter_shop(c)
	restock(c)
	service(c, 0)
	service(c, 1)
	service(c, 2)
	key(c, KEY_E)
	key(c, KEY_E)
	check(c.baristas.phase == "receipt" and c.baristas.ledger.paid == 3, "third cup settled")
	check(c.life.coins == wallet + 13 and c.shift.money == other + 12, "full day split")
	check(c.life.minutes == start + 45 and c.baristas.ledger.stock == [0, 0, 0], "three cups time and stock")
	key(c, KEY_H)
	tick(c, 144)
	check(c.baristas.phase == "group", "group photo after third cup")
	key(c, KEY_K)
	check(c.baristas.phase == "receipt" and c.life.coins == wallet + 13, "photo never reopens till")
	leave_shop(c)
	same_keeps(c, before, "full day keeps collections")
	if not go_home(c):
		c.free()
		return
	key(c, KEY_N)
	check(c.cashbook != null and c.cashbook.totals().profit == 25, "home ledger profit 25")
	key(c, KEY_K)
	key(c, KEY_F2)
	check(c.slot.exists(), "saved full day")
	c.free()

func next_day_carry() -> void:
	var c = saturday_pair()
	dress(c)
	plant_keeps(c)
	var before := keeps(c)
	enter_shop(c)
	key(c, KEY_P)
	key(c, KEY_R)
	key(c, KEY_1)
	c.life.coins = 50
	key(c, KEY_E)
	check(c.baristas.ledger.stock == [3, 2, 1], "bought extra bean")
	var wish_sat: int = -1
	key(c, KEY_E)
	tick(c, 95)
	wish_sat = c.baristas.wish()
	key(c, KEY_K)
	tick(c, 12)
	key(c, KEY_N)
	service(c, 0)
	service(c, 1)
	service(c, 2)
	key(c, KEY_E)
	key(c, KEY_E)
	leave_shop(c)
	var coins: int = c.life.coins
	var other: int = c.shift.money
	if not go_home(c):
		c.free()
		return
	key(c, KEY_F2)
	c.free()
	c = reload_home()
	var r := Register.new(c.life)
	check(r.stock == [1, 0, 0] and r.scores == [2, 2, 2], "Saturday leftover bean saved")
	check(c.life.coins == coins and c.shift.money == other, "F3 keeps split wallets")
	same_keeps(c, before, "overnight keeps collections")
	for id in ["night_bed", "night_tuck", "next", "wake_pair", "sun_yes", "wash", "out", "leave_pair"]:
		act(c, id)
	check(c.life.day == 7 and c.on_date() and c.cafe_invited(), "Sunday after Saturday shop")
	r = Register.new(c.life)
	check(r.stock == [1, 0, 0] and r.need() == [1, 2, 1] and r.visits == [1, 1, 1], "Sunday carries stock")
	check(r.scores.is_empty() and c.shift.money == other, "new day clears scores, keeps Bubu share")
	enter_shop(c)
	check(c.baristas.ledger.guest(0) == 1, "Sunday opening order rotates")
	key(c, KEY_E)
	tick(c, 95)
	check(c.baristas.phase == "order" and c.baristas.guest == 1, "Sunday first guest")
	var wish_sun: int = c.baristas.wish()
	check(wish_sun == (1 + 1 + 1) % 2, "Sunday wish uses visit count")
	check(wish_sat == 1, "Saturday cotton wanted flower")
	check(c.cafe_invited(), "Sunday invite still there")
	same_keeps(c, before, "Sunday shop keeps collections")
	c.free()

func live_album() -> void:
	if not graphical:
		check(true, "headless skips live photos")
		return
	var c = saturday_pair()
	dress(c)
	plant_keeps(c)
	var before := keeps(c)
	c.testing = false
	c.set_process(true)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	enter_shop(c)
	restock(c)
	var shop_shot := await snap_shop(c)
	service(c, 0)
	service(c, 1)
	service(c, 2)
	key(c, KEY_E)
	key(c, KEY_E)
	key(c, KEY_H)
	tick(c, 144)
	check(c.baristas.phase == "group", "live group ready")
	var group_shot := await snap_shop(c)
	key(c, KEY_K)
	leave_shop(c)
	c.testing = true
	c.set_process(false)
	root.size = Vector2i(1120, 630)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	same_keeps(c, before, "live photos keep collections")
	c.free()

	var album = preload("res://scripts/morning/memory/album.gd").new()
	for name in [shop_shot, group_shot]:
		if name != "":
			check(album._valid(name) and album.location(name) == "两颗豆子", "roastery prefix")
			check(Catalogue.location(name).begins_with("两颗豆子"), "roastery frame label")
	c = saturday_pair()
	c.memories.restore(folder)
	open_album(c)
	for name in [shop_shot, group_shot]:
		if name != "":
			check(name in c.memories.names, "album lists " + name)
	key(c, KEY_P)
	c.free()

	if shop_shot != "" and group_shot != "":
		if not FileAccess.file_exists(folder.path_join(RIVER)):
			put_photo(RIVER, Color("7aa0b8"))
		c = night_home()
		act(c, "nest_open")
		check(c.draft != null, "nest opens")
		if c.draft:
			c.request("nest_photos")
			if c.draft.pair == [group_shot, shop_shot]:
				c.request("nest_reverse")
			cycle_pair(c, 1, RIVER)
			cycle_pair(c, 0, shop_shot)
			cycle_pair(c, 1, group_shot)
			check(c.draft.pair == [shop_shot, group_shot], "frame takes shop and group")
			c.request("nest_put_window")
			c.request("nest_review")
			c.request("nest_yes")
			c.request("nest_back")
			check(c.nest.pair == [shop_shot, group_shot], "framed shop and group")
			key(c, KEY_F2)
		c.free()
		c = isolated()
		key(c, KEY_F3)
		tick(c, 4)
		check(c.nest.pair == [shop_shot, group_shot], "F3 keeps roastery frame")
		c.free()

func click_need(c, id: String, why: String) -> bool:
	var ok: bool = await tap(c, id)
	check(ok, why)
	return ok

func click_brew(c, i: int) -> bool:
	if not await click_need(c, "beans_go", "click 开门/下一位"):
		return false
	await wait_frames(c, 95)
	if not wait_shop(c, "order"):
		return false
	if i != c.baristas.guest:
		if not await click_need(c, "beans_" + ["one", "two", "three"][i], "click wrong drink"):
			return false
		check(c.baristas.phase == "order", "wrong drink stays")
	if not await click_need(c, "beans_" + ["one", "two", "three"][c.baristas.guest], "click ordered drink"):
		return false
	for j in 120:
		if c.baristas.exact():
			break
		tick(c, 1)
		await process_frame
	if not await click_need(c, "beans_go", "click 停在这里"):
		return false
	await wait_frames(c, 95)
	if not wait_shop(c, "art"):
		return false
	if not await click_need(c, "beans_one" if c.baristas.wish() == 0 else "beans_two", "click wish art"):
		return false
	await wait_frames(c, 152)
	if not wait_shop(c, "serve"):
		return false
	if not await click_need(c, "beans_go", "click 递杯"):
		return false
	await wait_frames(c, 110)
	return wait_shop(c, "thanks")

func wait_frames(c, n: int) -> void:
	tick(c, n)
	if graphical:
		await process_frame
		await process_frame

func click_route() -> void:
	var c = sunday_pair()
	c.set_process(true)
	root.size = Vector2i(1120, 630)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	await shot(c, "sunday_street_1120")
	if not await click_need(c, "beans_open", "click Sunday 一起开店"):
		c.free()
		return
	await wait_frames(c, 20)
	check(c.baristas != null and c.cafe_invited(), "Sunday click opens shop")
	await shot(c, "sunday_shop_1120")
	if not await click_need(c, "beans_back", "click Sunday 离店"):
		c.free()
		return
	check(not c.baristas and c.cafe_invited(), "Sunday click leaves shop")
	c.free()

	c = saturday_pair()
	dress(c)
	plant_keeps(c)
	c.set_process(true)
	await shot(c, "saturday_street_1120")
	if not await click_need(c, "beans_open", "click Saturday 一起开店"):
		c.free()
		return
	await wait_frames(c, 24)
	await shot(c, "ready_1120")
	if not await click_need(c, "beans_swap", "click 换班"):
		c.free()
		return
	await wait_frames(c, 90)
	check(c.baristas.flipped, "click swap roles")
	if not await click_need(c, "beans_shop", "click 进货"):
		c.free()
		return
	await wait_frames(c, 8)
	await shot(c, "stock_1120")
	if not await click_need(c, "beans_one", "click +豆"):
		c.free()
		return
	if not await click_need(c, "beans_two", "click +奶"):
		c.free()
		return
	if not await click_need(c, "beans_three", "click +草莓"):
		c.free()
		return
	if not await click_need(c, "beans_reset", "click 清空"):
		c.free()
		return
	if not await click_need(c, "beans_fill", "click 补齐今日"):
		c.free()
		return
	if not await click_need(c, "beans_go", "click 付款"):
		c.free()
		return
	check(c.baristas.ledger.stock == [2, 2, 1], "click restock")
	if not await click_need(c, "beans_photo", "click 拍照"):
		c.free()
		return
	if not await click_brew(c, 0):
		c.free()
		return
	await shot(c, "thanks_1120")
	if not await click_need(c, "beans_back", "click 打烊"):
		c.free()
		return
	await wait_frames(c, 8)
	await shot(c, "close_1120")
	if not await click_need(c, "beans_back", "click 继续"):
		c.free()
		return
	check(c.baristas.phase == "thanks", "click resume")
	if not await click_need(c, "beans_back", "click 打烊 again"):
		c.free()
		return
	if not await click_need(c, "beans_go", "click 确认入账"):
		c.free()
		return
	if not await click_need(c, "beans_back", "click 回到街上"):
		c.free()
		return
	check(not c.baristas, "click early close leaves")
	if not await click_need(c, "beans_open", "click reopen"):
		c.free()
		return
	await wait_frames(c, 16)
	if not await click_brew(c, 1):
		c.free()
		return
	if not await click_brew(c, 2):
		c.free()
		return
	if not await click_need(c, "beans_go", "click 一起算账"):
		c.free()
		return
	await wait_frames(c, 8)
	if not await click_need(c, "beans_go", "click 确认入账"):
		c.free()
		return
	await wait_frames(c, 8)
	await shot(c, "receipt_1120")
	if not await click_need(c, "beans_group", "click 全员合影"):
		c.free()
		return
	await wait_frames(c, 144)
	await shot(c, "group_1120")
	if not await click_need(c, "beans_photo", "click 拍下合影"):
		c.free()
		return
	if not await click_need(c, "beans_back", "click 回账单"):
		c.free()
		return
	if not await click_need(c, "beans_back", "click 回街上"):
		c.free()
		return
	check(not c.baristas and hats_on(c), "click route finishes dressed")
	c.request("sat_home")
	tick(c, 4300)
	await shot(c, "home_1120")
	if not await click_need(c, "beans_book", "click 小店账本"):
		c.free()
		return
	await wait_frames(c, 8)
	await shot(c, "book_1120")
	if not await click_need(c, "beans_back", "click 收好账本"):
		c.free()
		return
	check(c.cashbook == null and c.life.place == "night", "click closes home book")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("roastery-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	sunday_invite()
	saturday_dressed()
	stock_cap()
	one_cup_wallet()
	buy_then_home()
	spam_locked()
	early_close_relocate()
	third_cup_group()
	next_day_carry()
	await live_album()
	if graphical:
		await click_route()

	print("ROASTERY WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
