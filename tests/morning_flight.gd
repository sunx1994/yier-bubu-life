extends "res://tests/morning_beach_wrap.gd"
## Airport handoff and settlement tests. Temporary checkpoint and album only.
func at_phase(c,id:String) -> bool:
	for i in 1100:
		if c.skyride and c.flight.phase==id:
			tick(c,25)
			check(c.flight.phase==id,"settled at "+id)
			return true
		tick(c,1)
	check(false,"did not reach "+id+" at "+str([c.life.panel,c.note,c.life.position]))
	return false

func go(c,id:String) -> bool:
	key(c,KEY_E)
	key(c,KEY_E)
	return at_phase(c,id)

func airport(c) -> bool:
	key(c,KEY_Z)
	return at_phase(c,"hall")

func constraints() -> void:
	var c = weekday_pair()
	c.life.position = c.City.GATES[0]
	c.request("air_open")
	check(not c.flight,"weekday untouched")
	c.free()
	c = saturday_pair()
	c.request("air_open")
	check(not c.flight and not c.has_route,"no direct flight from across town")
	key(c,KEY_X)
	key(c,KEY_Z)
	check(c.ticket and c.ticket.target==0 and not c.flight,"airport selects west end")
	key(c,KEY_Y)
	check(c.ticket.target==5,"train link unchanged")
	key(c,KEY_K)
	c.life.position = c.City.GATES[0]
	for block in ["phone","paused","busy","alone"]:
		match block:
			"phone": c.phone.page = "home"
			"paused": c.paused = true
			"busy": c.has_route = true
			"alone": c.life.flags.bubu_date = false
		c.request("air_open")
		check(not c.flight,block+" blocks airport")
		c.phone.page = ""
		c.paused = false
		c.has_route = false
		c.life.flags.bubu_date = true
	c.life.coins = 29
	if airport(c) and go(c,"buy"):
		key(c,KEY_E)
		check(c.flight.phase=="buy" and c.life.coins==29,"insufficient funds")
		key(c,KEY_K)
	c.life.minutes = 931
	if airport(c):
		key(c,KEY_E)
		check(c.flight.phase=="hall" and c.life.coins==29,"last flight missed")
		key(c,KEY_ESCAPE)
	check(c.can_transit() and not c.skyride,"street restored")
	c.free()

func flight_case(c,quick:bool) -> void:
	trip(c,true,0)
	var l = c.life
	var start:int = l.minutes
	var money:int = l.coins
	var other:int = c.shift.money
	var before:Dictionary = c.slot.snapshot(c).duplicate(true)
	if not airport(c) or not go(c,"buy") or not go(c,"check"): return
	check(l.coins==money-30,"one fare after rapid double click")
	if not go(c,"pass") or not go(c,"gate"): return
	key(c,KEY_K)
	c.request("air_back")
	check(c.slot.snapshot(c)==before and not c.flight and not c.skyride,"refund through gate, exactly once")
	key(c,KEY_X)
	key(c,KEY_Z)
	if not at_phase(c,"hall") or not go(c,"buy"): return
	key(c,KEY_2)
	if not go(c,"check"): return
	if quick: key(c,KEY_1)
	check(c.flight.brown_window!=quick,"seat change at check-in")
	for code in [KEY_X,KEY_Y,KEY_Z,KEY_P,KEY_F2,KEY_F3,KEY_TAB,KEY_U,KEY_G]: key(c,code)
	check(l.panel=="flight" and not c.slot.allowed(c,false) and c.phone.page=="" and not c.ticket and not c.excursion,"no competing controls or checkpoint")
	if not go(c,"pass") or not go(c,"gate"): return
	key(c,KEY_E)
	key(c,KEY_K)
	check(c.flight and c.flight.phase=="board" and l.coins==money-30,"boarding locks refund")
	if not at_phase(c,"seat"): return
	check(c.skyride.actors[0].actor_id==("yier" if quick else "bubu"),"assigned window seat")
	key(c,KEY_H)
	tick(c,51)
	check(c.skyride.grip>.98,"holding hands")
	if not go(c,"cruise"): return
	check(l.minutes==start and c.skyride.world.belts[1].visible,"no early time cost")
	key(c,KEY_F)
	tick(c,70)
	check(c.skyride.lean>.98 and c.flight.holding,"lean together")
	key(c,KEY_V)
	tick(c,90)
	check(not c.flight.leaning and c.skyride.lens>.98,"wing view")
	key(c,KEY_D)
	tick(c,76)
	check(c.flight.spotted and c.skyride.gaze>.98,"find the little heart island")
	key(c,KEY_V)
	tick(c,90)
	check(not c.flight.spotted and c.skyride.gaze==0. and c.skyride.lens==0.,"back to both bears")
	if not go(c,"island"): return
	check(l.minutes==start+90 and l.coins==money-30,"outbound landing settled")
	key(c,KEY_H)
	check(c.flight.waved and c.skyride.actors[0].actor_id=="yier","island greeting, restore order")
	if quick:
		key(c,KEY_K)
	else:
		if not go(c,"seat") or not go(c,"cruise"): return
		check(c.flight.inbound and l.minutes==start+90,"return included")
		key(c,KEY_K)
	for i in 1200:
		if not c.flight: break
		tick(c,1)
	check(not c.flight and not c.skyride and c.can_transit() and c.on_date(),"back in 2D with partner")
	check(l.minutes==start+180 and l.coins==money-30 and c.shift.money==other,"exact round trip")
	check(l.position==c.City.GATES[0] and l.day==before.game.day and l.souvenirs==before.game.souvenirs,"old diary and memories intact")
	if l.day==7: check(c.cafe_invited(),"Sunday invitation intact")
	trip(c,false,2)

func run() -> void:
	folder = OS.get_temp_dir().path_join("flight-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	constraints()
	var a = saturday_pair()
	flight_case(a,false)
	a.free()
	var b = sunday_pair()
	flight_case(b,true)
	b.free()
	print("FLIGHT ",checks," checks, ",failures," failures.")
	quit(int(failures>0))
