extends "res://tests/morning_saturday.gd"
## Player commands for the full trip. All fixture balances and histories below
## are limited to isolated edge cases. No player saves or real albums touched.

func invited():
	var c = trial()
	act(c,"sun_start")
	check(c.life.day==7 and c.life.place=="home" and c.inviting=="ask","Sunday invitation after wake")
	check(c.near() and c.flat.can_stand(c.bubu) and c.bubu.distance_to(c.room_pos)>=c.CLEARANCE,"approach on a clear floor")
	check(c.life.minutes==455 and not c.life.souvenirs.has("coffee_date"),"no invented memories or time")
	return c

func reach_table(c) -> bool:
	for id in ["sun_yes","wash","out","leave_pair"]: act(c,id)
	check(c.cafe_invited() and c.on_date() and not c.shift.active,"weekend pair, no work")
	if not venue(c,"sun_go","store"): return false
	check(c.store.kind=="cafe" and c.store.can_stand(c.Coffee.PEER),"street entrance and second seat")
	act(c,"sun_table")
	check(c.life.panel=="sunday" and c.coffee.stage=="menu","wait for both arrivals")
	check(c.room_pos.distance_to(c.store.spots.seat)<.15 and c.store.pal.feet.distance_to(c.Coffee.PEER)<.15,"independent walks")
	return c.coffee.stage=="menu"

func visit() -> void:
	var c = invited()
	var l = c.life
	if not reach_table(c):
		c.free()
		return
	var funds:int = l.coins
	var clock:int = l.minutes
	var needs:Array = l.needs.duplicate()
	var other:Array = c.breakfast.needs.duplicate()
	key(c,KEY_TAB)
	key(c,KEY_P)
	key(c,KEY_F2)
	check(c.phone.page=="" and not c.bubu_first() and not c.slot.exists(),"no input leaks")
	key(c,KEY_ESCAPE)
	check(l.panel=="" and c.cafe_ready() and l.minutes==clock and l.coins==funds,"free to back out")
	act(c,"sun_table")
	key(c,KEY_1)
	c.request("sun_bubu")
	c.request("sun_split")
	check(c.coffee.stage=="bill" and c.coffee.notice!="" and l.minutes==clock and l.coins==funds and c.shift.money==0,"cannot overdraw")
	c.request("sun_back")
	c.request("sun_pick0")
	c.request("sun_treat")
	c.request("sun_treat")
	c.request("sun_split")
	check(c.coffee.stage=="table" and l.minutes==clock+15 and l.coins==funds-22 and c.shift.money==0,"one shared interval and receipt")
	check(l.needs[0]==mini(100,needs[0]+8) and c.breakfast.needs[0]==mini(100,other[0]+22),"individual portions")
	check(l.souvenirs.coffee_date.paid==[22,0] and not l.souvenirs.coffee_date.shared,"no premature sharing")
	key(c,KEY_E)
	tick(c,85)
	key(c,KEY_ESCAPE)
	c.request("sun_leave")
	c.request("sun_snap")
	check(c.coffee.stage=="sharing" and not l.flags.has("shared_cake"),"finish gesture before recording it")
	tick(c,150)
	check(l.flags.has("shared_cake") and l.souvenirs.coffee_date.shared,"strawberry memory")
	c.request("sun_share")
	c.request("sun_chat")
	check(c.coffee.stage=="table" and c.coffee.notice.contains("拿铁"),"chat remembers actual order")
	act(c,"sun_snap")
	check(not l.flags.has("cafe_print") and not l.souvenirs.coffee_date.has("photo"),"failed exposure leaves no phantom photo")
	act(c,"sun_leave")
	check(l.place=="street" and c.on_date() and l.minutes==clock+15 and l.coins==funds-22,"return to the same street")
	c.request("sun_go")
	check(not c.has_route and not c.cafe_invited(),"spent invitation")
	if venue(c,"sat_home","night"):
		check(l.minutes<1080 and not c.flat.night_light(l),"daylight after a morning trip")
		check(c.flat.sofa_open(c).contains("草莓"),"at-home callback")
		key(c,KEY_F2)
		var r = trial()
		key(r,KEY_F3)
		check(r.life.souvenirs==l.souvenirs and r.life.coins==l.coins and r.life.day==7 and not r.flat.night_light(r.life),"separate checkpoint")
		for id in ["night_bed","night_tuck","next","wake_pair"]: act(r,id)
		check(r.life.day==8 and r.inviting=="" and not r.life.flags.has("shared_cake"),"Monday is an ordinary morning")
		check(r.life.souvenirs.get("coffee_date")==l.souvenirs.coffee_date and r.coffee.recall(r).contains("拿铁"),"kept real Sunday history")
		r.free()
	c.free()

func branches() -> void:
	var c = invited()
	var l = c.life
	c.request("sun_later")
	act(c,"wash")
	check(c.inviting=="" and not c.cafe_invited(),"wait for breakfast")
	act(c,"breakfast")
	act(c,"share_meal")
	check(l.flags.has("breakfast") and c.inviting=="ask","come back after both eat")
	key(c,KEY_ESCAPE)
	tick(c,130)
	check(c.inviting=="" and l.flags.get("sunday_invite")=="home","one decline")
	act(c,"out")
	act(c,"leave_alone")
	check(l.place=="street" and not c.on_date() and not c.cafe_ready(),"solo route")
	if venue(c,"shop1","store"):
		act(c,"sun_table")
		check(l.panel=="" and c.coffee.stage=="","normal cafe remains available")
		venue(c,"shop_exit","street")
		if venue(c,"guide","night"): check(not c.flat.night_light(l),"solo return daylight")
	c.free()
	for pay_id in ["sun_split","sun_bubu"]:
		c = trial()
		# FIXTURE: a later Sunday with delivery income, no shortcut.
		c.life.day = 14
		c.shift.money = 30
		act(c,"wake_pair")
		check(c.inviting=="ask","later Sunday")
		if reach_table(c):
			var before:int = c.life.minutes
			var coins:int = c.life.coins
			c.request("sun_pick2" if pay_id=="sun_split" else "sun_pick1")
			c.request(pay_id)
			var split:bool = pay_id=="sun_split"
			check(c.life.coins==coins-(8 if split else 0) and c.shift.money==(20 if split else 8),"balance "+pay_id)
			check(c.life.minutes==before+(12 if split else 15) and c.life.souvenirs.coffee_date.bubu==("cake" if split else "coffee"),"matching orders and time")
			c.request("sun_leave")
			check(c.life.place=="street" and not c.life.souvenirs.coffee_date.shared,"optional sharing")
		c.free()

func history_and_light() -> void:
	var c = trial()
	var l = c.life
	# FIXTURE: both gift directions and old / malformed history.
	l.day = 7
	l.souvenirs = {"display_toy":"薄荷猫","pair_owners":{"薄荷猫":{"giver":"布布","owner":"一二","day":6}}}
	check(c.coffee.recall(c).contains("送你的薄荷猫"),"Bubu gave it")
	l.souvenirs.pair_owners["薄荷猫"] = {"giver":"一二","owner":"布布","day":6}
	check(c.coffee.recall(c).contains("你送我的薄荷猫"),"Yier gave it")
	l.souvenirs.pair_owners["薄荷猫"].day = 5
	check(not c.coffee.recall(c).contains("昨天"),"not yesterday")
	l.souvenirs.pair_owners = false
	check(not c.coffee.recall(c).contains("薄荷猫"),"legacy gift")
	l.place = "night"
	l.start_weekend()
	l.flags.weekend = true
	l.minutes = 1079
	check(not c.flat.night_light(l),"17:59")
	l.minutes = 1080
	check(c.flat.night_light(l),"18:00")
	l.flags.clear()
	l.day = 1
	check(c.flat.night_light(l),"workday home")
	l.minutes = 1050
	check(not c.flat.night_light(l),"early shift home at 17:30")
	for lane in [5.565,6.688]:
		var spacing := INF
		for step in 101:
			var u := step*.01
			var a:Vector2 = c.mall.step_position(lane,u,true)
			spacing = minf(spacing,a.distance_to(c.mall.step_position(lane,u,false)))
		check(spacing>75.,"separate escalator steps throughout")
	c.mall.machine.handoff()
	check(c.mall.machine.cheer_line(c,true).contains("我来"),"handoff visible before drop")
	c.mall.machine.drop()
	check(not c.mall.machine.swapped,"cheer cleared by drop")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("sunday-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	visit()
	branches()
	history_and_light()
	print("SUNDAY ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
