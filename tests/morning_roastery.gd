extends "res://tests/morning_beach_wrap.gd"
## Weekend routes with an isolated checkpoint. Cost and split tests require no renderer.
const Register = preload("res://scripts/morning/roastery/ledger.gd")
const Local = preload("res://scripts/morning/neighbors/book.gd")

func gates() -> void:
	var c = weekday_pair()
	c.request("beans_open")
	check(not c.baristas and c.life.panel=="","weekday passes through")
	c.free()
	c = saturday_pair()
	for p in ["phone","trip","paused","late","moving","alone"]:
		match p:
			"phone": c.phone.page = "home"
			"trip": c.life.panel = "transit"
			"paused": c.paused = true
			"late": c.life.minutes = 1186
			"moving": c.has_route = true
			"alone": c.life.flags.erase("bubu_date")
		c.request("beans_open")
		check(not c.baristas,"blocked "+p)
		c.phone.page = ""
		c.life.panel = ""
		c.paused = false
		c.life.minutes = 470
		c.has_route = false
		c.life.flags.bubu_date = true
	var before:Dictionary = c.slot.snapshot(c)
	key(c,KEY_N)
	check(c.baristas and c.life.panel=="roastery","N entry")
	for code in [KEY_F2,KEY_F3,KEY_X,KEY_U,KEY_L,KEY_Z,KEY_T,KEY_Y,KEY_O]:
		key(c,code)
		check(c.baristas and c.life.panel=="roastery" and not c.ticket and not c.flight,"modal keys")
	check(not c.slot.allowed(c,false) and not c.slot.exists(),"no save")
	key(c,KEY_P)
	key(c,KEY_R)
	key(c,KEY_K)
	key(c,KEY_K)
	check(not c.baristas and not c.counter_view and c.slot.snapshot(c)==before,"empty visit has no effects")
	c.free()

func matrix() -> void:
	var c = saturday_pair()
	var l = c.life
	for k in 27:
		for split in [false,true]:
			l.souvenirs.erase("roastery")
			l.coins = 12
			l.minutes = 470
			c.shift.money = 0
			var r := Register.new(l)
			r.basket = r.need()
			check(r.buy(l)=="" and l.coins==0,"exact budget")
			var tips := 0
			for i in 3:
				var tip := int(k/pow(3,i))%3
				tips += tip
				check(r.serve(l,i,tip),"serve")
				check(not r.serve(l,i,tip),"no duplicate order")
				if split:
					check(r.settle(c) and not r.settle(c),"single pay")
					r = Register.new(l)
			if not split: check(r.settle(c),"settlement")
			check(r.totals().profit==19+tips and l.coins+c.shift.money==31+tips,"balanced")
			check(c.shift.money==floori((19+tips)*.5) and l.minutes==515,"identical split and time")
			check(not r.settle(c) and not r.serve(l,0,0) and r.stock==[0,0,0],"closed")
	c.free()

func service(c,i:int) -> void:
	var s = c.baristas
	key(c,KEY_E)
	key(c,KEY_E)
	tick(c,95)
	check(s.phase=="order" and s.guest==i,"guest order")
	key(c,KEY_1+(i+1)%3)
	check(s.phase=="order","wrong drink")
	key(c,KEY_1+i)
	tick(c,45)
	check(s.phase=="pour" and s.exact(),"pour window")
	key(c,KEY_E)
	tick(c,95)
	check(s.phase=="art" and s.precise,"handoff")
	key(c,KEY_1+s.wish())
	tick(c,152)
	check(s.phase=="serve","finished art")
	var before:int = c.life.minutes
	key(c,KEY_E)
	key(c,KEY_E)
	key(c,KEY_K)
	check(s.phase=="deliver" and c.life.minutes==before+15,"committed once")
	tick(c,110)
	check(s.phase=="thanks" and s.ledger.scores[-1]==2,"happy customer")

func open_shop() -> void:
	var c = saturday_pair()
	var l = c.life
	var start:int = l.minutes
	var town = Local.new(l)
	town.save_visit(0,1)
	var record:Dictionary = l.souvenirs.neighbors.duplicate(true)
	key(c,KEY_N)
	var s = c.baristas
	key(c,KEY_E)
	tick(c,100)
	check("粉雏菊" in s.preference(),"retains market memory")
	key(c,KEY_1)
	check(s.phase=="stock","out of ingredients")
	key(c,KEY_R)
	check(s.ledger.basket==[2,2,1],"fill")
	l.coins = 11
	key(c,KEY_E)
	check(s.phase=="stock" and l.coins==11 and s.ledger.stock==[0,0,0],"insufficient funds")
	key(c,KEY_V)
	check(s.ledger.basket==[0,0,0],"clear")
	key(c,KEY_R)
	key(c,KEY_1)
	l.coins = 50
	key(c,KEY_E)
	check(l.coins==35 and s.ledger.stock==[3,2,1] and l.minutes==start,"paid once with extra bean")
	key(c,KEY_1)
	key(c,KEY_K)
	check(s.phase=="order" and s.ledger.stock==[3,2,1],"remake before serving")
	key(c,KEY_K)
	tick(c,12)
	key(c,KEY_N)
	service(c,0)
	key(c,KEY_K)
	check(c.baristas.phase=="close" and l.coins==35,"preview")
	key(c,KEY_K)
	check(c.baristas.phase=="thanks" and l.coins==35,"resume")
	key(c,KEY_K)
	key(c,KEY_E)
	check(l.coins==45 and c.shift.money==4,"early close")
	key(c,KEY_K)
	tick(c,14)
	key(c,KEY_N)
	check(c.baristas.ledger.scores==[2],"resume same day")
	key(c,KEY_TAB)
	key(c,KEY_E)
	check(c.baristas.flipped and c.baristas.phase=="ready","roles")
	tick(c,91)
	check(c.counter_view.actors[0].position.x>0. and c.counter_view.actors[1].position.x<0.,"physical swap")
	service(c,1)
	service(c,2)
	key(c,KEY_E)
	key(c,KEY_E)
	check(l.coins==60 and c.shift.money==12 and l.minutes==start+45,"split after stock")
	check(l.souvenirs.neighbors==record,"no change to quest")
	key(c,KEY_H)
	tick(c,144)
	check(c.baristas.phase=="group" and c.counter_view.guests.all(func(n): return n.visible and absf(n.position.x)<3.),"group photo")
	key(c,KEY_K)
	check(c.baristas.phase=="receipt" and l.coins==60 and c.shift.money==12,"photo never reopens till")
	key(c,KEY_K)
	tick(c,14)
	key(c,KEY_N)
	check(c.baristas.phase=="receipt","sold out")
	key(c,KEY_E)
	check(not c.baristas and l.coins==60 and c.shift.money==12,"no replay payout")
	c.request("sat_home")
	tick(c,4300)
	check(c.can_read_accounts(),"accounts at home")
	key(c,KEY_N)
	check(c.cashbook and c.cashbook.totals().profit==25 and not c.slot.allowed(c,false),"at home report")
	key(c,KEY_K)
	key(c,KEY_F2)
	check(c.slot.exists(),"saved")
	c.free()
	c = isolated()
	key(c,KEY_F3)
	tick(c,30)
	l = c.life
	var r := Register.new(l)
	check(l.coins==60 and c.shift.money==12 and r.scores==[2,2,2] and r.stock==[1,0,0],"reload")
	check(l.souvenirs.neighbors==record and not r.settle(c),"paid before reload")
	for id in ["night_bed","night_tuck","next","wake_pair","sun_yes","wash","out","leave_pair"]:
		act(c,id)
	check(l.day==7 and c.on_date() and c.cafe_invited() and c.shift.money==12,"real Sunday carries Bubu's share")
	r = Register.new(l)
	check(r.stock==[1,0,0] and r.need()==[1,2,1] and r.visits==[1,1,1] and r.scores.is_empty(),"new day carries supplies")
	key(c,KEY_N)
	check(c.baristas and c.baristas.ledger.guest(0)==1,"Sunday new opening order")
	service(c,1)
	key(c,KEY_E)
	tick(c,100)
	key(c,KEY_P)
	key(c,KEY_R)
	key(c,KEY_E)
	check(l.coins==51 and c.baristas.ledger.stock==[1,2,1],"restock with a pending sale")
	key(c,KEY_K)
	key(c,KEY_E)
	key(c,KEY_K)
	r = Register.new(l)
	check(l.coins==58 and c.shift.money==16 and r.visits==[1,2,1] and r.scores==[2] and r.stock==[1,2,1],"restock and settle once")
	check(c.cafe_invited() and c.on_date(),"original Sunday invitation remains")
	l.souvenirs.roastery = {"day":7,"stock":[12,-1,null],"scores":[4],"visits":42}
	r = Register.new(l)
	check(r.stock==[0,0,0] and r.scores.is_empty() and not r.settle(c),"malformed data")
	c.free()

func late_sunday() -> void:
	var c = sunday_pair()
	c.life.minutes = 1185
	key(c,KEY_N)
	key(c,KEY_P)
	key(c,KEY_1)
	key(c,KEY_E)
	key(c,KEY_E)
	tick(c,96)
	key(c,KEY_2)
	key(c,KEY_E)
	tick(c,100)
	key(c,KEY_2)
	tick(c,152)
	key(c,KEY_E)
	tick(c,110)
	check(c.baristas.ledger.scores==[0] and c.life.minutes==1200,"late miss still pays base")
	key(c,KEY_E)
	key(c,KEY_E)
	key(c,KEY_K)
	check(not c.can_open_shop() and c.on_date() and c.cafe_invited() and c.shift.money==3,"Sunday date intact")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("roastery-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	gates()
	matrix()
	open_shop()
	late_sunday()
	print("ROASTERY ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
