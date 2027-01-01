extends "res://tests/morning_plans.gd"
const Deed = preload("res://scripts/morning/villa/deed.gd")

func test_buy(model:int) -> void:
	path = folder.path_join("home-%d.bin"%model)
	var c = morning()
	var l = c.life
	l.coins = Deed.COST[model]-15
	l.lease = true
	c.shift.money = 25
	l.souvenirs.nest = {"pair":["river-old.png","party-old.png"],"spot":"tv"}
	l.souvenirs.terrace = true
	l.shelf = true
	c.flat.setup(l)
	var keeps:Dictionary = l.souvenirs.nest.duplicate(true)
	check(c.slot.write(c) and c.slot.read_into(c),"pre AH slot")
	l = c.life
	c.start_profiles()
	c.save_action("load")
	l = c.life
	check(c.can_view_villa(),"can view from old file")
	key(c,KEY_F10)
	var p = c.villa
	if not p:
		check(false,"villa open")
		c.free()
		return
	var start:int = l.minutes
	if model: key(c,KEY_TAB)
	key(c,KEY_B)
	key(c,KEY_E)
	check(l.coins==Deed.COST[model]-35 and p.data.fund==20,"saving")
	check(c.slot.read_file(c,path+".auto").data.game.souvenirs.villa.fund==20,"savings auto")
	key(c,KEY_R)
	key(c,KEY_R)
	check(l.coins==Deed.COST[model]-15 and p.data.fund==0,"refund once")
	key(c,KEY_E)
	key(c,KEY_ESCAPE)
	key(c,KEY_3)
	check(p.room==2 and p.mode=="tour","inspect loft")
	key(c,KEY_E)
	key(c,KEY_E)
	check(p.mode=="confirm" and not p.data.signed,"double tap")
	key(c,KEY_K)
	check(p.mode=="tour" and l.minutes==start,"cancel")
	key(c,KEY_E)
	tick(c,36)
	key(c,KEY_E)
	check(p.mode=="pack" and p.data.kind==model and l.coins==0 and c.shift.money==10,"two wallets")
	check(l.lease and not p.data.moved and p.data.share==15,"only signed")
	check(c.slot.read_file(c,path+".auto").data.game.souvenirs.villa.signed==1,"signed auto")
	key(c,KEY_K)
	c.free()
	c = isolated()
	c.start_profiles()
	c.save_action("load")
	l = c.life
	key(c,KEY_F10)
	p = c.villa
	if not p:
		check(false,"continue move")
		c.free()
		return
	check(p.mode=="pack" and p.pick==model,"reopen on move")
	key(c,KEY_E)
	tick(c,52)
	key(c,KEY_E)
	check(p.mode=="truck","moving")
	key(c,KEY_PAUSE)
	tick(c,220)
	check(p.mode=="truck" and c.paused,"pause freezes moving van")
	key(c,KEY_PAUSE)
	tick(c,225)
	check(p.mode=="live" and p.data.moved==1 and not l.lease,"no rent")
	check(l.minutes==start+60 and c.shift.money==10,"one moving charge")
	for i in 3:
		key(c,KEY_1+i)
		check(p.room==i,"floor")
		key(c,KEY_E)
		tick(c,230)
		var cost:int = l.minutes
		key(c,KEY_E)
		check(p.data[Deed.DATES[i]]==1 and cost==l.minutes,"activity once daily")
	key(c,KEY_G)
	tick(c,75)
	key(c,KEY_E)
	check(p.stairs==-1 and p.room==1,"descending blocks actions")
	tick(c,121)
	check(p.stairs==0 and p.room==1,"downstairs")
	key(c,KEY_G)
	tick(c,200)
	check(p.room==2 and p.stairs==0,"upstairs")
	check(l.minutes==start+105 and l.souvenirs.nest==keeps and l.shelf and c.flat.expanded,"keep possessions")
	check(Deed.Journal.collect(l).days[1].villa==[model,0],"moving day kept")
	key(c,KEY_K)
	key(c,KEY_F2)
	check(c.slot.last_ok,"manual")
	key(c,KEY_F3)
	check(c.slot.last_ok and Deed.state(c.life).flowers==1 and c.life.souvenirs.nest==keeps,"read back")
	key(c,KEY_F10)
	check(c.villa and c.villa.mode=="live","permanent")
	key(c,KEY_K)
	c.life.coins = 30
	c.life.new_day()
	check(c.life.coins==30 and Deed.state(c.life).moved==1,"no rent after rollover")
	c.free()

func at_night() -> void:
	path = folder.path_join("evening.bin")
	var c = evening()
	c.slot.path = path
	var fee:int = c.shift.JOB.fee
	c.shift.order = "paid"
	c.shift.accepted = c.life.day
	c.shift.order_id = c.shift.JOB.id
	c.shift.money = fee
	c.life.coins = 240-fee
	c.life.minutes = 1380
	key(c,KEY_F10)
	if not c.villa:
		check(false,"evening entry")
		c.free()
		return
	key(c,KEY_E)
	tick(c,36)
	key(c,KEY_E)
	key(c,KEY_E)
	check(c.villa.mode=="pack" and c.villa.hint!="" and c.shift.money==0,"not enough time, keep keys")
	key(c,KEY_K)
	check(c.slot.write(c) and c.slot.read_into(c),"courier paid for house, save remains readable")
	var bad:Dictionary = c.slot.snapshot(c)
	bad.game.souvenirs.erase("villa")
	check(c.slot.decode(c,bad).is_empty(),"unexplained missing courier income still invalid")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("villa-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("limits.bin")
	var c = morning()
	var before:Dictionary = c.slot.snapshot(c)
	key(c,KEY_F10)
	for k in [KEY_F2,KEY_F3,KEY_F9,KEY_F8,KEY_U,KEY_Q,KEY_2,KEY_3,KEY_TAB,KEY_E]: key(c,k)
	check(c.villa and c.villa.mode=="tour" and c.villa.hint!="" and not c.slot.allowed(c,false),"insufficient and exclusive")
	key(c,KEY_K)
	check(c.slot.snapshot(c)==before,"preview is free")
	c.life.souvenirs.villa = {"fund":999999}
	check(Deed.state(c.life)==Deed.EMPTY,"damaged data")
	c.free()
	test_buy(0)
	test_buy(1)
	at_night()
	c = fresh(true)
	var old := take(c)
	key(c,KEY_F10)
	check(take(c)==old and not c.has_method("can_tour"),"classic independent")
	c.free()
	print("VILLA ",checks," checks, ",failures," failures.")
	quit(int(failures>0))
