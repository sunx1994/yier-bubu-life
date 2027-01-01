extends "res://tests/morning_together.gd"
## AE.1 / AE.2 wrap checks. Isolated profiles, album and stills only.
## Headless by default. Windowed clicks stay outside the project.

const Catalog = preload("res://scripts/shop_catalog.gd")
const SHOP_PLACES := {"bakery": "烘焙坊", "cafe": "松果咖啡", "snackbar": "小吃店", "restaurant": "街角餐厅"}

var player_marks := {}

func player_files() -> Array:
	var root := OS.get_user_data_dir()
	return [
		root.path_join("bear_pair_day_v1.bin"),
		root.path_join("bear_day_v1.cfg"),
		root.path_join("morning/river")
	]

func mark_player() -> void:
	player_marks.clear()
	for path_name in player_files():
		if FileAccess.file_exists(path_name):
			player_marks[path_name] = [FileAccess.get_modified_time(path_name), FileAccess.open(path_name, FileAccess.READ).get_length()]
		elif DirAccess.dir_exists_absolute(path_name):
			player_marks[path_name] = ["dir", DirAccess.get_files_at(path_name).size()]
		else:
			player_marks[path_name] = ["missing"]

func player_untouched() -> void:
	for path_name in player_files():
		var now
		if FileAccess.file_exists(path_name):
			now = [FileAccess.get_modified_time(path_name), FileAccess.open(path_name, FileAccess.READ).get_length()]
		elif DirAccess.dir_exists_absolute(path_name):
			now = ["dir", DirAccess.get_files_at(path_name).size()]
		else:
			now = ["missing"]
		check(now == player_marks.get(path_name), "player data untouched " + path_name.get_file())

func boot():
	var c = isolated()
	c.start_profiles()
	if c.save_page == "welcome":
		key(c, KEY_E)
		tick(c, 4)
	return c

func wallets(c) -> Vector2i:
	return Vector2i(c.life.coins, c.shift.money)

func hunger(c) -> Vector2i:
	return Vector2i(c.life.needs[0], c.breakfast.needs[0])

func photo_lit(path_name: String) -> bool:
	var image := Image.new()
	if image.load(path_name) != OK:
		return false
	if image.get_size() != Vector2i(1280, 720):
		return false
	return image.get_pixel(640, 360).v > .12

func live_name(prefix: String, skip := "") -> String:
	var found := ""
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(prefix) and file.ends_with(".png") and file != skip:
			found = file
	return found

func wait_bill(c) -> bool:
	for i in 720:
		if c.life.panel == "duo_bill":
			return true
		tick(c, 1)
	check(false, "bill timeout " + str([c.life.place, c.life.panel, c.store.kind, c.note]))
	return false

func wait_table(c) -> bool:
	for i in 3000:
		if c.life.panel == "duo_table":
			return true
		tick(c, 1)
	check(false, "table timeout " + str([c.room_pos, c.store.pal.feet, c.animation, c.life.panel, c.note]))
	return false

func open_bill(c, slot := 1) -> bool:
	act(c, "rack" + str(slot))
	act(c, "cash")
	tick(c, 480)
	return wait_bill(c)

func pay_and_sit(c, shop: String) -> bool:
	key(c, KEY_E)
	tick(c, 380)
	check(c.life.flags.has("paid_" + shop), shop + " paid")
	c.request("shop_exit")
	check(c.life.place == "store" and c.life.flags.has("paid_" + shop), shop + " cannot leave before sitting")
	c.request("seat")
	if not wait_table(c):
		return false
	check(c.store.pal.feet.distance_to(c.store.seat_peer()) < .17, shop + " both seated")
	return true

func leave_table(c) -> void:
	key(c, KEY_E)
	tick(c, 8)
	check(c.life.panel == "" and c.life.place == "store", "leave table stays in shop")

func due_of(fee0: int, fee1: int, payer: int) -> Vector2i:
	if payer == 0:
		return Vector2i(fee0 + fee1, 0)
	if payer == 1:
		return Vector2i(fee0, fee1)
	return Vector2i(0, fee0 + fee1)

func solo_office_expanded() -> void:
	path = folder.path_join("solo-office.bin")
	var c = boot()
	key(c, KEY_E)
	tick(c, 390)
	check(c.breakfast.active, "solo E wakes")
	act(c, "wash")
	key(c, KEY_F6)
	tick(c, 4)
	check(c.life.souvenirs.get("terrace") == true and c.flat.expanded, "expand house before leaving")
	for id in ["out", "leave_alone", "guide", "lift", "work"]:
		act(c, id)
	tick(c, 900)
	check(c.life.place == "office" and c.life.work == 1 and not c.shift.active, "old solo office")
	var before = c.slot.snapshot(c)
	check(before.v == 3 and c.slot.write(c), "write old solo office save")
	c.free()

	c = boot()
	check(c.slot.read_into(c) and c.life.place == "office" and c.life.souvenirs.get("terrace") == true, "reload solo office expanded")
	var desk: Vector2 = c.room_pos
	key(c, KEY_TAB)
	check(c.alone() and c.flat.expanded, "Tab visits expanded house")
	key(c, KEY_1)
	tick(c, 850)
	check(c.life.flags.get("bubu_ate") == true, "Bubu breakfast in expanded house")
	key(c, KEY_TAB)
	check(c.room_pos == desk and c.life.work == 1 and not c.alone() and c.life.souvenirs.get("terrace") == true, "Tab returns to same desk")
	c.free()

func commute_and_blocks() -> void:
	path = folder.path_join("commute.bin")
	var c = boot()
	for id in ["wake", "wash", "out", "leave_alone"]:
		act(c, id)
	check(c.life.place == "street" and c.can_visit(), "street can visit Bubu")
	key(c, KEY_P)
	check(c.phone.page != "", "phone opens on commute")
	key(c, KEY_TAB)
	check(not c.alone() and c.phone.page != "", "phone blocks Tab")
	key(c, KEY_P)
	check(c.phone.page == "", "phone closes")
	key(c, KEY_ESCAPE)
	check(c.paused, "pause on commute")
	key(c, KEY_TAB)
	check(not c.alone() and c.paused, "pause blocks Tab")
	key(c, KEY_ESCAPE)
	check(not c.paused, "resume commute")
	key(c, KEY_TAB)
	check(c.alone() and c.life.place == "street", "Tab during early commute")
	check(c.slot.write(c) and c.slot.read_into(c) and c.alone(), "reload Bubu before work")
	key(c, KEY_TAB)
	check(not c.alone() and c.life.place == "street", "return to Yier commute")
	act(c, "guide")
	act(c, "lift")
	tick(c, 40)
	check(c.life.place == "office", "arrive office after commute Tab")
	c.free()

func meet_then_order() -> void:
	path = folder.path_join("meet-order.bin")
	var c = boot()
	key(c, KEY_E)
	tick(c, 390)
	for id in ["wash", "out", "leave_alone", "guide", "lift", "work"]:
		act(c, id)
	tick(c, 900)
	check(c.life.place == "office" and not c.shift.active, "office after first task")
	key(c, KEY_P)
	check(c.phone.page != "", "office phone")
	key(c, KEY_TAB)
	check(not c.alone() and c.phone.page != "", "office phone blocks Tab")
	key(c, KEY_P)
	key(c, KEY_ESCAPE)
	check(c.paused, "office pause")
	key(c, KEY_TAB)
	check(not c.alone() and c.paused, "office pause blocks Tab")
	key(c, KEY_E)
	check(not c.paused, "office resume")
	key(c, KEY_TAB)
	check(c.alone(), "visit Bubu after work tick")
	key(c, KEY_P)
	check(c.solo_chat, "meet chat opens")
	key(c, KEY_E)
	check(c.life.flags.get("solo_meet") == true and not c.solo_chat, "book after-work meet")
	key(c, KEY_E)
	tick(c, 550)
	check(c.shift.brown and c.shift.meet == "booked", "leave home after meet")
	c.request("pair_order")
	check(c.shift.order == "pickup", "order after booked meet")
	key(c, KEY_TAB)
	check(c.shift.order == "pickup" and not c.shift.brown and c.life.place == "office", "order kept after Tab")
	check(c.slot.write(c), "save booked order")
	c.free()
	c = boot()
	check(c.slot.read_into(c) and c.shift.order == "pickup" and c.shift.meet == "booked", "reload keeps meet and order")
	c.free()

func evening_meet() -> void:
	path = folder.path_join("evening.bin")
	var c = boot()
	for id in ["wake_pair", "wash", "out", "leave_pair", "guide", "lift", "pair_switch", "pair_order", "pair_pick", "pair_drop", "pair_meet", "pair_switch", "work", "meeting", "lunch", "work", "director", "team", "work", "leave"]:
		act(c, id)
	check(c.shift.meet == "met" and c.life.place == "street" and c.life.flags.has("off"), "meet after work")
	var before := wallets(c)
	var clock: int = c.life.minutes
	var fed := hunger(c)
	c.store.enter_store(c, "bakery")
	tick(c, 35)
	check(c.store.paired(c), "bakery paired after meet")
	if not open_bill(c, 1):
		c.free()
		return
	var fee: int = c.store.dinner.price(c, 1)
	key(c, KEY_P)
	key(c, KEY_P)
	check(c.store.dinner.split(c) == Vector2i(0, fee), "Bubu treats after meet")
	if c.shift.money < fee:
		c.shift.money = fee
		before.y = fee
	key(c, KEY_E)
	tick(c, 380)
	check(wallets(c) == Vector2i(before.x, before.y - fee), "only Bubu pays bakery")
	c.request("seat")
	if wait_table(c):
		check(c.store.dinner.single and c.store.dinner.shared, "single croissant shared")
		key(c, KEY_F)
		leave_table(c)
		check(hunger(c).x > fed.x and hunger(c).y > fed.y, "both fuller after bakery")
		check(c.life.minutes > clock, "bakery advances clock")
	c.store.leave(c)
	check(c.life.place == "street", "leave bakery to street")
	key(c, KEY_F2)
	check(c.slot.last_ok, "save after evening bakery")
	var saved_wallets := wallets(c)
	var saved_clock: int = c.life.minutes
	var saved_fed := hunger(c)
	c.free()
	c = boot()
	key(c, KEY_F3)
	tick(c, 4)
	check(c.life.place == "street" and wallets(c) == saved_wallets and c.life.minutes == saved_clock and hunger(c) == saved_fed, "reload street wallets time hunger")
	c.free()

func shop_once(c, shop: String, first_payer: int, second_payer: int) -> void:
	c.store.enter_store(c, shop)
	tick(c, 35)
	check(c.life.place == "store" and c.store.kind == shop and c.store.paired(c), shop + " paired entry")
	c.life.needs[0] = 40
	c.breakfast.needs[0] = 40
	var start_wallets := wallets(c)
	var start_clock: int = c.life.minutes
	var start_fed := hunger(c)

	if not open_bill(c, 1):
		return
	key(c, KEY_ESCAPE)
	tick(c, 4)
	check(c.life.panel == "" and wallets(c) == start_wallets, shop + " cancel keeps wallets")

	if not open_bill(c, 1):
		return
	var fee1: int = c.store.dinner.price(c, 1)
	c.life.coins = 0
	c.shift.money = 0
	key(c, KEY_E)
	check(c.life.panel == "duo_bill" and wallets(c) == Vector2i(0, 0), shop + " refuse empty Yier wallet")
	key(c, KEY_P)
	key(c, KEY_P)
	key(c, KEY_E)
	check(c.life.panel == "duo_bill" and wallets(c) == Vector2i(0, 0), shop + " refuse empty Bubu wallet")
	c.life.coins = start_wallets.x
	c.shift.money = start_wallets.y
	key(c, KEY_ESCAPE)
	tick(c, 4)

	if not open_bill(c, 1):
		return
	key(c, KEY_2)
	key(c, KEY_2)
	check(c.store.dinner.orders[1].count(1) == 2, shop + " same item twice")
	key(c, KEY_BACKSPACE)
	check(c.store.dinner.orders[1].count(1) == 1, shop + " undo last copy")
	key(c, KEY_TAB)
	check(c.store.dinner.owner == 0, shop + " Tab switches eater")
	key(c, KEY_TAB)
	var fee2: int = c.store.dinner.price(c, 2)
	for payer in 3:
		if c.store.dinner.payer != payer:
			key(c, KEY_P)
		check(c.store.dinner.payer == payer and c.store.dinner.split(c) == due_of(fee1, fee1, payer), shop + " payer " + str(payer))
	while c.store.dinner.payer != first_payer:
		key(c, KEY_P)
	key(c, KEY_BACKSPACE)
	check(c.store.dinner.orders[1].is_empty() and c.store.dinner.split(c) == due_of(fee1, 0, first_payer), shop + " single portion bill")
	var due: Vector2i = c.store.dinner.split(c)
	if not pay_and_sit(c, shop):
		return
	check(wallets(c) == start_wallets - due, shop + " first charge")
	check(c.store.dinner.single and c.store.dinner.shared, shop + " single share")
	key(c, KEY_F)
	key(c, KEY_T)
	check(hunger(c).x > start_fed.x and hunger(c).y > start_fed.y, shop + " both ate shared portion")
	check(c.life.minutes > start_clock, shop + " meal advances clock")
	leave_table(c)

	var mid_wallets := wallets(c)
	var mid_fed := hunger(c)
	if not open_bill(c, 2):
		return
	key(c, KEY_2)
	while c.store.dinner.payer != second_payer:
		key(c, KEY_P)
	var second_due := due_of(fee2, fee1, second_payer)
	check(c.store.dinner.split(c) == second_due, shop + " repurchase split")
	if not pay_and_sit(c, shop):
		return
	check(wallets(c) == mid_wallets - second_due, shop + " repurchase charge")
	check(not c.store.dinner.single, shop + " two portions")
	leave_table(c)
	check(hunger(c).x >= mid_fed.x and hunger(c).y >= mid_fed.y, shop + " repurchase keeps or raises hunger")

	c.store.leave(c)
	check(c.life.place == "street", shop + " back to street")
	var street_wallets := wallets(c)
	var street_clock: int = c.life.minutes
	var street_fed := hunger(c)
	check(c.slot.write(c), shop + " street save")
	c.life.coins = 1
	c.shift.money = 1
	c.life.minutes = 1
	check(c.slot.read_into(c), shop + " street reload")
	check(c.life.place == "street" and wallets(c) == street_wallets and c.life.minutes == street_clock and hunger(c) == street_fed, shop + " reload wallets time hunger")

func four_shops() -> void:
	path = folder.path_join("shops.bin")
	var c = boot()
	for id in ["sat_start", "wash", "out", "leave_pair"]:
		act(c, id)
	c.life.coins = 240
	c.shift.money = 160
	check(c.on_date() and c.life.day == 6, "Saturday pair for shops")
	shop_once(c, "bakery", 0, 2)
	shop_once(c, "cafe", 1, 0)
	shop_once(c, "snackbar", 2, 1)
	shop_once(c, "restaurant", 1, 2)
	c.free()

func sunday_invite() -> void:
	path = folder.path_join("sunday.bin")
	var c = boot()
	act(c, "sun_start")
	check(c.life.day == 7 and c.inviting == "ask", "Sunday invitation")
	c.request("sun_yes")
	for id in ["wash", "out", "leave_pair"]:
		act(c, id)
	check(c.cafe_invited() and c.on_date() and c.life.place == "street", "Sunday pair after invite")
	c.store.enter_store(c, "cafe")
	tick(c, 35)
	check(c.store.kind == "cafe" and c.on_date(), "Sunday cafe still opens")
	c.free()

func colleague_trip() -> void:
	path = folder.path_join("colleague.bin")
	var c = boot()
	for id in ["wake", "wash", "out", "leave_alone", "guide", "lift", "work", "meeting", "lunch", "work", "director", "team", "work", "leave"]:
		act(c, id)
	check(c.life.place == "street" and c.life.flags.has("off") and not c.breakfast.accompanied, "solo after work")
	c.life.bonds["0"] = 30
	key(c, KEY_C)
	check(c.life.panel == "outing", "colleague outing panel")
	c.request("invite_0")
	tick(c, 8)
	check(c.store.pal.who(c.life) == 0 and c.life.flags.get("partner") == 0, "colleague accompanies")
	key(c, KEY_TAB)
	check(not c.alone(), "colleague blocks Tab to Bubu")
	c.free()

func classic_2d() -> void:
	var classic = load("res://main.tscn").instantiate()
	classic.testing = true
	classic.save_path = folder.path_join("classic.cfg")
	root.add_child(classic)
	classic.set_process(false)
	key(classic, KEY_E)
	tick(classic, 185)
	check(classic.life.place == "home" and not classic.has_method("alone"), "classic 2D has no Bubu visit")
	classic.life.place = "street"
	classic.life.flags.off = true
	classic.sync_camera()
	key(classic, KEY_TAB)
	tick(classic, 4)
	check(classic.life.place == "street", "classic Tab stays on street")
	classic.free()

func shop_album_and_frame(names: Array) -> void:
	var album = preload("res://scripts/morning/memory/album.gd").new()
	put_photo(RIVER, Color("7aa0b8"))
	for name in names:
		check(album._valid(name) and album.location(name) == SHOP_PLACES.get(name.get_slice("-", 0), ""), "album place " + name)
		check(Catalogue.location(name).begins_with(SHOP_PLACES.get(name.get_slice("-", 0), "")), "frame label " + name)
		if not FileAccess.file_exists(folder.path_join(name)):
			put_photo(name, Color("e0a15a"))
	path = folder.path_join("album.bin")
	var c = boot()
	for id in ["sat_start", "wash", "out", "leave_pair"]:
		act(c, id)
	act(c, "sat_home")
	tick(c, 200)
	check(c.life.place == "night", "home for album")
	c.memories.restore(folder)
	key(c, KEY_P)
	c.request("phone_album")
	tick(c, 8)
	check(RIVER in c.memories.names, "album keeps old river photo")
	for name in names:
		check(name in c.memories.names, "album lists " + name)
		for i in 16:
			if c.memories.current() == name:
				break
			c.request("album_next")
		check(c.memories.current() == name, "album shows " + name)
		c.request("album_star")
		check(c.memories.stars.has(name), "collect " + name)
	key(c, KEY_P)
	act(c, "nest_open")
	check(c.draft != null, "frame opens")
	if c.draft and names.size() >= 2:
		c.request("nest_photos")
		cycle_pair(c, 0, names[0])
		cycle_pair(c, 1, names[1])
		if c.draft.pair == [names[1], names[0]]:
			c.request("nest_reverse")
		check(c.draft.pair == [names[0], names[1]], "frame takes two shop photos")
		c.request("nest_put_window")
		c.request("nest_review")
		c.request("nest_yes")
		c.request("nest_back")
		check(c.life.souvenirs.get("nest", {}).get("pair", []) == [names[0], names[1]], "double frame saved")
	c.free()

func set_window(size: Vector2i) -> void:
	root.size = size
	DisplayServer.window_set_size(size)

func buttons_apart(c, ids: Array, why: String) -> void:
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var rects: Array = []
	for id in ids:
		var at := button_center(c, id)
		check(at.is_finite(), why + " has " + id)
		for b in c.buttons:
			if b.id == id:
				rects.append(b.rect)
				check(b.rect.position.x >= 0 and b.rect.end.x <= 1280 and b.rect.position.y >= 0 and b.rect.end.y <= 720, why + " " + id + " on canvas")
	for i in rects.size():
		for j in range(i + 1, rects.size()):
			check(not rects[i].intersects(rects[j]), why + " buttons stay apart")

func click_need(c, id: String, why: String) -> bool:
	var ok: bool = await tap(c, id)
	check(ok, why)
	return ok

func click_office(size: Vector2i) -> void:
	if not graphical:
		return
	set_window(size)
	path = folder.path_join("click-office-%dx%d.bin" % [size.x, size.y])
	var c = boot()
	c.set_process(true)
	key(c, KEY_E)
	tick(c, 390)
	for id in ["wash", "out", "leave_alone", "guide", "lift", "work"]:
		act(c, id)
	tick(c, 900)
	await buttons_apart(c, ["solo_tab"], "office " + str(size))
	if await click_need(c, "solo_tab", "click Tab to Bubu"):
		check(c.alone(), "click visits Bubu")
		await buttons_apart(c, ["solo_tab", "solo_meal", "solo_meet", "solo_out", "pause"], "home " + str(size))
		await click_need(c, "solo_meet", "click meet")
		check(c.solo_chat, "click opens meet chat")
		await click_need(c, "solo_out", "click book meet")
		check(c.life.flags.get("solo_meet") == true, "click books meet")
		await click_need(c, "solo_out", "click leave home")
		tick(c, 550)
		check(c.shift.brown and c.shift.meet == "booked", "click dispatch after meet")
		key(c, KEY_TAB)
		check(not c.shift.brown, "keyboard Tab back to office")
	c.free()

func click_shop(size: Vector2i) -> String:
	if not graphical:
		return ""
	set_window(size)
	path = folder.path_join("click-shop-%dx%d.bin" % [size.x, size.y])
	var c = boot()
	c.set_process(true)
	for id in ["sat_start", "wash", "out", "leave_pair"]:
		act(c, id)
	c.life.coins = 80
	c.shift.money = 40
	c.store.enter_store(c, "bakery")
	tick(c, 40)
	act(c, "rack1")
	act(c, "cash")
	tick(c, 480)
	if not wait_bill(c):
		c.free()
		return ""
	await buttons_apart(c, ["duo_add0", "duo_add1", "duo_add2", "duo_pay0", "duo_pay1", "duo_pay2", "duo_back", "duo_less", "duo_go"], "bill " + str(size))
	await click_need(c, "duo_add1", "click add croissant")
	await click_need(c, "duo_less", "click undo")
	await click_need(c, "duo_pay1", "click split")
	check(c.store.dinner.payer == 1, "click sets split")
	await click_need(c, "duo_back", "click cancel bill")
	check(c.life.panel == "" and c.life.coins == 80, "click cancel keeps coins")
	act(c, "cash")
	tick(c, 480)
	if not wait_bill(c):
		c.free()
		return ""
	key(c, KEY_2)
	key(c, KEY_P)
	key(c, KEY_E)
	tick(c, 380)
	c.request("seat")
	if not wait_table(c):
		c.free()
		return ""
	await buttons_apart(c, ["duo_share", "duo_talk", "duo_snap", "duo_go"], "table " + str(size))
	await click_need(c, "duo_share", "click share")
	await click_need(c, "duo_talk", "click talk")
	c.testing = false
	var before := live_name("bakery-")
	await click_need(c, "duo_snap", "click snap")
	var photo := ""
	for i in 90:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		photo = live_name("bakery-", before)
		if photo != "":
			break
	check(photo != "", "live bakery photo")
	if photo != "":
		check(photo_lit(folder.path_join(photo)), "bakery photo is lit")
	await click_need(c, "duo_go", "click leave table")
	c.store.leave(c)
	c.free()
	return photo

func live_keyboard_photo() -> String:
	if not graphical:
		return ""
	set_window(Vector2i(1280, 720))
	path = folder.path_join("photo-cafe.bin")
	var c = boot()
	for id in ["sat_start", "wash", "out", "leave_pair"]:
		act(c, id)
	c.life.coins = 80
	c.shift.money = 40
	c.store.enter_store(c, "cafe")
	tick(c, 35)
	if not open_bill(c, 0):
		c.free()
		return ""
	key(c, KEY_E)
	tick(c, 380)
	c.request("seat")
	if not wait_table(c):
		c.free()
		return ""
	c.testing = false
	c.set_process(true)
	key(c, KEY_F)
	key(c, KEY_C)
	var photo := ""
	for i in 90:
		tick(c, 1)
		await process_frame
		await RenderingServer.frame_post_draw
		photo = live_name("cafe-")
		if photo != "":
			break
	check(photo != "", "keyboard cafe photo")
	if photo != "":
		check(photo_lit(folder.path_join(photo)), "cafe photo is lit")
	leave_table(c)
	c.store.leave(c)
	c.free()
	return photo

func run() -> void:
	mark_player()
	folder = OS.get_temp_dir().path_join("together-wrap-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	shots = folder.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	graphical = DisplayServer.get_name() != "headless"

	solo_office_expanded()
	commute_and_blocks()
	meet_then_order()
	evening_meet()
	four_shops()
	sunday_invite()
	colleague_trip()
	classic_2d()
	var photos: Array = []
	if graphical:
		await click_office(Vector2i(1120, 630))
		await click_office(Vector2i(1280, 720))
		var bakery_1120: String = await click_shop(Vector2i(1120, 630))
		var bakery_1280: String = await click_shop(Vector2i(1280, 720))
		var cafe: String = await live_keyboard_photo()
		for name in [bakery_1120, bakery_1280, cafe]:
			if name != "":
				photos.append(name)
	if photos.is_empty():
		photos = [
			"bakery-2026-12-31T17-00-00-1-d6-m600.png",
			"cafe-2026-12-31T17-10-00-2-d6-m640.png"
		]
	shop_album_and_frame(photos)
	player_untouched()

	print("TOGETHER WRAP ", checks, " checks, ", failures, " failures.")
	print("TEMP ", folder)
	print("SHOTS ", shots)
	quit(1 if failures else 0)
