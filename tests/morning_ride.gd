extends "res://tests/morning_day_edges.gd"
## godot --headless --path . -s res://tests/morning_ride.gd
const Route = preload("res://scripts/morning/ride/route.gd")
const Life = preload("res://scripts/life.gd")

func door():
	var c = washed_pair()
	act(c,"out")
	act(c,"leave_pair")
	check(c.offer_ride() and c.stage==null,"original street, no 3D instance")
	return c

func step(c,id:String) -> void:
	c.request("ride_"+id)
	tick(c,60)

func eligibility() -> void:
	var c = door()
	var l = c.life
	c.paused = true
	c.request("ride_start")
	check(c.ride==null,"no boarding through pause")
	c.paused = false
	l.panel = "atlas"
	check(not c.offer_ride(),"no boarding through the map")
	l.panel = ""
	c.breakfast.accompanied = false
	check(not c.offer_ride(),"solo trip stays 2D")
	c.breakfast.accompanied = true
	l.flags.scooter = true
	check(not c.offer_ride(),"original single rental retains priority")
	l.flags.erase("scooter")
	c.request("guide")
	check(not c.offer_ride(),"no interruption during 2D routing")
	c.stop_route()
	l.position = Vector2(Life.OFFICE,334)
	l.flags.off = true
	c.shift.meet = "missed"
	check(not c.offer_ride(),"do not summon after missed meeting")
	c.shift.meet = "met"
	check(c.offer_ride(),"offer only after meeting")
	c.free()

func street_return() -> void:
	var c = door()
	c.slot.path = path
	var initial := take(c)
	step(c,"start")
	check(c.ride!=null and c.stage!=null,"view loaded")
	if failures:
		c.free()
		return
	key(c,KEY_F2)
	key(c,KEY_F3)
	key(c,KEY_TAB)
	c.request("guide")
	check(not c.slot.exists() and not c.has_route and not c.shift.brown,"block save, switch and routing in preview")
	step(c,"back")
	check(take(c)==initial and c.stage==null,"preview cancel is free and exact")
	c.life.coins = 1
	step(c,"start")
	step(c,"board")
	check(not c.ride.mounted and c.life.coins==1,"no negative fare")
	step(c,"back")
	c.life.coins = 50
	step(c,"start")
	step(c,"board")
	check(c.ride.mounted and c.life.coins==48,"paid for two")
	step(c,"board")
	check(c.life.coins==48,"no second fare")
	c.request("ride_guide")
	tick(c,365)
	var at:float = c.ride.street_x()
	check(at>600 and at<1900,"mid-route")
	key(c,KEY_ESCAPE)
	tick(c,55)
	check(not c.ride.guided and c.ride.drive.speed==0,"Esc brakes")
	key(c,KEY_E)
	tick(c,25)
	key(c,KEY_K)
	tick(c,120)
	check(not c.ride and c.offer_ride() and c.stage==null and c.Boulevard.open(c.life.position),"K stops then returns to open pavement")
	check(absf(c.life.position.x-at)<170 and c.life.coins==48,"return preserves progress and rental")
	key(c,KEY_F2)
	var at2:Vector2 = c.life.position
	c.free()
	c = trial()
	key(c,KEY_F3)
	check(c.offer_ride() and c.life.position==at2 and c.life.coins==48,"cold 2D reload")
	if failures:
		c.free()
		return
	step(c,"start")
	step(c,"board")
	check(c.ride.mounted and c.life.coins==48,"resume without second charge")
	step(c,"back")
	check(reach(c,"guide",func():return c.life.place=="lobby"),"finish on original route")
	c.free()

func leg(c,home:bool) -> void:
	var l = c.life
	var money:int = l.coins
	var start:int = l.minutes
	var other:int = c.shift.money
	key(c,KEY_R)
	tick(c,60)
	check(c.ride!=null and c.ride.home==home and c.ride.stops.size()==2,"door and two stand positions")
	if failures: return
	key(c,KEY_E)
	tick(c,60)
	check(c.stage.riders and c.stage.hats[0].visible and c.stage.hats[1].visible,"both seats and helmets")
	key(c,KEY_V)
	check(c.stage.side,"side camera")
	key(c,KEY_E)
	var crossed := false
	for i in 1300:
		tick(c,1)
		if absf(c.ride.drive.center.x)<1.: crossed = true
		if c.ride.ready_to_park(): break
	check(crossed and c.ride.ready_to_park(),"over bridge and stopped in bay")
	check(l.minutes-start==8 and l.coins==money-2 and c.shift.money==other,"same clock, one rental, separate wallets")
	key(c,KEY_E)
	tick(c,60)
	check(c.ride.parked and not c.stage.riders and not c.stage.hats[0].visible,"released both seats")
	check(c.ride.stops[0].distance_to(c.ride.stops[1])>=2.25,"separate dismount")
	step(c,"board")
	step(c,"park")
	check(l.coins==money-2 and l.minutes==start+8,"reboarding at bay free")
	key(c,KEY_E)
	key(c,KEY_E)
	tick(c,105)
	check(c.stage==null and not c.ride and l.place==("night" if home else "lobby"),"one 2D destination")
	check(not c.breakfast.accompanied or home,"split at lobby")
	check(l.coins==money-2 and c.shift.money==other,"no duplicate settlement")

func both_ways() -> void:
	var c = door()
	leg(c,false)
	if failures:
		c.free()
		return
	act(c,"lift")
	act(c,"work")
	act(c,"pair_switch")
	act(c,"pair_order")
	act(c,"pair_pick")
	act(c,"pair_drop")
	act(c,"pair_meet")
	act(c,"pair_switch")
	for id in ["meeting","lunch","work","director","team","work","leave"]: act(c,id)
	check(c.shift.money==18 and c.life.coins==148 and c.shift.meet=="met","original work, delivery and meeting")
	if not failures:
		leg(c,true)
		check(c.life.coins==146 and c.shift.meet=="home","together at home")
		act(c,"sleep")
		act(c,"next")
		check(c.life.day==2 and c.life.coins==146 and c.shift.money==18,"balances tomorrow")
	c.free()

func road_checks() -> void:
	for home in [true,false]:
		for fps in [15,24,30,60,120]:
			var l := Life.new()
			l.place = "street"
			l.position = Vector2(Life.OFFICE if home else Life.HOME,334)
			if home: l.flags.off = true
			var r := Route.new(l)
			r.board(l)
			r.guided = true
			for i in fps*23:
				r.tick(l,1./fps,Vector2.ZERO,false)
				if not r.guided: break
			check(r.ready_to_park() and r.park(),"guide at %d fps, home=%s"%[fps,home])
		var l := Life.new()
		l.place = "street"
		l.position = Vector2(Life.OFFICE if home else Life.HOME,334)
		if home: l.flags.off = true
		var r := Route.new(l)
		r.board(l)
		for i in 1200: r.tick(l,1./60.,Vector2.UP,false)
		check(r.drive.blocked and r.drive.speed==0. and absf(r.drive.center.x)<Route.END,"no tunnelling at end")
		for i in 60: r.tick(l,1./60.,Vector2.DOWN,false)
		check(r.drive.speed<0.,"reverse")
		for i in 60: r.tick(l,1./60.,Vector2.ZERO,true)
		r.guided = true
		for i in 600: r.tick(l,1./60.,Vector2.ZERO,false)
		check(r.ready_to_park(),"back into the bay after overshoot")
		r.guided = true
		for i in 70: r.tick(l,1./60.,Vector2(1,-1),false)
		check(not r.guided and absf(r.drive.steer)>.1,"manual steering takes over")
		for i in 150: r.tick(l,1./60.,Vector2.UP,false)
		check(absf(r.drive.center.z)<Route.EDGE and r.drive.blocked,"railing collision")

func run() -> void:
	eligibility()
	road_checks()
	if not failures: street_return()
	if not failures: both_ways()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("MORNING RIDE ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
