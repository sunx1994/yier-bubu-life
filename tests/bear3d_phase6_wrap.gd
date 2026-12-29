extends SceneTree
## Extra 06 content, dressing and order-id restore. Does not replace 75/111.
const Scene = preload("res://bear3d_phase6.tscn")
const Life = preload("res://scripts/bear3d_lab/life/day.gd")
var p
var count := 0
var failures := 0
var output := ""
var temp: String

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, msg: String) -> void:
	count += 1
	if not ok:
		failures += 1
		push_error("FAIL " + msg)

func key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	p._unhandled_input(e)

func frames(n := 3) -> void:
	for i in n:
		await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw

func capture(label: String, size := Vector2i(1280, 720)) -> void:
	var l: Life = p.life
	print("DAY6W ", label, " ", l.day() + 1, " ", l.time_text(), " lead=", l.lead_id, " yier=", l.yier.activity, " bubu=", l.bubu.activity, " order=", l.bubu.order_id)
	if output.is_empty():
		return
	root.size = size
	DisplayServer.window_set_size(size)
	p.hud.refresh(p)
	await frames(4)
	var px := root.get_texture().get_image().get_size()
	check(px == size, "size " + label)
	for child in p.hud.root.get_children():
		if child is Panel:
			check(p.get_viewport().get_visible_rect().encloses(child.get_global_rect()), "HUD " + label)
	check(p.screenshot(output.path_join(label + ".png")) != "", "file " + label)

func catalog_and_restore() -> void:
	check(Life.Catalog.ORDERS.size() >= 3, "at least three orders")
	check(Life.Catalog.ORDERS[0].id == "pine_01", "keep pine_01")
	check(Life.Catalog.order("nut_02").from == "bridge" and Life.Catalog.order("bento_03").from == "home", "distinct shops")
	var l: Life = p.life
	key(KEY_O)
	check(p.selected_order().id == "nut_02", "O previews next")
	key(KEY_O)
	check(p.selected_order().id == "bento_03", "O wraps catalog")
	key(KEY_O)
	check(p.selected_order().id == "pine_01", "O back to pine")
	key(KEY_1)
	key(KEY_TAB)
	key(KEY_2)
	check(l.bubu.order_id == "pine_01" and l.lead_id == "bubu", "2 takes previewed pine")
	p.simulate(8.0)
	key(KEY_O)
	check(p.selected_order().id == "nut_02" and l.bubu.order_id == "pine_01", "preview is not the carried order")
	key(KEY_F2)
	var mid: Vector3 = l.bubu.pos
	var ticks: int = l.ticks
	key(KEY_J)
	key(KEY_F3)
	l = p.life
	check(l.ticks == ticks and l.bubu.order_id == "pine_01", "restore same order id")
	check(Life.Catalog.order(l.bubu.order_id).item == "热拿铁", "goods follow saved id")
	check(p.selected_order().id == "nut_02", "preview stays on last O")
	check(l.bubu.pos.is_equal_approx(mid), "no teleport on load")
	p.simulate(20.0)
	check(l.bubu.income == 18 and l.bubu.order_id == "", "pine settles once")
	check(not l.accept_order("nut_02"), "one order per day")
	while l.day() == 0:
		l.advance_minutes(60)
	check(l.day() == 1, "next workday")
	for i in Life.Catalog.ORDERS.size() + 1:
		if p.selected_order().id == "nut_02":
			break
		key(KEY_O)
	key(KEY_2)
	check(l.bubu.order_id == "nut_02" and not l.accept_order("pine_01"), "new day new shop via 2")
	p.simulate(12.0)
	check(l.bubu.activity in ["preparing", "deliver", "pickup"], "bridge stall route")
	await capture("order_nut")
	l.advance_minutes(25)
	check(l.bubu.income == 32 and l.bubu.paid_day == 1, "second day fee")
	l.advance_minutes(24 * 60)
	check(l.accept_order("bento_03") and l.bubu.order_id == "bento_03", "third shop home kitchen")
	l.advance_minutes(30)
	check(l.bubu.income == 48, "bento settles")

func extra_days() -> void:
	p.order_index = 0
	p._start(Life.new(p.world))
	var l: Life = p.life
	key(KEY_TAB)
	check(l.lead_id == "bubu", "bubu lead")
	key(KEY_TAB)
	check(l.lead_id == "yier", "yier lead")
	key(KEY_1)
	key(KEY_X)
	check(l.yier.activity in Life.IDLE and l.yier.assignment_day == -1, "cancel commute")
	key(KEY_1)
	key(KEY_3)
	l.advance_minutes(40)
	key(KEY_TAB)
	key(KEY_2)
	check(l.bubu.activity == "pickup", "order while shift")
	key(KEY_X)
	check(l.bubu.income == 0 and l.bubu.activity in Life.IDLE, "cancel before food")
	l.accept_order("pine_01")
	l.advance_minutes(12)
	check(l.bubu.activity == "deliver" and not l.cancel_task(), "keep food")
	l.advance_minutes(20)
	check(l.bubu.income == 18, "deliver")
	p._start(Life.new(p.world))
	l = p.life
	l.assign_work()
	l.toggle_meeting()
	l.step(Vector3.BACK)
	l.advance_minutes(510)
	check(l.yier.income == 0 and l.appointment < 0 and l.yier.activity == "free", "late no wage")
	p._start(Life.new(p.world))
	l = p.life
	l.assign_work()
	l.toggle_meeting()
	l.advance_minutes(469)
	l.switch_lead()
	l.accept_order("pine_01")
	l.step(Vector3.RIGHT)
	l.advance_minutes(140)
	check(l.appointment < 0 and l.bubu.activity == "pickup", "missed meeting keeps order")
	p._start(Life.new(p.world))
	l = p.life
	l.yier.energy = 8
	l.interact()
	l.advance_minutes(45)
	check(l.yier.energy == 100, "rest")
	l.toggle_company()
	l.bubu.fullness = 5
	l.advance_minutes(20)
	check(l.bubu.leisure in ["cafe", "home", "bridge"], "hungry autonomy")
	await capture("leisure")
	l.toggle_meeting()
	check(l.appointment < 0, "no meeting without shift")

func dressing_and_hud() -> void:
	p.order_index = 0
	p._start(Life.new(p.world))
	await frames(2)
	key(KEY_TAB)
	key(KEY_2)
	for i in 400:
		if p.life.bubu.activity == "preparing":
			break
		p.life.step()
	p.life.manual = true
	p.hud.refresh(p)
	check(p.life.bubu.activity == "preparing", "preparing after pickup")
	check("备餐" in p.hud.guide.text or "Tab" in p.hud.guide.text, "prep hint")
	check(not ("E 确认" in p.hud.guide.text), "prep not manual E")
	p._start(Life.new(p.world))
	await frames(2)
	var dress = p.get_node_or_null("LifeDressing")
	check(dress != null, "life dressing")
	check(p.world.get_node_or_null("BridgeNutStall") != null, "bridge stall")
	check(host_bag() != null, "delivery bag")
	check(dress.find_children("*", "OmniLight3D", true, false).is_empty(), "no extra lights")
	key(KEY_1)
	key(KEY_TAB)
	key(KEY_2)
	p.simulate(4.0)
	await frames(2)
	check(host_bag().visible, "bag while carrying")
	await capture("pickup_1280")
	p.simulate(6.0)
	await capture("crossing")
	key(KEY_J)
	check(p.life.bubu.income == 18, "delivery fee")
	p.hud.refresh(p)
	check("完成" in p.hud.order_label.text, "completed hides preview")
	key(KEY_TAB)
	p.life.advance_minutes(16 * 60 + 30 - floori(float(p.life.ticks) / Life.MINUTE))
	p.simulate(20.0)
	check(p.life.yier.income == 160, "wage once")
	await capture("wages")
	await capture("reunion")
	key(KEY_F2)
	var ticks: int = p.life.ticks
	key(KEY_J)
	key(KEY_F3)
	check(p.life.ticks == ticks and p.life.yier.income == 160, "reload no double pay")
	await capture("restore")
	await capture("hud_1280", Vector2i(1280, 720))
	await capture("hud_1120", Vector2i(1120, 630))
	key(KEY_H)
	check(not p.hud.root.visible, "H hides")
	key(KEY_H)

func host_bag() -> MeshInstance3D:
	return p.bubu.get_node_or_null("DeliveryBag")

func run() -> void:
	p = Scene.instantiate()
	root.add_child(p)
	p.set_process(false)
	temp = ProjectSettings.globalize_path("user://test_06w_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(temp)
	p.slot.directory = temp
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		output = OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(output)
	await process_frame
	await process_frame
	await catalog_and_restore()
	await extra_days()
	await dressing_and_hud()
	DirAccess.remove_absolute(temp.path_join(p.slot.FILENAME))
	DirAccess.remove_absolute(temp)
	print("BEAR_PHASE6_WRAP ", "PASS" if failures == 0 else "FAIL", " / ", count, " checks")
	quit(1 if failures else 0)
