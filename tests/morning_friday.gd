extends "res://tests/morning_grocery.gd"
## Isolated weekday fixtures. The matching play script always starts at F5.
func play(c,id:String,n:=600) -> void:
	c.request(id)
	tick(c,n)

func film_run(index:int,sharing:bool) -> void:
	var c = gate(5,sharing)
	var l = c.life
	check(c.friday.scene=="invite","automatic invitation")
	play(c,"fri_early",1020)
	check(c.at_screen() and c.shift.meet=="met","arrived at cinema walking together")
	if not c.at_screen():
		print(l.flags)
		c.free()
		return
	play(c,"cash",1400)
	check(l.panel=="tickets","original tickets")
	play(c,"pick"+str(index))
	check(l.flags.get("ticket")==index and l.coins==138,"ticket once")
	if sharing: play(c,"popcorn")
	play(c,"verify")
	check(l.flags.has("checked"),"verified")
	play(c,"seat")
	check(c.friday.scene=="ready" and c.store.pal.feet.distance_to(c.store.seat_peer())<.15,"both seated")
	var until:int = l.minutes
	check(not c.slot.allowed(c,false),"no saves during screening")
	play(c,"fri_begin",90)
	key(c,KEY_ESCAPE)
	var at:float = c.friday.elapsed_film
	tick(c,100)
	key(c,KEY_F2)
	key(c,KEY_TAB)
	key(c,KEY_P)
	c.request("shop_exit")
	check(at>0 and c.friday.stopped and c.friday.elapsed_film==at and c.phone.page=="" and l.place=="store","pause and input isolation")
	key(c,KEY_ESCAPE)
	tick(c,283)
	check(until<=1110 and not l.flags.has("cinema") and l.minutes==1110,"wait until show, no early reward")
	if sharing:
		check(c.friday.scene=="offer","share mid film")
		play(c,"fri_take",12)
		c.request("fri_more")
		check(c.friday.shared=="take","one paw at a time")
		tick(c,198)
		play(c,"fri_more",210)
		play(c,"fri_watch",522)
	else: tick(c,420)
	check(c.friday.scene=="credits" and l.flags.has("cinema") and l.minutes==1200,"film ended")
	check(l.coins==(133 if sharing else 138) and c.shift.money==18,"no double charge")
	check(c.Screening.memory(l).share==("both" if sharing else ""),"snack choice")
	c.request("fri_begin")
	check(l.minutes==1200 and c.friday.scene=="credits","no duplicate reward")
	play(c,"fri_home",1470)
	check(c.film_at_home(),"home with souvenir")
	c = cold(c)
	l = c.life
	check(c.film_at_home() and l.coins==(133 if sharing else 138),"cold load after show")
	var budget := take(c)
	play(c,"fri_sofa",710)
	key(c,KEY_ESCAPE)
	check(take(c)==budget and c.film_at_home() and c.Screening.memory(l).answer=="","chat is optional")
	play(c,"fri_sofa",710)
	play(c,"fri_us",289)
	play(c,"fri_keep",114)
	check(c.friday.scene=="souvenir" and take(c)==budget,"ticket preview, no extra reward")
	play(c,"fri_put",114)
	check(c.Screening.memory(l).get("answer")=="us" and not c.film_at_home(),"saved response")
	c = cold(c)
	var m:Dictionary = c.Screening.memory(c.life)
	check(m.get("answer")=="us" and m.get("film")==index and not c.film_at_home(),"cold recall")
	act(c,"sleep")
	act(c,"next")
	act(c,"wake_pair")
	check(c.life.day==6 and not c.life.flags.has("film_offer") and c.note.contains("旁边"),"Saturday reply")
	check(not c.on_date() and not c.at_gate(),"regular weekend")
	c.free()

func invite_rules() -> void:
	for d in [1,2,3,4]:
		var other = gate(d)
		other.request("fri_ask")
		check(other.friday.scene=="","weekday unchanged")
		other.free()
	var c = gate(5,false)
	key(c,KEY_ESCAPE)
	var l = c.life
	var original:int = l.minutes
	check(c.shift.meet=="none" and c.at_gate() and not c.on_date(),"later, no automatic adoption")
	c.shift.active = false
	c.request("fri_ask")
	check(c.friday.scene=="","alone")
	c.shift.active = true
	l.flags.partner = 2
	c.request("fri_ask")
	check(c.friday.scene=="" and c.store.pal.who(l)==2,"colleague not displaced")
	l.flags.erase("partner")
	c.shift.order = "deliver"
	c.request("fri_ask")
	check(c.friday.scene=="" and c.shift.order=="deliver","do not interrupt deliveries")
	c.shift.order = "paid"
	act(c,"fri_ask")
	c.request("fri_no")
	tick(c,180)
	check(not c.at_gate() and c.friday.scene=="" and c.shift.meet=="none" and l.minutes==original and l.coins==150,"decline without penalties")
	c.free()

func reschedule() -> void:
	var c = gate(12)
	c.request("fri_early")
	c.stop_route()
	check(c.on_date() and c.at_screen()==false and c.life.coins==150,"cancel route without purchasing")
	c = cold(c)
	check(c.cinema_date() and c.life.flags.screening==1110,"resume interrupted date")
	play(c,"fri_go",1120)
	var l = c.life
	check(c.at_screen(),"resume walk")
	if not c.at_screen():
		c.free()
		return
	l.coins = 11
	play(c,"cash",1280)
	play(c,"pick0")
	check(l.coins==11 and not l.flags.has("ticket"),"insufficient funds")
	l.coins = 17
	play(c,"cash",1280)
	play(c,"pick0")
	play(c,"verify")
	play(c,"seat")
	c.request("fri_snack")
	tick(c,480)
	check(l.coins==0 and l.flags.has("popcorn"),"can return for snack after check")
	l.minutes = 1111
	play(c,"seat")
	c.request("fri_begin")
	check(c.friday.scene=="ready" and not l.flags.has("cinema") and l.minutes==1111,"missed early show")
	key(c,KEY_1)
	check(l.flags.screening==1230 and l.coins==0,"reschedule keeps ticket")
	tick(c,90)
	play(c,"fri_begin",419)
	check(c.friday.scene=="offer" and l.minutes==1230,"late show")
	key(c,KEY_ESCAPE)
	tick(c,571)
	check(c.friday.scene=="credits" and l.minutes==1320 and c.Screening.memory(l).get("share")=="","decline snack")
	key(c,KEY_ESCAPE)
	act(c,"seat")
	check(l.minutes==1320 and l.coins==0,"cannot repeat screening")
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
		duo.life.day = 5
		duo.life.minutes = 1050
		duo.life.work = 3
		duo.life.flags.wash = true
		duo.shift.active = true
		duo.request("pair_meet")
		act(duo,"leave")
		play(duo,"fri_early",1020)
		play(duo,"cash",1400)
		for id in ["pick0","popcorn","verify","seat"]: play(duo,id)
		play(duo,"fri_begin",60)
		check(duo.friday.scene=="playing","projector running")
		var elapsed:float = duo.friday.elapsed_film
		var before := take(duo)
		press_launcher(KEY_F1)
		await process_frame
		await process_frame
		check(app.active==-1 and not duo.is_inside_tree(),"pause to selector")
		press_launcher(KEY_1)
		await process_frame
		await process_frame
		check(app.morning==duo and duo.friday.scene=="playing" and duo.friday.elapsed_film==elapsed and take(duo)==before,"F1 restores film position and clock")
		tick(duo,371)
		play(duo,"fri_give",192)
		check(duo.friday.first=="give" and duo.friday.shared=="give","Yier offers first")
		play(duo,"fri_more",192)
		play(duo,"fri_watch",461)
		check(duo.friday.scene=="credits" and duo.Screening.memory(duo.life).get("share")=="both","Bubu reciprocates")
	app.free()

func run() -> void:
	await resume_handoff()
	invite_rules()
	reschedule()
	film_run(1,true)
	film_run(0,false)
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("FRIDAY ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
