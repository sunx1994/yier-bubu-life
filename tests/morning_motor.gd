extends "res://tests/morning_plans.gd"
const AutoTrip = preload("res://scripts/morning/motor/trip.gd")

func let_go(c,k:Key) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	c._input(e)

func garage_checks() -> void:
	var c = morning()
	key(c,KEY_J)
	check(c.life.panel!="motor" and not c.motoring,"J keeps its original home action")
	key(c,KEY_ESCAPE)
	c.free()
	c = morning()
	depart(c)
	key(c,KEY_J)
	check(not c.motoring and c.shift.active,"no diversion to showroom on commute")
	c.free()
	c = saturday_pair()
	var l = c.life
	var cash:int = l.coins
	var start:int = l.minutes
	c.request("phone")
	key(c,KEY_J)
	check(not c.motoring and c.phone.page!="","phone blocks J")
	c.request("phone_close")
	c.request("pause")
	c.request("motor_open")
	check(not c.motoring and c.paused,"pause blocks garage")
	c.request("pause")
	key(c,KEY_J)
	var t = c.motoring
	check(t!=null and l.panel=="motor","street showroom")
	if not t:
		c.free()
		return
	key(c,KEY_3)
	key(c,KEY_R)
	check(t.kind==2 and t.color_id==3 and not t.own,"try another paint")
	key(c,KEY_E)
	key(c,KEY_E)
	check(not t.own and t.mode=="pay" and l.coins==cash and c.shift.money==0 and t.ttl>0.,"no overdraft")
	key(c,KEY_K)
	key(c,KEY_B)
	check(t.kind==0 and t.color_id==1,"Bubu finds an affordable model")
	key(c,KEY_E)
	key(c,KEY_2)
	key(c,KEY_E)
	check(t.mode=="pay" and l.coins==cash and t.bill()==Vector2i(21,21),"short second wallet does not debit first")
	key(c,KEY_K)
	key(c,KEY_K)
	check(not c.motoring and l.minutes==start and AutoTrip.data(l).is_empty(),"leave without buying")
	tick(c,5)
	key(c,KEY_J)
	key(c,KEY_R)
	key(c,KEY_E)
	key(c,KEY_E)
	t = c.motoring
	check(t.mode=="ready" and t.own and l.coins==cash-42 and AutoTrip.data(l).paint==1,"purchased exactly once")
	t.buy(c)
	key(c,KEY_K)
	tick(c,8)
	key(c,KEY_J)
	t = c.motoring
	check(t.own and t.mode=="ready" and t.color_id==1 and l.coins==cash-42,"keys on reentry, no double spend")
	for k in [KEY_J,KEY_X,KEY_U,KEY_Q,KEY_P,KEY_F2,KEY_F3,KEY_T,KEY_H]: key(c,k)
	check(c.phone.page=="" and l.panel=="motor" and not c.ticket and not c.garden and not c.slot.exists(),"no modal or save leakage")
	key(c,KEY_E)
	key(c,KEY_K)
	tick(c,160)
	check(t.asking and t.mode=="board","exit confirmation holds the boarding animation")
	key(c,KEY_K)
	tick(c,100)
	key(c,KEY_E)
	check(t.mode=="drive" and l.minutes==start and t.ttl>0.,"cannot park at start")
	key(c,KEY_W)
	# F1 detaches the session. A release in the chooser never reaches the driver.
	root.remove_child(c)
	root.add_child(c)
	check(c.motor_hold.is_empty() and t.mode=="drive","no stuck throttle on return from the launcher")
	key(c,KEY_W)
	tick(c,120)
	key(c,KEY_A)
	tick(c,22)
	check(t.speed>10. and t.heading<0 and t.offset<t.BAY,"gas and steering")
	c.request("pause")
	var at:float = t.distance
	key(c,KEY_G)
	tick(c,110)
	check(t.distance==at and c.motor_hold.is_empty() and not t.auto,"paused drive and released keys")
	key(c,KEY_ESCAPE)
	key(c,KEY_SPACE)
	tick(c,80)
	check(t.speed==0. and t.brakes,"brake")
	let_go(c,KEY_SPACE)
	at = t.distance
	key(c,KEY_S)
	tick(c,71)
	check(t.speed<0. and t.distance<at,"reverse")
	let_go(c,KEY_S)
	key(c,KEY_G)
	tick(c,20)
	key(c,KEY_RIGHT)
	tick(c,6)
	check(not t.auto,"manual input takes over")
	let_go(c,KEY_RIGHT)
	key(c,KEY_G)
	tick(c,1650)
	check(t.parked(),"outbound guide")
	key(c,KEY_E)
	check(t.mode=="lake" and l.minutes==start+30 and AutoTrip.data(l).trips==1,"only parked at lake")
	tick(c,80)
	key(c,KEY_TAB)
	key(c,KEY_E)
	tick(c,106)
	key(c,KEY_G)
	tick(c,1660)
	check(t.homeward and t.brown and t.parked(),"return in other lane with new driver")
	key(c,KEY_E)
	tick(c,80)
	key(c,KEY_E)
	check(not c.motoring and c.can_motor() and l.minutes==start+60 and l.coins==cash-42,"both legs, original street")
	check(c.Journal.clean(l).days[l.day].drive==[0,1],"drive journal")
	if venue(c,"sat_home","night"):
		key(c,KEY_F2)
		check(c.slot.exists(),"saved after return")
		c.free()
		c = isolated()
		key(c,KEY_F3)
		check(c.life.day==6 and c.life.coins==cash-42 and AutoTrip.data(c.life)=={"model":0,"paint":1,"bought":6,"trips":1},"garage persists")
		act(c,"sleep")
		act(c,"next")
		check(c.life.day==7 and AutoTrip.new(c.life).own,"car overnight")
	c.free()

func second_outing() -> void:
	var c = sunday_pair()
	var l = c.life
	var start:int = l.minutes
	var where:Vector2 = l.position
	l.coins = 120
	for k in [KEY_J,KEY_3,KEY_E,KEY_E,KEY_E]: key(c,k)
	tick(c,108)
	var t = c.motoring
	check(t and t.mode=="drive" and l.coins==0,"third model at exact price")
	if not t:
		c.free()
		return
	key(c,KEY_G)
	tick(c,1500)
	key(c,KEY_E)
	tick(c,100)
	key(c,KEY_K)
	key(c,KEY_E)
	tick(c,10)
	check(c.can_transit() and c.cafe_invited() and l.position==where,"shortcut retains invitation and position")
	check(l.minutes==start+60 and AutoTrip.data(l).trips==1,"shortcut counts the return once")
	key(c,KEY_J)
	key(c,KEY_1)
	key(c,KEY_R)
	check(c.motoring and c.motoring.kind==2 and c.motoring.color_id==2,"cannot repaint or replace after buying")
	key(c,KEY_E)
	tick(c,108)
	key(c,KEY_G)
	tick(c,1510)
	key(c,KEY_E)
	tick(c,100)
	check(AutoTrip.data(l).trips==2 and c.Journal.clean(l).days[7].drive==[2,2],"second trip updates one memory")
	key(c,KEY_K)
	key(c,KEY_E)
	check(l.minutes==start+120 and l.coins==0 and c.shift.money==0,"no rental / no extra money")
	c.free()

func split_checks() -> void:
	var c = morning()
	key(c,KEY_Q)
	key(c,KEY_2)
	key(c,KEY_E)
	depart(c)
	var l = c.life
	c.shift.money = 45
	for k in [KEY_J,KEY_2,KEY_E,KEY_2,KEY_E]: key(c,k)
	check(c.motoring and c.motoring.own and l.coins==11 and c.shift.money==6,"39 each during a weekday off")
	if not c.motoring:
		c.free()
		return
	l.minutes = 1201
	key(c,KEY_E)
	check(c.motoring.mode=="ready","late departure blocked")
	l.minutes = 1200
	key(c,KEY_E)
	tick(c,125)
	key(c,KEY_G)
	tick(c,320)
	key(c,KEY_K)
	key(c,KEY_E)
	check(l.minutes==1230 and not c.motoring and AutoTrip.data(l).trips==0,"short return gives no lake memory")
	l.souvenirs.motor.paint = 17
	check(AutoTrip.data(l).is_empty(),"invalid paint")
	l.souvenirs.motor = []
	check(not AutoTrip.new(l).own,"old or damaged ownership")
	check(not c.Journal.valid("drive",[1,1,"drive-../bad-d1-m2.png"],1),"unsafe picture refused")
	c.free()

func parking_checks() -> void:
	var c = sunday_pair()
	var trip := AutoTrip.new(c.life)
	trip.enter("drive")
	trip.distance = trip.END
	trip.heading = .27
	check(not trip.parked(),"crooked")
	trip.heading = 0.
	trip.speed = 1.
	check(not trip.parked(),"rolling")
	trip.speed = 0.
	trip.offset = 1.
	check(not trip.parked(),"outside the lines")
	for i in 3:
		trip.kind = i
		for rate in [16,24,60]:
			trip.distance = trip.END+2.89
			trip.speed = 0.
			trip.offset = -4.1
			trip.heading = .23
			trip.auto = true
			for j in rate*24: trip.advance(1./rate,Vector2.ZERO,false)
			check(trip.parked(),"guide reapproach %d at %d fps"%[i,rate])
			trip.auto = false
			trip.distance = 0.
			trip.offset = trip.BAY
			trip.speed = 0.
			trip.heading = 0.
			var braking := false
			for j in rate*22:
				braking = braking or trip.remaining()<=trip.speed*trip.speed/30.+trip.speed/(2.*rate)
				trip.advance(1./rate,Vector2.UP,braking)
				if braking and trip.speed<.01: break
			check(trip.parked(),"manual approach %d at %d fps"%[i,rate])
	trip.distance = 0.
	trip.auto = false
	for j in 115: trip.advance(.05,Vector2(1,-1),false)
	check(trip.offset<=trip.EDGE-1.68 and trip.speed<4.,"road shoulder limits speed")
	c.free()

func replay_drive(where:String) -> void:
	folder = where.path_join("photos")
	path = where.path_join("pair.bin")
	var c = isolated()
	key(c,KEY_F3)
	tick(c,6)
	var l = c.life
	check(l.day==6 and l.place=="night" and l.coins==8 and c.shift.money==0,"real recording wallets")
	check(AutoTrip.data(l)=={"model":0,"paint":2,"bought":6,"trips":1},"recording garage")
	var row:Array = c.Journal.clean(l).days.get(6,{}).get("drive",[])
	check(row.size()==3 and c.Pages.picture(c,"drive",row)!=null,"photo decoded after restart")
	c.request("phone")
	c.request("phone_album")
	tick(c,3)
	check(c.memories.picture!=null and c.memories.current().begins_with("drive-"),"album after restart")
	c.free()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()==2 and args[0]=="replay":
		replay_drive(args[1])
	else:
		folder = OS.get_temp_dir().path_join("motor-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
		DirAccess.make_dir_recursive_absolute(folder)
		path = folder.path_join("pair.bin")
		garage_checks()
		second_outing()
		split_checks()
		parking_checks()
	print("MOTOR ",checks," checks, ",failures," failures.")
	quit(int(failures>0))
