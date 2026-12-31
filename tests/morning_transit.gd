extends "res://tests/morning_sunday.gd"
## Independent pair checkpoint. The weekend leg uses the normal 2D walking planner.
const Trip = preload("res://scripts/morning/transit/ticket.gd")

func ride_until(c,stage:String) -> bool:
	for i in 900:
		if c.ticket and c.ticket.phase==stage: return true
		tick(c,1)
	check(false,"stage "+stage+" from "+str([c.life.position,c.life.panel,c.life.place,c.note,c.has_route]))
	return false

func trip(c,rail:bool,to:int) -> void:
	var l = c.life
	var money:int = l.coins
	var other:int = c.shift.money
	var first:bool = c.bubu_first()
	var start:int = c.City.nearest(l.position)
	key(c,KEY_X)
	check(c.ticket and c.ticket.phase=="plan","open route planner")
	if not c.ticket: return
	key(c,KEY_M if rail else KEY_B)
	key(c,KEY_1+to)
	key(c,KEY_E)
	if not ride_until(c,"ready"): return
	var gate_time:int = l.minutes
	check(l.position.distance_to(c.City.GATES[start])<16.,"walked to the stop")
	var record = c.ticket
	check(record.rail==rail and record.target==to and record.origin==start,"selected itinerary")
	key(c,KEY_E)
	key(c,KEY_E)
	check(c.ticket.phase=="board","no double board")
	for code in [KEY_P,KEY_F2,KEY_F3,KEY_U,KEY_X,KEY_TAB,KEY_L]: key(c,code)
	check(c.journey and c.ticket==record and c.phone.page=="" and not c.park_visit,"travel isolated")
	if not ride_until(c,"travel"): return
	key(c,KEY_H)
	key(c,KEY_V)
	tick(c,62)
	check(c.journey.grip>.95 and not c.ticket.wide and c.journey.actors.size()==2,"together inside carriage")
	check(l.coins==money and l.minutes==gate_time,"no early fare")
	if rail: key(c,KEY_K)
	else:
		if not ride_until(c,"arrive"): return
		key(c,KEY_E)
		key(c,KEY_E)
	tick(c,485)
	check(not c.journey and not c.ticket and l.panel=="","returned to street")
	var fare := 3 if rail else 2
	check(l.position==c.City.GATES[to] and l.flags.arrived_at==to,"right pavement")
	check(l.coins==money-fare and c.shift.money==other,"single shared fare")
	check(l.minutes==gate_time+4+(4 if rail else 6)*absi(to-start),"exact elapsed time")
	check(first==c.bubu_first() and c.store.pal.who(l)<0,"leader and company")
	record.settle(c)
	check(l.coins==money-fare,"cannot settle twice")

func barriers(c) -> void:
	var l = c.life
	var start:Dictionary = c.slot.snapshot(c)
	for id in ["phone","paused","cross","scooter","busy","order","route","colleague"]:
		match id:
			"phone": c.phone.page = "home"
			"paused": c.paused = true
			"cross": l.position.y = 418
			"scooter": l.flags.scooter = true
			"busy": l.panel = "metro"
			"order": c.shift.order = "deliver"
			"route": c.has_route = true
			"colleague": l.flags.partner = 1
		c.request("trip_open")
		check(not c.ticket,id+" blocked")
		c.phone.page = ""
		c.paused = false
		l.position = start.game.position
		l.flags.erase("scooter")
		l.panel = ""
		c.shift.order = "none"
		c.has_route = false
		l.flags.erase("partner")
	key(c,KEY_X)
	if not c.ticket:
		check(false,"planner expected")
		return
	var target:int = c.ticket.target
	c.request("trip_to"+str(c.ticket.origin))
	check(c.ticket.target==target,"cannot pick same station")
	var wallet:int = l.coins
	l.coins = 1
	key(c,KEY_E)
	check(c.ticket and c.ticket.phase=="plan" and l.coins==1,"insufficient funds")
	key(c,KEY_ESCAPE)
	l.coins = wallet
	check(c.slot.snapshot(c)==start,"cancel planner unchanged")
	key(c,KEY_X)
	key(c,KEY_E)
	if not ride_until(c,"ready"): return
	var before:Dictionary = c.slot.snapshot(c)
	before.game.panel = ""
	key(c,KEY_K)
	check(c.slot.snapshot(c)==before,"cancel at gate without fare")

func run() -> void:
	folder = OS.get_temp_dir().path_join("transit-%d"%Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("v.bin")
	var c = trial()
	c.album = folder
	for id in ["sat_start","wash","out","leave_pair"]: act(c,id)
	check(c.on_date() and c.can_transit(),"pair can ride")
	barriers(c)
	key(c,KEY_TAB)
	trip(c,false,3)
	check(c.can_swing(),"can visit the park at the new stop")
	trip(c,true,5)
	if not failures: venue(c,"sat_go","mall")
	c.free()
	c = trial()
	for id in ["wake_pair","wash","out","leave_pair"]: act(c,id)
	trip(c,true,1)
	check(c.shift.active and c.breakfast.accompanied,"still commuting")
	if not failures:
		act(c,"guide")
		check(c.life.place=="lobby","2D office reachable")
	c.free()
	c = trial()
	for id in ["wake_pair","wash","out","leave_alone"]: act(c,id)
	key(c,KEY_X)
	check(not c.ticket,"solo route unchanged")
	c.free()
	print("TRANSIT ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
