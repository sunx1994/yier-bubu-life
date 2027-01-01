extends "res://tests/morning_worldtrip.gd"
const Club = preload("res://scripts/morning/nightlife/evening.gd")

func replay_night(src:String) -> void:
	var c = isolated()
	for suffix in ["",".auto"]:
		c.slot.source = src.path_join("pair.bin"+suffix)
		check(c.slot.read_into(c),"read "+suffix)
		var rec := Club.new(c.life).rec
		check(rec.songs==1 and rec.grills==1 and rec.duck==2 and rec.best.max()>75,"receipts")
		check(c.had_wine() and c.life.place=="street" and not c.can_motor(),"safe landing")
		var page = Club.Book.clean(c.life).days[6]
		check(page.karaoke.size()==4 and page.bbq.size()==4,"diary")
	c.album = src.path_join("photos")
	c.memories.browse(c.album)
	check(c.memories.names.size()==2,"two photos")
	for i in 2:
		check(c.memories.picture!=null,"read album")
		c.memories.turn(1)
	c.free()

func weekday_club() -> void:
	var c = isolated()
	for id in ["wake_pair","wash","out","leave_pair"]:
		act(c,id)
	key(c,KEY_K)
	check(not c.club,"no missed work")
	for id in ["guide","lift","work","pair_switch","pair_order","pair_pick","pair_drop","pair_meet","pair_switch","meeting","lunch","work","director","team","work","leave"]:
		act(c,id)
	tick(c,30)
	check(c.can_club() and c.shift.meet=="met","after work together")
	if c.can_club():
		var cash:int = c.life.coins
		var other:int = c.shift.money
		for code in [KEY_K,KEY_B,KEY_N,KEY_O,KEY_1,KEY_E,KEY_K]: key(c,code)
		check(c.life.coins==cash-4 and c.shift.money==other and not c.club,"order direct, two wallets")
		check(c.can_transit() and c.offer_ride(),"ordinary return")
		act(c,"guide")
		check(c.life.place=="night","home after snacks")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("club-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	var args := OS.get_cmdline_user_args()
	if args.size()==2 and args[0]=="replay":
		replay_night(args[1])
		print("NIGHT REPLAY ",checks," checks, ",failures," failures")
		quit(int(failures!=0))
		return
	var c = saturday_pair()
	tick(c,30)
	var l = c.life
	check(c.slot.write(c) and c.slot.read_into(c),"old pair save")
	c.start_profiles()
	c.save_action("load")
	l = c.life
	check(c.can_club(),"entry")
	key(c,KEY_K)
	if not c.club:
		quit(1)
		return
	key(c,KEY_B)
	key(c,KEY_K)
	check(not c.club and l.coins==50 and l.minutes==470,"cancel free")
	key(c,KEY_K)
	var s = c.club
	var writable:String = c.slot.path
	c.slot.path = folder.path_join("missing/invalid.bin")
	for code in [KEY_1,KEY_2,KEY_3,KEY_TAB,KEY_M,KEY_E]: key(c,code)
	check(s.save_failed and l.panel=="nightlife","failed autosave keeps scene and warns")
	c.slot.path = writable
	c.evening_checkpoint()
	check(not s.save_failed and l.coins==44,"retry without duplicate charge")
	check(s.stage=="sing" and s.group().size()==5 and s.lead==0 and s.song==1,"choose song")
	check(l.coins==44 and l.minutes==1105,"ticket once")
	key(c,KEY_PAUSE)
	tick(c,120)
	check(s.age==0.,"pause")
	key(c,KEY_PAUSE)
	key(c,KEY_SPACE)
	check(s.next==0,"no early point")
	for j in 1400:
		if s.stage=="result": break
		if s.next<s.chart.size() and not s.holding and s.beat()>=s.chart[s.next][0]: key(c,KEY_SPACE)
		tick(c,1)
	check(s.stage=="result" and s.score==100 and s.combo==18,"holds and combo")
	check(s.rec.best==[0,100],"best per song")
	key(c,KEY_B)
	key(c,KEY_E)
	key(c,KEY_H)
	key(c,KEY_D)
	check(s.served==0 and l.coins==35,"raw blocked")
	for face in 2:
		tick(c,520)
		for i in 3:
			key(c,KEY_1+i)
			check(s.grill[i].warm,"help")
			key(c,KEY_E if not face else KEY_D)
	check(s.served==3 and s.rec.grills==1 and s.stage=="table","share")
	for code in [KEY_O,KEY_1,KEY_1,KEY_6,KEY_6,KEY_E]: key(c,code)
	check(s.rec.duck==2 and s.orders[5]==1 and l.coins==22,"repeat and cap wine")
	key(c,KEY_K)
	check(not c.club and c.had_wine() and not c.can_motor(),"no driving")
	c.request("bike")
	check(not c.City.bikes(l),"no rental")
	tick(c,30)
	c.free()
	c = isolated()
	c.start_profiles()
	c.save_action("load")
	l = c.life
	check(l.coins==22 and c.had_wine(),"automatic save")
	var page:Dictionary = Club.Book.clean(l).days.get(6,{})
	check(page.get("karaoke")==[1,0,100] and page.get("bbq")==[3,2,1],"diary read")
	key(c,KEY_K)
	if c.club:
		s = c.club
		check(s.song==1 and s.rec.duck==2,"memory")
		l.coins = 0
		key(c,KEY_E)
		check(s.stage=="invite" and l.coins==0,"insufficient")
		l.coins = 50
		l.minutes = 1430
		key(c,KEY_E)
		check(s.stage=="invite" and l.coins==50,"late")
		l.minutes = 1200
		key(c,KEY_E)
		tick(c,241)
		key(c,KEY_K)
		check(s.rec.songs==1 and s.rec.best[1]==100,"early exit")
	else: check(false,"reentry")
	l.souvenirs.nightlife = {"best":[-1,"bad"],"wine":"bad","last":{}}
	check(Club.new(l).rec==Club.BASE,"invalid fields")
	c.free()
	path = folder.path_join("work.bin")
	weekday_club()
	print("NIGHT ",checks," checks, ",failures," failures")
	quit(int(failures!=0))
