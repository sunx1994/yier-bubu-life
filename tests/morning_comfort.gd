extends "res://tests/morning_grocery.gd"
## Detached fixtures for branching, cancellation and cold loads. The parallel play
## script starts from the chooser with real clicks and no fixture state.
func ready_at_home(day:=4):
	var c = gate(day)
	check(reach(c,"guide",func(): return c.life.place=="night" and c.timer<=0),"both arrive home")
	return c

func boundaries() -> void:
	for day in [1,2,3,5]:
		var other = gate(day)
		other.request("care_ask")
		check(not other.thursday() and other.care.scene=="","no Thursday action on "+str(day))
		other.free()
	var c = gate(4,false)
	c.shift.order = "pickup"
	c.request("care_ask")
	check(c.care.scene=="" and c.shift.meet=="none","delivery not interrupted")
	c.shift.order = "paid"
	c.life.flags.partner = 0
	c.request("care_ask")
	check(c.care.scene=="","no interruption of colleague")
	c.life.flags.erase("partner")
	c.shift.active = false
	c.request("care_ask")
	check(c.care.scene=="" and c.shift.meet=="none","solo commute unchanged")
	c.shift.active = true
	c.request("care_ask")
	check(c.care.scene=="gate" and c.shift.meet=="met","ask at gate without booking")
	var now:int = c.life.minutes
	c.request("care_walk")
	check(c.care.scene=="gate","input before the reply is ignored")
	for code in [KEY_F2,KEY_F3,KEY_R,KEY_H,KEY_TAB,KEY_P]:
		key(c,code)
	check(c.phone.page=="" and not c.shift.brown and c.ride==null and c.stroll==null and not c.slot.allowed(c,false),"gate modal")
	key(c,KEY_ESCAPE)
	check(c.check_in() and not c.life.flags.has("care_asked") and c.life.minutes==now,"gate can be cancelled")
	act(c,"care_ask")
	key(c,KEY_2)
	check(c.care.scene=="" and c.offer_ride() and c.offer_stroll() and not c.has_route and c.life.minutes==now,"stay for other plans")
	c = cold(c)
	check(c.life.flags.get("care_asked",false) and not c.check_in(),"conversation survives load")
	c.free()

func signals() -> void:
	var c = gate(4)
	check(c.Care.feeling(c)=="walked","coffee delivery")
	c.shift.order = "none"
	check(c.Care.feeling(c)=="easy","no imaginary tiredness")
	c.shift.order = "cancelled"
	check(c.Care.feeling(c)=="easy","cancelled is not expired")
	c.breakfast.needs[0] = 20
	check(c.Care.feeling(c)=="hungry","hungry")
	c.breakfast.needs[1] = 23
	check(c.Care.feeling(c)=="sleepy","exhausted")
	c.shift.meet = "missed"
	check(c.Care.feeling(c)=="missed_meet","missed meeting")
	c.shift.order = "expired"
	check(c.Care.feeling(c)=="missed_order","expired order")
	c.life.souvenirs.last_care = {"day":4,"water":3}
	check(c.Care.memory(c.life).is_empty(),"ignore incomplete optional memory")
	c.free()

func late_home() -> void:
	for failed_delivery in [true,false]:
		var c = gate(4,false)
		c.shift.order = "deliver" if failed_delivery else "none"
		c.shift.meet = "none" if failed_delivery else "booked"
		c.life.minutes = c.shift.end(c.life)+c.Shift.GRACE+1
		c.shift.reconcile(c)
		check(not c.check_in(),"late return does not force a gate meeting")
		reach(c,"guide",func(): return c.life.place=="night" and c.timer<=0)
		act(c,"care_sit")
		var expected := "missed_order" if failed_delivery else "missed_meet"
		check(c.care.scene=="sit" and c.care.mood==expected,"missed event remembered at home")
		act(c,"care_listen")
		check(c.care.lines(c)[1].contains("尽力" if failed_delivery else "告诉我"),"listen to the actual concern")
		c.free()

func cancel_evening() -> void:
	var c = ready_at_home()
	var before := take(c)
	var stats:Array = c.breakfast.needs.duplicate()
	c.request("care_sit")
	key(c,KEY_ESCAPE)
	check(c.phase==c.Phase.FREE and c.care.scene=="" and c.can_sit(),"cancel walking")
	act(c,"care_sit")
	check(c.care.scene=="sit" and c.room_pos.distance_to(c.Flat.SPOTS.relax)<.1 and c.bubu.distance_to(c.Evening.COUCH)<.1,"land at two sofa spots")
	c.request("care_near")
	check(c.care.scene=="sit","no forced contact")
	for cmd in ["care_listen","care_water","care_pass","care_cover","care_near"]: act(c,cmd)
	check(c.care.scene=="rest","lean after consent")
	key(c,KEY_ESCAPE)
	check(c.can_sit() and take(c)==before and c.breakfast.needs==stats and c.Care.memory(c.life).is_empty(),"no time, reward or memory from cancellation")
	c.life.flags.ingredient = "hand"
	c.request("care_sit")
	check(c.phase==c.Phase.FREE and not c.can_sit(),"do not lose egg")
	c.life.flags.erase("ingredient")
	act(c,"night_sofa")
	check(c.life.flags.has("relax") and not c.can_sit() and c.Care.memory(c.life).is_empty(),"ordinary sofa remains available, no second rest")
	c.free()

func evening_run(mode:String) -> void:
	var c = gate(11 if mode=="quiet" else 4)
	act(c,"care_ask")
	key(c,KEY_1)
	tick(c,50)
	check(c.has_route and c.life.flags.has("care_slow") and c.care.scene=="","guide only on chosen route")
	c.stop_route()
	check(reach(c,"guide",func(): return c.life.place=="night" and c.timer<=0),"resume interrupted walk")
	if mode=="sleepy": c.breakfast.needs[1] = 19
	var start:int = c.life.minutes
	var energy:int = c.breakfast.needs[1]
	key(c,KEY_TAB)
	act(c,"care_sit")
	check(c.care.scene=="sit" and not c.lead_bubu,"Yier takes initiative")
	if mode=="quiet":
		key(c,KEY_3)
	else:
		act(c,"care_listen")
		if mode!="listen":
			act(c,"care_water")
			key(c,KEY_E)
			key(c,KEY_E)
			key(c,KEY_F3)
			c.request("night_bed")
			check(c.care.scene=="sip" and c.life.minutes==start and not c.slot.allowed(c,true),"one handoff, other actions blocked")
			tick(c,222)
		c.request("care_cover")
	tick(c,128)
	var near:bool = mode=="lean"
	if mode in ["quiet","sleepy"]:
		c.request("care_near")
		check(c.care.scene=="cover" and not c.care.close and c.care.options()==["care_quiet"],"respect quiet")
	act(c,"care_near" if near else "care_quiet")
	key(c,KEY_E)
	key(c,KEY_E)
	tick(c,165)
	var m:Dictionary = c.Care.memory(c.life)
	check(c.life.flags.has("relax") and c.life.minutes==start+20 and c.breakfast.needs[1]==mini(100,energy+15),"single sofa cost "+mode)
	check(m.get("heard")==(mode!="quiet") and m.get("close")==near and m.get("water")==(mode in ["lean","sleepy"]),"choice memory "+mode)
	check(c.life.coins==150 and c.shift.money==18,"no charge")
	c = cold(c)
	act(c,"care_done")
	act(c,"care_sit")
	check(c.care.scene=="" and c.Care.memory(c.life)==m and c.life.minutes==start+20,"cold restore cannot replay")
	act(c,"sleep")
	act(c,"next")
	act(c,"wake_pair")
	check(c.life.day%7==5 and not c.life.flags.has("care_asked") and not c.life.flags.has("care_slow") and not m.is_empty() and c.note.contains(c.Care.morning(m)),"Friday memory "+mode)
	c.free()

func press_launcher(code:Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func resume_handoff() -> void:
	var app = load("res://launcher.tscn").instantiate()
	app.get_node("Session").child_entered_tree.connect(func(game):
		if game.scene_file_path=="res://morning.tscn":
			game.slot.path = path
			game.album = path+".album"
	)
	root.add_child(app)
	await process_frame
	await process_frame
	press_launcher(KEY_1)
	var until := Time.get_ticks_msec()+15000
	while app.morning==null and Time.get_ticks_msec()<until: await process_frame
	var duo = app.morning
	check(duo!=null,"launcher opens 2D")
	if duo!=null:
		duo.testing = true
		duo.set_process(false)
		duo.life.place = "office"
		duo.life.day = 4
		duo.life.minutes = 1050
		duo.life.work = 3
		duo.life.flags.wash = true
		duo.shift.active = true
		duo.request("pair_meet")
		act(duo,"leave")
		reach(duo,"guide",func(): return duo.life.place=="night" and duo.timer<=0)
		act(duo,"care_sit")
		act(duo,"care_water")
		duo.request("care_pass")
		tick(duo,54)
		check(duo.care.scene=="sip","handoff in progress")
		var age:float = duo.care.age
		var before := take(duo)
		press_launcher(KEY_F1)
		await process_frame
		await process_frame
		check(app.active==-1 and not duo.is_inside_tree(),"pause to selector")
		press_launcher(KEY_1)
		await process_frame
		await process_frame
		check(app.morning==duo and duo.care.scene=="sip" and duo.care.age==age and take(duo)==before,"F1 keeps the same cup and clock")
	app.free()

func run() -> void:
	await resume_handoff()
	boundaries()
	signals()
	late_home()
	cancel_evening()
	for mode in ["lean","quiet","sleepy","listen"]: evening_run(mode)
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("COMFORT ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
