extends SceneTree
## Extra 07 doors, phone, wardrobe, original invites and mall. Does not replace 74/88.
const Game = preload("res://scripts/bear3d_lab/phase7.gd")
const SCENE = preload("res://bear3d_phase7.tscn")
const Doors = preload("res://scripts/bear3d_lab/hybrid/doors.gd")
const PhoneLogic = preload("res://scripts/phone.gd")
const Social = preload("res://scripts/colleagues.gd")
var c: Game
var s: Game.District
var checks := 0
var failures := 0
var folder := ""
var scratch := ""

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func key(k: Key) -> void:
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = k
	c._input(e)

func settle() -> void:
	for i in 450:
		if c.timer <= 0 and c.room_dest.x < 0:
			return
		c._process(0.08)
	check(false, "stuck action " + c.room_action)

func act(id: String) -> void:
	c.request(id)
	settle()
	check(s.life.day() + 1 == c.life.day and s.life.time_text() == c.life.clock(), "shared time " + id)

func step(seconds: float) -> void:
	for i in roundi(seconds * 10):
		c._process(0.1)

func shot(label: String, size := Vector2i(1280, 720)) -> void:
	if folder.is_empty():
		return
	if DisplayServer.get_name() != "headless":
		root.size = size
		DisplayServer.window_set_size(size)
	if not c.outdoors and c.fade > 0:
		step(0.3)
	if c.outdoors and s.hud.visible:
		s.hud.refresh(s)
		for child in s.hud.root.get_children():
			if child is Panel:
				check(s.get_viewport().get_visible_rect().encloses(child.get_global_rect()), "HUD " + label)
	c.queue_redraw()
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
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
	for b in c.buttons:
		if b.id != id:
			continue
		var e := InputEventMouseButton.new()
		e.position = b.rect.get_center()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		c._input(e)
		return
	check(false, "no button " + id + " in " + c.life.place)

func walk_to(spot: Vector3, budget := 24.0) -> void:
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

func launch() -> void:
	c = SCENE.instantiate()
	c.testing = true
	c.checkpoint.directory = scratch
	root.add_child(c)
	c.set_process(false)
	s = c.district

func close_game() -> void:
	await process_frame
	c.queue_free()
	for i in 3:
		await process_frame

func morning() -> void:
	key(KEY_E)
	settle()
	act("wash")
	act("breakfast")

func doors_and_phone() -> void:
	var dress = c.get_node_or_null("District/TownDressing")
	check(dress != null, "town dressing")
	check(s.world.get_node_or_null("MallBlock") != null and s.world.get_node_or_null("ClothBlock") != null, "shop fronts")
	check(dress.find_children("*", "OmniLight3D", true, false).is_empty(), "no extra lights")
	key(KEY_P)
	key(KEY_5)
	check(s.yier.slot_on("Top") and s.bubu.slot_on("Top") and s.bubu.stars_on, "default couple look")
	c.phone.command(c, "wear_4")
	check(s.yier.slot_on("Top") and s.bubu.slot_on("Top") and not s.bubu.stars_on, "daily clears stars")
	c.phone.command(c, "wear_4")
	check(s.yier.slot_on("Top") and s.bubu.slot_on("Top") and s.bubu.stars_on, "couple set")
	var bubu_pack: bool = s.bubu.slot_on("Pack")
	key(KEY_1)
	check(s.bubu.slot_on("Pack") == bubu_pack, "yier top leaves bubu pack")
	key(KEY_5)
	check(s.yier.slot_on("Top") and s.bubu.slot_on("Top") and s.bubu.stars_on, "couple again")
	await shot("closet_couple")
	key(KEY_ESCAPE)
	key(KEY_3)
	key(KEY_O)
	check(s.selected_order().id == "nut_02", "preview nut")
	key(KEY_2)
	check(s.life.bubu.order_id == "nut_02", "accept previewed")
	key(KEY_O)
	check(s.selected_order().id == "bento_03" and s.life.bubu.order_id == "nut_02", "preview not in transit")
	await shot("plans")
	key(KEY_P)
	act("out")
	check(c.outdoors and Doors.nearby(s.day_state) == "", "no shop at home door")
	key(KEY_M)
	check(c.phone.page == "map", "street map")
	await shot("map_marks")
	key(KEY_P)
	var home_feet: Vector3 = s.life.yier.pos
	walk_to(Doors.SPOTS.cloth)
	check(Doors.nearby(s.day_state) == "cloth", "cloth curb")
	await shot("cloth_door")
	var cloth_feet: Vector3 = s.life.yier.pos
	var parked: Vector3 = s.drive.center
	key(KEY_E)
	check(c.life.place == "store" and c.store.kind == "cloth" and not c.outdoors, "cloth portal")
	await shot("cloth")
	key(KEY_F2)
	await tap_ui("shop_exit")
	settle()
	check(c.outdoors and s.life.yier.pos == cloth_feet and s.drive.center == parked, "cloth restores feet and bike")
	key(KEY_F3)
	check(c.life.place == "store" and c.store.kind == "cloth", "cloth reload")
	act("shop_exit")
	walk_to(Doors.SPOTS.mall)
	check(Doors.nearby(s.day_state) == "mall", "mall curb")
	await shot("mall_door")
	var mall_feet: Vector3 = s.life.yier.pos
	key(KEY_E)
	check(c.life.place == "mall" and not c.outdoors, "mall portal")
	await shot("mall")
	key(KEY_M)
	check(c.life.panel == "directory" and c.phone.page == "", "mall M is directory")
	if c.life.panel == "directory":
		key(KEY_ESCAPE)
	key(KEY_F2)
	c.request("visit_cloth")
	settle()
	check(c.life.place == "store" and c.life.flags.has("mall_floor"), "mall shop")
	await shot("mall_cloth")
	key(KEY_F2)
	key(KEY_F3)
	check(c.life.place == "store" and c.store.kind == "cloth" and c.life.flags.has("mall_floor"), "store reload")
	act("shop_exit")
	check(c.life.place == "mall", "back to hall")
	c.request("mall_exit")
	settle()
	check(c.outdoors and s.life.yier.pos == mall_feet and s.drive.center == parked, "mall exit keeps bike")
	check(s.yier.slot_on("Top") and s.bubu.slot_on("Top"), "tops after shops")
	walk_to(home_feet, 28.0)

func ride_and_weekend() -> void:
	if not s.life.together:
		key(KEY_G)
	key(KEY_F)
	if s.riders == null:
		walk_to(s.drive.center, 8.0)
		key(KEY_F)
	check(s.riders != null, "board for shop")
	if s.riders:
		key(KEY_P)
		key(KEY_5)
		key(KEY_5)
		check(s.riders != null and s.bubu.stars_on, "ride blocks wardrobe")
		key(KEY_P)
		key(KEY_F2)
		check(s.riders != null, "ride blocks save")
		for i in 28:
			s.ride_step(1, 0, false, 0.1)
		for i in 12:
			s.ride_step(0, 0, true, 0.1)
		s.day_state.to_room(c.life)
		key(KEY_F)
		check(not s.riders, "parked")
		await shot("parked")
		var bike: Vector3 = s.drive.center
		walk_to(Doors.SPOTS.mall, 16.0)
		key(KEY_E)
		check(c.life.place == "mall", "shop after ride")
		c.request("mall_exit")
		settle()
		check(c.outdoors and s.drive.center == bike, "find bike after mall")
		await shot("bike_after")
	c.interact("reset")
	c.life.day = 6
	c.life.minutes = 450
	c.life.start_weekend()
	c.new_pair()
	act("wake")
	act("wash")
	act("out")
	check(c.portal() == "home" and c.life.weekend(), "weekend street")
	walk_to(Doors.SPOTS.mall, 28.0)
	key(KEY_E)
	check(c.life.place == "mall", "weekend mall")
	await shot("weekend_mall")
	c.request("mall_exit")
	settle()

func invites() -> void:
	c.interact("reset")
	c.life.bonds["4"] = 32
	c.life.bonds["0"] = 28
	morning()
	act("out")
	key(KEY_1)
	for i in 220:
		if s.life.at_place(s.life.yier, "office"):
			break
		c._process(0.1)
	key(KEY_E)
	check(c.life.place == "lobby", "office for invites")
	act("lift")
	act("work")
	c.request("pal0")
	await process_frame
	c.queue_redraw()
	key(KEY_3)
	for i in 220:
		if c.pending == "invite" or c.life.flags.has("lunch"):
			break
		c._process(0.08)
	settle()
	check(c.life.flags.has("lunch") and c.life.flags.get("lunch_pal") == 0 and Social.score(c.life, 0) == 43, "colleague lunch path")
	await shot("colleague")
	c.life.day = 5
	c.life.work = 3
	c.life.flags.paid = true
	c.life.panel = ""
	c.pending = ""
	c.life.phone = {}
	check(PhoneLogic.deliver(c.life) and int(c.life.phone.contact) == PhoneLogic.LIN_MO, "friday invite")
	key(KEY_P)
	key(KEY_1)
	key(KEY_1)
	check(c.life.phone.get("reply", "") == "accept" or c.phone.page == "chat", "friday reply surface")
	if PhoneLogic.can_reply(c.life):
		key(KEY_1)
	check(c.life.phone.get("reply", "") == "accept" or c.life.phone.get("status", "") == "accepted", "friday accepted")
	await shot("friday")
	key(KEY_P)

func hud_resolutions() -> void:
	if not c.outdoors:
		key(KEY_TAB)
	await shot("hud_1280", Vector2i(1280, 720))
	await shot("hud_1120", Vector2i(1120, 630))

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name() != "headless":
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	scratch = OS.get_temp_dir().path_join("bear7w-" + str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	launch()
	await process_frame
	await process_frame
	morning()
	await doors_and_phone()
	await ride_and_weekend()
	await invites()
	await hud_resolutions()
	await close_game()
	DirAccess.remove_absolute(scratch.path_join("bear_commute_3d_v1.bin"))
	DirAccess.remove_absolute(scratch)
	await process_frame
	print("BEAR_PHASE7_WRAP ", "PASS" if failures == 0 else "FAIL", " / ", checks, " checks")
	quit(0 if failures == 0 else 1)
