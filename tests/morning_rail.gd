extends "res://tests/morning_transit.gd"
## Real weekend actions and a V transfer. Only the fare and closing-time cases use fixtures.
func until(c,p:String) -> bool:
	for i in 650:
		if c.express and c.excursion.phase==p: return true
		tick(c,1)
	check(false,"missing railway phase "+p)
	return false

func enter(c) -> bool:
	key(c,KEY_Y)
	return until(c,"hall")

func excursion_case(c) -> void:
	var l = c.life
	var before:Dictionary = c.slot.snapshot(c)
	for action in ["phone","paused","route"]:
		match action:
			"phone": c.phone.page = "home"
			"paused": c.paused = true
			"route": c.has_route = true
		c.request("rail_open")
		check(not c.excursion,action+" cannot enter station")
		c.paused = false
		c.phone.page = ""
		c.has_route = false
	if not enter(c): return
	key(c,KEY_ESCAPE)
	check(c.slot.snapshot(c)==before and not c.express,"free exit from hall")
	var coins:int = l.coins
	var start:int = l.minutes
	var b:int = c.shift.money
	l.coins = 19
	if not enter(c): return
	key(c,KEY_E)
	key(c,KEY_E)
	check(c.excursion.phase=="review" and l.coins==19,"insufficient fare")
	key(c,KEY_K)
	l.coins = coins
	l.minutes = 991
	if not enter(c): return
	key(c,KEY_E)
	check(c.excursion.phase=="hall","last departure guard")
	key(c,KEY_K)
	l.minutes = start
	if not enter(c): return
	for code in [KEY_E,KEY_E,KEY_E]: key(c,code)
	if not until(c,"ready"): return
	key(c,KEY_K)
	check(before==c.slot.snapshot(c) and not c.express,"full refund before boarding")
	key(c,KEY_X)
	key(c,KEY_Y)
	if not until(c,"hall"): return
	for code in [KEY_E,KEY_2,KEY_E,KEY_E,KEY_E]: key(c,code)
	check(l.coins==coins-20 and l.minutes==start and c.excursion.phase=="check","one purchase")
	if not until(c,"ready"): return
	key(c,KEY_E)
	for code in [KEY_P,KEY_F2,KEY_F3,KEY_TAB,KEY_X,KEY_L,KEY_K,KEY_E]: key(c,code)
	check(c.excursion.phase=="board" and c.phone.page=="" and not c.park_visit and not c.ticket,"boarding input isolated")
	if not until(c,"travel"): return
	check(c.express.actors[0].actor_id=="bubu" and c.express.actors[1].actor_id=="yier","Bubu got 05A")
	key(c,KEY_H)
	tick(c,60)
	check(c.express.grip>.97,"holding hands")
	key(c,KEY_F)
	tick(c,82)
	check(c.express.lean>.95 and c.express.lids.visible,"resting on train")
	key(c,KEY_D)
	tick(c,95)
	check(c.excursion.snack>0. and not c.express.lids.visible and not c.excursion.hold,"share lunch")
	key(c,KEY_V)
	tick(c,92)
	check(c.express.lens<.01 and c.excursion.clock_minutes()>start,"window and local time")
	key(c,KEY_E)
	if not until(c,"arrive"): return
	check(l.minutes==start and l.coins==coins-20,"not yet disembarked")
	key(c,KEY_E)
	key(c,KEY_E)
	if not until(c,"shore"): return
	check(l.minutes==start+60 and c.express.world.pier.visible,"arrive at coast")
	key(c,KEY_E)
	key(c,KEY_H)
	tick(c,280)
	check(c.express.promenade==1. and c.express.greeting==1.,"walk and wave")
	key(c,KEY_K)
	key(c,KEY_K)
	tick(c,318)
	check(c.can_transit() and not c.excursion and not c.express,"2D transfer available")
	check(l.minutes==start+120 and l.coins==coins-20 and c.shift.money==b,"round trip paid once")
	check(c.on_date() and c.bubu_first() and l.position==c.City.GATES[5],"party at plaza")
	if not failures: trip(c,true,2)

func run() -> void:
	folder = OS.get_temp_dir().path_join("rail-%d"%Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("rail.bin")
	var c = trial()
	c.album = folder
	for id in ["sat_start","wash","out","leave_pair"]: act(c,id)
	key(c,KEY_Y)
	check(not c.excursion,"no station teleport")
	key(c,KEY_X)
	key(c,KEY_2)
	key(c,KEY_Y)
	check(c.ticket.target==5 and not c.excursion,"transfer link selects plaza")
	key(c,KEY_K)
	key(c,KEY_TAB)
	trip(c,false,5)
	if not failures: excursion_case(c)
	c.free()
	c = trial()
	for id in ["wake_pair","wash","out","leave_pair"]: act(c,id)
	c.life.position = c.City.GATES[5]
	key(c,KEY_Y)
	check(c.can_transit() and not c.excursion,"weekday route unaffected")
	c.free()
	print("RAIL ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
