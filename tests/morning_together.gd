extends "res://tests/morning_plans.gd"

func separate() -> void:
	var c = isolated()
	key(c,KEY_E)
	tick(c,390)
	check(c.breakfast.active,"E wakes both")
	var pet = c.Family.new(c.life)
	pet.command(c.life,"adopt")
	var plot = c.Garden.new(c.life)
	plot.command(c,"go")
	for id in ["wash","out","leave_alone","guide","lift","work"]: act(c,id)
	tick(c,900)
	check(c.life.place=="office" and c.life.work==1 and not c.shift.active,"solo shift")
	var before = c.slot.snapshot(c)
	check(before.v==3 and c.slot.write(c),"old style solo save")
	c.free()
	c = isolated()
	check(c.slot.read_into(c),"read solo")
	var office = c.room_pos
	key(c,KEY_TAB)
	check(c.alone(),"visit Bubu")
	var old = c.breakfast.needs[0]
	key(c,KEY_1)
	tick(c,850)
	check(c.breakfast.needs[0]>old,"breakfast")
	var full = c.breakfast.needs[0]
	for k in [KEY_1,KEY_I,KEY_2,KEY_3]:
		key(c,k)
		tick(c,650)
	check(c.breakfast.needs[0]==full,"no duplicate meals")
	check(c.Looks.read(c.life)[1]!=c.Looks.ORIGINAL,"change Bubu")
	check(c.Family.new(c.life).fed(1),"fed pet")
	check(c.Garden.new(c.life).level(0)==2,"watered")
	check(c.slot.write(c),"save Bubu")
	c.free()
	c = isolated()
	check(c.slot.read_into(c) and c.alone(),"restore perspective")
	key(c,KEY_TAB)
	check(c.room_pos==office and c.life.work==1 and not c.alone(),"same desk")
	for k in [KEY_TAB,KEY_P,KEY_E,KEY_E]: key(c,k)
	tick(c,550)
	check(c.shift.brown and c.shift.meet=="booked","dispatch")
	c.request("pair_order")
	key(c,KEY_TAB)
	check(c.shift.order=="pickup" and not c.shift.brown and c.slot.write(c),"keep order")
	c.free()

func eat(c,shop:String,slot_index:int,mode:int) -> void:
	var l = c.life
	var s = c.store
	var before := Vector2i(l.coins,c.shift.money)
	var fee:int = s.dinner.price(c,slot_index)
	act(c,"rack"+str(slot_index))
	act(c,"cash")
	tick(c,480)
	check(l.panel=="duo_bill",shop+" bill")
	if l.panel!="duo_bill": return
	key(c,KEY_1+slot_index)
	key(c,KEY_1)
	key(c,KEY_BACKSPACE)
	for i in mode: key(c,KEY_P)
	var due := Vector2i(fee*2,0) if mode==0 else Vector2i(fee,fee) if mode==1 else Vector2i(0,2*fee)
	check(s.dinner.split(c)==due,"quantity and payer")
	if c.shift.money<due.y:
		key(c,KEY_E)
		check(l.panel=="duo_bill" and l.coins==before.x,"refuse insufficient")
		c.shift.money = 100
		before.y = 100
	key(c,KEY_E)
	key(c,KEY_E)
	tick(c,380)
	check(Vector2i(l.coins,c.shift.money)==before-due and l.flags.has("paid_"+shop),"charge once")
	c.request("seat")
	for i in 3000:
		tick(c,1)
		if l.panel=="duo_table": break
	check(l.panel=="duo_table" and s.pal.feet.distance_to(s.seat_peer())<.17,shop+" both seated")
	if l.panel!="duo_table":
		print(c.room_pos,s.pal.feet,c.animation,s.dinner.gathering,l.panel)
		return
	key(c,KEY_F)
	key(c,KEY_T)
	key(c,KEY_E)
	check(l.panel=="" and not l.flags.has("paid_"+shop),"leave")
	tick(c,10)

func before_office() -> void:
	var c = isolated()
	for id in ["wake","wash","out","leave_alone"]: act(c,id)
	key(c,KEY_TAB)
	check(c.alone() and c.life.place=="street","Tab before work")
	check(c.slot.write(c) and c.slot.read_into(c) and c.alone(),"Bubu at home before work")
	key(c,KEY_E)
	tick(c,530)
	check(c.shift.brown and c.slot.write(c) and c.slot.read_into(c),"restore courier before work")
	key(c,KEY_TAB)
	check(not c.shift.brown,"return to Yier's commute")
	act(c,"guide")
	act(c,"lift")
	key(c,KEY_TAB)
	check(c.life.place=="office" and c.shift.brown,"switch after elevator")
	c.free()

func evening_meal() -> void:
	var c = isolated()
	for id in ["wake_pair","wash","out","leave_pair","guide","lift","pair_switch","pair_order","pair_pick","pair_drop","pair_meet","pair_switch","work","meeting","lunch","work","director","team","work","leave"]: act(c,id)
	check(c.shift.meet=="met" and c.shift.money==18,"meet after delivery")
	c.store.enter_store(c,"bakery")
	eat(c,"bakery",1,2)
	c.store.leave(c)
	check(c.shift.money==4 and c.slot.write(c) and c.slot.read_into(c) and c.shift.money==4,"spent earnings survive")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("together-%d"%Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	separate()
	before_office()
	evening_meal()
	var c = saturday_pair()
	c.life.coins=200
	for kind in ["bakery","cafe","snackbar","restaurant"]:
		c.store.enter_store(c,kind)
		tick(c,35)
		eat(c,kind,1,1)
		if kind=="bakery":
			check(c.life.needs[0]>50 and c.breakfast.needs[0]>42,"both ate")
			eat(c,kind,1,0)
			eat(c,kind,2,2)
		c.store.leave(c)
	c.free()
	print("TOGETHER ",checks," checks, ",failures," failures")
	quit(int(failures>0))
