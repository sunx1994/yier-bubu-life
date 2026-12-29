extends "res://tests/morning_lunch.gd"
## Only the shortcut changes the day in the playable path. Other fixtures exercise edge cases.
func afternoon():
	var c = office()
	c.life.day = 2
	c.life.work = 2
	c.life.minutes = 851
	c.life.flags.rain_day = true
	return c

func rain_edges() -> void:
	var c = trial()
	act(c,"wake_pair")
	check(not c.rain_contact() and not c.life.flags.has("rain_day"),"no Tuesday on Monday")
	c.free()
	c = trial()
	c.life.day = 9
	act(c,"wake_pair")
	check(c.life.flags.has("rain_day") and not c.rain_contact(),"natural Tuesday")
	for id in ["wash","out","leave_alone"]: act(c,id)
	check(not c.shift.active and c.life.place=="street","alone keeps the old trip")
	c.free()
	c = afternoon()
	key(c,KEY_TAB)
	c.request("pair_order")
	key(c,KEY_TAB)
	check(c.shift.order=="pickup" and not c.can_promise(),"no double booking a delivery")
	c.request("rain_message")
	key(c,KEY_1)
	key(c,KEY_P)
	check(not c.rain_waiting(),"blocked answer")
	key(c,KEY_TAB)
	c.request("pair_cancel")
	c.request("pair_meet")
	key(c,KEY_TAB)
	check(c.shift.meet=="booked" and not c.can_promise(),"office meeting respected")
	c.request("pair_unbook")
	check(c.can_promise(),"free after cancellation")
	c.request("rain_message")
	key(c,KEY_2)
	check(c.can_promise() and c.life.flags.get("rain_answer")=="rain_later","defer")
	key(c,KEY_3)
	key(c,KEY_1)
	key(c,KEY_P)
	check(not c.rain_waiting() and c.life.flags.get("rain_answer")=="rain_home","at home reply final")
	c.free()
	c = afternoon()
	c.request("rain_message")
	key(c,KEY_2)
	key(c,KEY_P)
	c.life.place = "street"
	c.life.flags.off = true
	c.life.position = c.SHELTER
	c.life.minutes = c.shift.end(c.life)+c.shift.GRACE
	c.shift.feet = c.Shift.CAFE
	c.sync_camera()
	c.request("rain_message")
	key(c,KEY_1)
	key(c,KEY_P)
	tick(c,2)
	check(c.rain_scene=="meet","a delayed reply is valid through the last minute")
	key(c,KEY_E)
	key(c,KEY_ESCAPE)
	c.life.minutes += 1
	tick(c,2)
	check(c.shared_rain() and c.shift.meet=="met","no expiry after meeting")
	c.free()
	for why in ["cancelled","missed","borrowed"]:
		c = afternoon()
		c.request("rain_message")
		key(c,KEY_1)
		key(c,KEY_P)
		check(c.rain_waiting(),"agreed")
		c.life.place = "street"
		c.life.flags.off = true
		c.life.position = c.Shift.CAFE+Vector2(0,64)
		check(not c.at_shelter(),"finish crossing first")
		c.life.position = c.SHELTER-Vector2(392,0)
		c.shift.feet = c.Shift.CAFE
		c.sync_camera()
		c.request("rain_pick")
		check(c.has_route and c.life.flags.get("rain_umbrella")=="borrowed","no soft lock without umbrella")
		match why:
			"cancelled":
				c.request("rain_message")
				c.request("rain_cancel")
				key(c,KEY_P)
			"missed":
				c.life.minutes = c.shift.end(c.life)+c.Shift.GRACE+1
			"borrowed":
				tick(c,360)
				check(c.rain_scene=="meet","arrived with a loan")
				key(c,KEY_ESCAPE)
		tick(c,2)
		check(not c.has_route and not c.rain_waiting() and c.life.panel=="" and c.shift.meet!="met","no phantom meeting after "+why)
		c.free()

func rainy_day(c) -> void:
	var l = c.life
	for id in ["rain_start","wash","rain_take","rain_take","out"]: act(c,id)
	check(l.day==2 and l.minutes==470 and l.flags.get("rain_umbrella")=="home","one umbrella, no cost")
	if not reach(c,"leave_pair",func(): return l.place=="street"): return
	if not reach(c,"guide",func(): return l.place=="lobby"): return
	if not reach(c,"lift",func(): return l.place=="office"): return
	check(not c.rain_contact(),"not yet")
	if not reach(c,"work",func(): return l.work==1): return
	if not reach(c,"meeting",func(): return l.flags.has("meeting")): return
	if not reach(c,"lunch",func(): return l.flags.has("lunch")): return
	if not reach(c,"work",func(): return l.work==2): return
	var before := take(c)
	key(c,KEY_P)
	key(c,KEY_4)
	check(c.phone.page=="rain","rain inbox")
	key(c,KEY_1)
	key(c,KEY_3)
	key(c,KEY_ESCAPE)
	key(c,KEY_1)
	check(c.phone.page=="chat","normal chat")
	key(c,KEY_P)
	key(c,KEY_TAB)
	c.request("pair_meet")
	check(not c.shift.brown and c.rain_waiting() and c.shift.meet=="none" and l.minutes==before[2],"no races or extra charge")
	key(c,KEY_F2)
	check(c.slot.exists(),"save agreement through F2")
	c.cancel_rain()
	key(c,KEY_F3)
	check(c.life!=l and c.rain_waiting(),"resume agreement through F3")
	key(c,KEY_P)
	key(c,KEY_4)
	check(c.phone.page=="rain" and c.life.flags.get("rain_answer")=="rain_yes","phone history on restored agreement")
	key(c,KEY_P)
	l = c.life
	if not reach(c,"director",func(): return l.panel=="boss"): return
	if not reach(c,"team",func(): return l.flags.has("team")): return
	if not reach(c,"work",func(): return l.work==3): return
	if not reach(c,"leave",func(): return l.place=="street"): return
	check(l.coins==before[3]+100 and c.shift.money==0 and c.suggested()=="rain_pick","salary and pickup")
	if not reach(c,"rain_pick",func(): return c.rain_scene=="meet"): return
	check(l.position.distance_to(c.Shift.CAFE)<127 and not c.has_route and not c.slot.allowed(c,false),"real walk to shelter")
	var when:int = l.minutes
	for k in [KEY_TAB,KEY_P,KEY_F3]: key(c,k)
	check(c.phone.page=="" and c.rain_scene=="meet" and c.life==l,"isolated scene")
	key(c,KEY_E)
	check(c.shared_rain() and c.breakfast.accompanied and l.minutes==when,"share")
	key(c,KEY_ESCAPE)
	check(c.shared_rain() and c.slot.write(c) and c.slot.read_into(c) and c.shared_rain(),"manual walk after restore")
	l = c.life
	if not reach(c,"rain_walk",func(): return l.place=="night"): return
	check(c.can_dry() and c.shift.meet=="home" and l.coins==before[3]+100,"home no second payment")
	c.request("rain_dry")
	key(c,KEY_ESCAPE)
	check(c.can_dry() and not l.souvenirs.has("last_rain"),"can retry without reward")
	c.request("rain_dry")
	key(c,KEY_E)
	check(c.rain_scene=="tea","tea awaits player")
	key(c,KEY_E)
	key(c,KEY_E)
	c.request("rain_dry")
	check(not c.can_dry() and l.souvenirs.get("last_rain",{}).get("day")==2 and c.rain_scene=="","one souvenir")
	check(c.flat.sofa_open(c).contains("肩膀") and c.slot.write(c) and c.slot.read_into(c),"remember on sofa and disk")
	var resumed = trial()
	key(resumed,KEY_F3)
	check(resumed.life.place=="night" and resumed.shared_rain() and not resumed.can_dry() and resumed.flat.sofa_open(resumed).contains("肩膀"),"continue after returning to launcher")
	resumed.free()
	l = c.life
	for id in ["sleep","next","wake_pair"]: act(c,id)
	check(l.day==3 and not l.flags.has("rain_day") and not c.rain_contact() and not c.shared_rain() and l.souvenirs.last_rain.day==2,"Wednesday reset, memory retained")

func run() -> void:
	folder = OS.get_temp_dir().path_join("rain-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	rain_edges()
	var c = trial()
	rainy_day(c)
	c.free()
	print("RAIN ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
