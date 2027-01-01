extends "res://tests/morning_plans.gd"
const Feast = preload("res://scripts/morning/party/party.gd")

func invite_all(c):
	key(c,KEY_F9)
	var p = c.gathering
	check(p!=null and c.life.panel=="party","open at home")
	if p:
		for i in 3:
			if not p.invited(i): key(c,KEY_1+i)
		check(p.mask==7 and p.group.size()==3,"three guests")
	return p

func dinner_test(d:int,b:int,menu:int) -> void:
	var c = morning(d)
	var p = invite_all(c)
	if not p:
		c.free()
		return
	var clock:int = c.life.minutes
	var coins:int = c.life.coins
	var wallet:int = c.shift.money
	check(p.birthday==b and (b<0 or p.group[1]==b),"birthday guest in the middle")
	for i in menu: key(c,KEY_M)
	key(c,KEY_E)
	key(c,KEY_E)
	check(p.stage=="welcome" and not c.slot.allowed(c,false),"no rush or saving while hosting")
	tick(c,118)
	key(c,KEY_E)
	key(c,KEY_TAB)
	var who := b if b>=0 else 1
	check(p.stage=="gift" and p.recipient==who,"birthday or Tab")
	key(c,KEY_3)
	key(c,KEY_E)
	tick(c,55)
	key(c,KEY_E)
	check(p.stage==("candles" if b>=0 else "toast"),"cake only for birthday")
	check(c.life.minutes==clock and c.life.coins==coins,"no charge before meal")
	tick(c,45)
	key(c,KEY_E)
	check(p.stage=="dinner" and c.life.minutes==clock+45,"meal duration")
	check(c.life.coins==coins-Feast.Record.PRICE[menu] and c.shift.money==wallet,"one bill")
	for i in 3:
		key(c,KEY_T)
		check(p.speaker==p.group[i],"chat with guest")
		var reply:String = Feast.Guests.new(c.life).greeting(i)
		check(reply.contains("蜂蜜面包" if i==who else Feast.Record.MENU[menu]),"remember gift or food")
	key(c,KEY_E)
	tick(c,120)
	check(not c.gathering and c.life.panel=="" and not c.can_host(),"one party per day")
	key(c,KEY_F9)
	check(not c.gathering and c.life.minutes==clock+45,"no second charge")
	check(c.slot.write(c),"save")
	c.free()
	c = isolated()
	check(c.slot.read_into(c) and c.life.day==d and not c.can_host(),"load in fresh scene")
	check(Feast.Journal.collect(c.life).days.get(d,{}).get("party",[])==p.receipt(),"same diary entry")
	check(Feast.Record.last(c.life,who).get("visits")==1,"keepsake persisted")
	c.life.new_day()
	check(not c.life.flags.has("hosted_today") and Feast.Record.last(c.life,who).get("day")==d,"tomorrow remembers the gift but resets the bill")
	check(Feast.Guests.new(c.life).greeting(who).contains("蜂蜜面包"),"recall after midnight")
	c.free()

func guard_tests() -> void:
	var c = morning()
	check(c.slot.write(c) and c.slot.read_into(c) and not c.life.souvenirs.has("house_guests"),"pre-party save")
	var before:Dictionary = c.slot.snapshot(c)
	var p = invite_all(c)
	if p:
		for k in [KEY_F8,KEY_Q,KEY_J,KEY_TAB,KEY_F3,KEY_F2]: key(c,k)
		check(c.gathering==p and c.life.panel=="party","modal owns keys")
		key(c,KEY_E)
		key(c,KEY_PAUSE)
		tick(c,120)
		check(c.paused and p.age==0.,"pause holds the welcome")
		key(c,KEY_PAUSE)
		tick(c,120)
		key(c,KEY_E)
		key(c,KEY_E)
		key(c,KEY_K)
		check(before==c.slot.snapshot(c),"cancel gift has no cost or memories")
		c.life.coins = 0
		key(c,KEY_F9)
		key(c,KEY_1)
		key(c,KEY_E)
		check(c.gathering.mask==0 and c.gathering.stage=="invite","no guests")
		key(c,KEY_3)
		key(c,KEY_M)
		key(c,KEY_E)
		check(c.gathering.stage=="invite" and c.gathering.hint!="","insufficient funds")
		c.request("party_dish0")
		key(c,KEY_E)
		check(c.gathering.stage=="welcome" and c.gathering.group==[2],"free dish and one guest")
		key(c,KEY_ESCAPE)
		c.life.minutes = 1395
		check(not c.can_host(),"no rollover")
		c.life.souvenirs.house_guests = {0:{"day":1,"code":81,"mask":1,"visits":1}}
		check(Feast.Record.last(c.life,0).is_empty(),"bad souvenir")
	c.free()
	for row in [[0,0],[1,22],[8,9],[1,-1],[1,0,"../party-d1-m1.png"],[1,0,"party-d2-m4.png"]]:
		check(not Feast.Journal.valid("party",row,1),"bad diary data")
	check(not Feast.Journal.valid("party",[7,10],6),"invalid birthday recipient")
	c = evening()
	check(c.can_host(),"can host after work")
	c.life.flags.visit = true
	check(not c.can_host(),"existing visitor keeps priority")
	c.free()
	c = fresh(true)
	var state := take(c)
	key(c,KEY_F9)
	check(state==take(c) and not c.has_method("can_host"),"classic unchanged")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("party-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	guard_tests()
	dinner_test(1,-1,0)
	dinner_test(6,0,2)
	dinner_test(13,1,1)
	dinner_test(20,2,2)
	check(Feast.Record.birthday(34)==0,"next year")
	print("PARTY ",checks," checks, ",failures," failures.")
	quit(int(failures>0))
