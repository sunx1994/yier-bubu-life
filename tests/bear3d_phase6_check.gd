extends SceneTree
## Runs both headless and graphically. Optional -- <output> collects frames.
## All file tests use a unique disposable directory, never the player's slot.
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

func key(code: Key, echo := false) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	e.echo = echo
	p._unhandled_input(e)

func capture(label: String) -> void:
	var l: Life = p.life
	print("DAY6 ",label," ",l.day()+1," ",l.time_text()," lead=",l.lead_id," yier=",l.yier.activity," ",l.yier.income," ",l.yier.pos," bubu=",l.bubu.activity," ",l.bubu.income," ",l.bubu.pos)
	if output.is_empty():
		return
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	for child in p.hud.root.get_children():
		if child is Panel:
			check(p.get_viewport().get_visible_rect().encloses(child.get_global_rect()),"HUD bounds "+label)
	check(p.screenshot(output.path_join(label+".png")) != "","file "+label)

func new_day() -> Life:
	return Life.new(p.world)

func common_route() -> void:
	var l: Life = p.life
	check(l.ticks == 510*Life.MINUTE and l.together,"start")
	check(p.controller.lead() == p.yier and p.camera.target == p.yier,"follow yier")
	await capture("home")
	key(KEY_1)
	key(KEY_3)
	check(l.appointment == Life.CLOSE and not l.together,"arranged pickup")
	p.simulate(16.0)
	check(l.time_text() == "09:02","one clock")
	check(l.yier.activity == "working" and l.bubu.activity in Life.IDLE,"independent lunch break")
	check(l.yier.pos.distance_to(l.stop("office","yier")) < 0.12,"walk to office")
	var at: Vector3 = l.yier.pos
	var b_at: Vector3 = l.bubu.pos
	var t: int = l.ticks
	key(KEY_TAB,true)
	check(l.lead_id == "yier","ignore key repeat")
	key(KEY_TAB)
	check(l.lead_id == "bubu" and p.camera.target == p.bubu and p.camera.partner == null,"camera on bubu")
	check(l.ticks == t and at == l.yier.pos and b_at == l.bubu.pos,"switch no movement")
	key(KEY_2)
	check(l.bubu.activity == "pickup" and not l.accept_order(),"accept once")
	key(KEY_SPACE)
	p.simulate(18.0,Vector3.FORWARD)
	key(KEY_J)
	check(l.ticks == t and l.bubu.pos == b_at,"pause and no fast forward")
	key(KEY_SPACE)
	p.simulate(4.0)
	check(l.bubu.activity == "preparing","at shop")
	await capture("cafe")
	p.simulate(5.0)
	check(l.bubu.activity == "deliver" and l.bubu.income == 0,"picked up")
	check(l.yier.pos == at and l.yier.activity == "working","offscreen work")
	await capture("crossing")
	key(KEY_F2)
	check(FileAccess.file_exists(temp.path_join(p.slot.FILENAME)),"experiment save")
	var pickup: Vector3 = l.bubu.pos
	var saved_tick: int = l.ticks
	key(KEY_J)
	check(l.ticks == saved_tick+155*Life.MINUTE and l.bubu.income == 18 and l.yier.income == 0,"skip delivery")
	key(KEY_F3)
	l = p.life
	check(l.ticks == saved_tick and l.bubu.activity == "deliver" and l.bubu.pos.is_equal_approx(pickup),"mid-order restore")
	check(l.lead_id == "bubu" and l.appointment == Life.CLOSE and l.yier.activity == "working","restore both plans")
	p.simulate(6.0)
	check(l.bubu.income == 18 and l.bubu.order_id.is_empty(),"deliver on foot")
	key(KEY_E)
	check(not l.accept_order() and l.bubu.income == 18,"no second fee")
	key(KEY_TAB)
	key(KEY_F2)
	key(KEY_F3)
	l = p.life
	check(l.lead_id == "yier" and l.bubu.paid_day == 0 and l.bubu.income == 18,"restore receipt and lead")
	l.advance_minutes(16*60+29-floori(float(l.ticks)/Life.MINUTE))
	check(l.bubu.activity in Life.IDLE and l.appointment >= 0,"no early departure")
	p.simulate(0.5)
	check(l.time_text() == "16:30" and l.bubu.activity == "meeting","on time")
	p.simulate(11.0)
	check(l.bubu.activity == "waiting" and l.yier.activity == "working","wait before close")
	await capture("waiting")
	p.simulate(4.0)
	check(l.time_text() == "17:00" and l.together and l.met_day==0,"met at office")
	check(l.yier.income==160 and l.bubu.income==18 and not l.assign_work(),"salary once")
	check(p.camera.partner==p.bubu and p.yier.position.distance_to(p.bubu.position)<2.6,"together again")
	await capture("reunion")
	key(KEY_F2)
	key(KEY_F3)
	key(KEY_J)
	l = p.life
	check(l.yier.income==160 and l.bubu.income==18 and l.met_day==0,"no duplicate on reload")
	check(p.city_time.period()==2,"clock controls night")
	if output!="":
		DisplayServer.window_set_size(Vector2i(1120,630))
		root.size=Vector2i(1120,630)
	await capture("night_1120")
	key(KEY_H)
	check(not p.hud.root.visible,"hide HUD")
	key(KEY_H)
	key(KEY_Q)
	check(not p.city_time.detailed,"light")
	key(KEY_Q)

func boundary_cases() -> void:
	var l := new_day()
	check(not l.toggle_meeting(),"must have shift")
	l.assign_work()
	l.toggle_meeting()
	check(l.toggle_meeting() and l.appointment < 0,"cancel early")
	l.advance_minutes(480)
	check(l.bubu.activity in Life.IDLE and l.yier.activity=="working","idle after cancel")
	l.toggle_meeting()
	check(l.bubu.activity == "meeting" and not l.accept_order(),"priority")
	l.toggle_meeting()
	l.step()
	check(l.bubu.activity in ["stroll","break"],"autonomy resumed")
	l.switch_lead()
	check(l.accept_order() and l.cancel_task() and l.bubu.income==0,"cancel pickup")
	l.accept_order()
	l.advance_minutes(20)
	check(l.bubu.activity=="deliver" and not l.cancel_task(),"keep food after pickup")
	l = new_day()
	l.assign_work()
	l.toggle_meeting()
	l.step(Vector3.BACK)
	l.advance_minutes(510)
	check(l.yier.income==0 and l.appointment==-1 and l.yier.activity=="free","missed shift")
	l = new_day()
	l.advance_minutes(395)
	l.assign_work()
	l.toggle_meeting()
	l.accept_order()
	var copy: Life = p.slot.restore(p.slot.snapshot(l),p.world)
	l.advance_minutes(155)
	for i in Life.MINUTE*155:
		copy.step()
	check(l.together and l.met_day==0 and l.bubu.income==18 and l.yier.income>0 and l.yier.income<160,"skip crosses late work, pickup, delivery and meeting")
	check(p.slot.snapshot(l)==p.slot.snapshot(copy),"jump matches continuous steps")
	l = new_day()
	l.advance_minutes(925)
	l.accept_order()
	l.advance_minutes(7)
	check(l.day()==1 and l.bubu.activity=="preparing","midnight carries pending order")
	l = p.slot.restore(p.slot.snapshot(l),p.world)
	l.advance_minutes(26)
	check(l.bubu.paid_day==0 and l.bubu.income==18,"order settles against acceptance day")
	check(l.accept_order(),"new date new order")
	l.advance_minutes(45)
	check(l.bubu.income==36 and not l.accept_order(),"daily reset exactly once")

func manual_cases() -> void:
	var l := new_day()
	l.advance_minutes(10) # A direct walk takes 26 minutes. Deliver after the 09:00 shift starts.
	l.assign_work()
	l.switch_lead()
	l.accept_order()
	for i in 136:
		l.step(Vector3.FORWARD)
	check(l.manual and l.bubu.activity=="pickup","WASD takes over")
	l.interact()
	check(l.bubu.activity=="preparing","E pick")
	l.advance_minutes(4)
	check(l.bubu.activity=="deliver" and l.manual,"manual still owns order")
	for i in 300:
		l.step(Vector3.FORWARD)
	l.interact()
	check(l.bubu.income==18 and l.yier.activity=="working","manual delivery while working")
	l = new_day()
	l.assign_work()
	for i in 85:
		l.step(Vector3.RIGHT)
	check(l.manual,"off route")
	var start := l.yier.pos
	l.switch_lead()
	l.step()
	check(start.distance_to(l.yier.pos)>0 and start.distance_to(l.yier.pos)<0.06,"AI resumes smoothly")
	l.advance_minutes(35)
	check(l.yier.activity=="working","return via bridge")
	l = new_day()
	l.switch_lead()
	for i in 180:
		l.step(Vector3.RIGHT)
	for i in 240:
		l.step(Vector3.FORWARD)
	check(l.bubu.pos.z >= -0.081,"no river crossing outside bridge")
	l.accept_order()
	l.switch_lead()
	l.advance_minutes(54)
	check(l.bubu.income==18,"route around obstacles")

func leisure_cases() -> void:
	var l := new_day()
	l.yier.energy = 7
	l.interact()
	l.advance_minutes(45)
	check(l.yier.energy == 100 and l.yier.activity == "free","rest at home")
	l.bubu.fullness = 6
	check(l.toggle_company() and not l.together,"split")
	l.advance_minutes(12)
	check(l.bubu.activity == "break" and l.bubu.leisure == "cafe","hungry partner gets food")
	l.advance_minutes(45)
	check(l.bubu.fullness > 90,"meal complete")
	var old := l.bubu.pos
	check(l.toggle_company() and l.bubu.pos==old,"rejoin no snap")
	l.advance_minutes(20)
	check(l.yier.pos.distance_to(l.bubu.pos)<2.3,"walk together")
	l.assign_work()
	check(not l.toggle_company(),"no override")
	l = new_day()
	l.advance_minutes(880)
	l.accept_order()
	l.switch_lead()
	l.step(Vector3.RIGHT)
	l.advance_minutes(100)
	check(l.bubu.activity=="pickup" and l.bubu.income==0,"manual pauses route across days")
	l.switch_lead()
	l.advance_minutes(45)
	check(l.bubu.income==18 and l.bubu.paid_day==0,"resume old order")
	l = new_day()
	l.assign_work()
	l.toggle_meeting()
	l.advance_minutes(469)
	l.switch_lead()
	l.accept_order()
	l.step(Vector3.RIGHT)
	l.advance_minutes(140)
	check(l.appointment==-1 and l.bubu.activity=="pickup" and l.yier.income==160,"late meeting expires, keeps job")

func focus_cases() -> void:
	var l := new_day()
	p._start(l)
	key(KEY_G)
	p.simulate(10.0)
	check(p.yier.position.distance_to(p.bubu.position)>8.0,"distant bears")
	key(KEY_G)
	check(l.together and p.camera.target==p.yier and p.camera.partner==null,"focus while rejoining")
	p.simulate(5.0)
	check(p.camera.partner==p.bubu,"frame both once near")

func file_cases() -> void:
	var l: Life = p.life
	var original: Dictionary = p.slot.snapshot(l)
	for bad in [{"version":2},{"lead_id":"other"},{"ticks":-2},{"bubu":"not a bear"}]:
		var altered := original.duplicate(true)
		altered.merge(bad,true)
		check(p.slot.restore(altered,p.world)==null,"reject invalid world")
	for bad in [{"pos":Vector3(6,0,4)},{"activity":"deliver","order_id":"invalid"},{"income":-1}]:
		var altered := original.duplicate(true)
		altered.bubu.merge(bad,true)
		check(p.slot.restore(altered,p.world)==null,"reject invalid person")
	var file := ConfigFile.new()
	file.set_value("life","day",{"version":99})
	file.save(temp.path_join(p.slot.FILENAME))
	key(KEY_F3)
	check(p.life==l and l.ticks==original.ticks and l.yier.income==160,"bad file preserves live day")
	DirAccess.remove_absolute(temp.path_join(p.slot.FILENAME))
	DirAccess.remove_absolute(temp)

func run() -> void:
	p = Scene.instantiate()
	root.add_child(p)
	p.set_process(false)
	temp = ProjectSettings.globalize_path("user://test_06_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(temp)
	p.slot.directory = temp
	if DisplayServer.get_name()!="headless" and not OS.get_cmdline_user_args().is_empty():
		output = OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(output)
	await process_frame
	await process_frame
	await common_route()
	boundary_cases()
	manual_cases()
	leisure_cases()
	file_cases()
	focus_cases()
	print("BEAR_PHASE6 ", "PASS" if failures==0 else "FAIL"," / ",count," checks")
	quit(0 if failures==0 else 1)
