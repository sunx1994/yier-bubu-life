extends "res://tests/morning_hotel.gd"
## Isolated save. Use the existing Saturday/Sunday route without touching player files.
const Book = preload("res://scripts/morning/gifts/book.gd")

func box_at_home(c,day:int) -> void:
	tick(c,220)
	var l = c.life
	var previous := take(c)
	var coins:int = c.shift.money
	key(c,KEY_G)
	if not c.showcase:
		check(false,"missing case "+str([l.place,c.phase,l.panel,c.note,c.can_dress()]))
		return
	check(l.panel=="keepsakes" and not c.slot.allowed(c,false),"modal blocks saves")
	for code in [KEY_P,KEY_U,KEY_J,KEY_I,KEY_F3,KEY_F6,KEY_F2]: key(c,code)
	c.request("rail_open")
	c.request("sleep")
	check(l==c.life and not c.draft and c.phone.page=="" and not c.excursion and not c.closet,"no modal leaks")
	key(c,KEY_1)
	key(c,KEY_E)
	tick(c,110)
	var data := Book.read(l)
	check(data.gifts.size()==1 and data.gifts[0].seen and data.gifts[0].kind==2,"unwrap chime")
	key(c,KEY_2)
	key(c,KEY_LEFT)
	key(c,KEY_E)
	check(c.showcase.items().size()==3 and c.showcase.index==2 and c.showcase.action=="listen","conch")
	key(c,KEY_3)
	check(not c.showcase.back and not data.cards[0].seen,"unopened card")
	key(c,KEY_E)
	check(c.showcase.back and Book.read(l).cards[0].seen and data.cards[0].day==day,"letter read and dated")
	key(c,KEY_ESCAPE)
	check(not c.showcase and l.panel=="" and take(c)==previous and coins==c.shift.money,"close restores normal play")

func outing_test(stay:bool) -> void:
	var c = sunday_pair() if stay else saturday_pair()
	c.request("case_open")
	check(not c.showcase and not c.life.souvenirs.has("qinghai"),"no empty collection on old game")
	if not pair_metro_plaza(c) or not ride_to_shore(c) or not enter_beach(c):
		c.free()
		return
	var l = c.life
	var day:int = l.day
	var coins:int = l.coins
	var other:int = c.shift.money
	var minute:int = l.minutes
	key(c,KEY_G)
	check(c.excursion.phase=="beach","no shop on sand")
	for i in 3: pick_find(c,i)
	leave_beach(c)
	check(Book.read(l).shells==[day,day,day],"three first finds")
	key(c,KEY_G)
	tick(c,32)
	if not c.express.shop:
		check(false,"missing shop")
		c.free()
		return
	var counter = c.excursion.counter
	check(c.excursion.phase=="gifts" and c.excursion.clock_minutes()==minute,"time at shop")
	for code in [KEY_3,KEY_E,KEY_E]: key(c,code)
	check(counter.mode=="confirm" and l.coins==coins,"no instant pay")
	key(c,KEY_K)
	check(counter.mode=="pick" and l.coins==coins,"cancel")
	l.coins = 0
	key(c,KEY_E)
	check(counter.mode=="pick" and Book.read(l).gifts.is_empty(),"short wallet")
	for code in [KEY_P,KEY_2,KEY_H]: key(c,code)
	check(counter.view==1 and counter.back,"see both sides")
	key(c,KEY_K)
	check(Book.read(l).cards.is_empty(),"cancel letter")
	for code in [KEY_P,KEY_2,KEY_E,KEY_E,KEY_P]: key(c,code)
	tick(c,115)
	check(Book.read(l).cards.size()==1 and l.coins==0 and counter.mode=="post","post once for free")
	key(c,KEY_K)
	l.coins = coins
	for code in [KEY_G,KEY_3,KEY_E]: key(c,code)
	tick(c,32)
	for code in [KEY_E,KEY_E,KEY_2,KEY_E,KEY_F2,KEY_F3,KEY_J,KEY_B]: key(c,code)
	check(c.excursion.phase=="gifts" and l.coins==coins-5 and c.shift.money==other and l.minutes==minute,"one debit")
	check(Book.read(l).gifts.size()==1 and Book.read(l).cards[0].kind==1,"purchase + mail")
	key(c,KEY_K)
	if stay:
		hotel_key(c,KEY_J,"desk")
		hotel_key(c,KEY_E,"preview")
		hotel_key(c,KEY_E,"room")
		key(c,KEY_F2)
		c.free()
		c = isolated()
		key(c,KEY_F3)
		if not wait_phase(c,"hotel"):
			c.free()
			return
		l = c.life
		hotel_key(c,KEY_E,"sunset")
		hotel_key(c,KEY_K,"night")
		hotel_key(c,KEY_E,"sleep")
		tick(c,530)
		hotel_key(c,KEY_E,"morning")
		hotel_key(c,KEY_E,"out")
		if enter_beach(c):
			pick_find(c,0)
			leave_beach(c)
		check(l.day==day+1 and Book.read(l).shells==[day,day,day],"first dates after checkout")
	var snapshot := Book.read(l)
	var budget:int = l.coins
	for code in [KEY_G,KEY_1,KEY_E]: key(c,code)
	tick(c,40)
	for code in [KEY_E,KEY_P,KEY_3,KEY_E]: key(c,code)
	check(snapshot==Book.read(l) and l.coins==budget and c.excursion.counter.mode=="pick","no second purchase or mail after re-entry")
	key(c,KEY_K)
	if finish_trip(c):
		if not stay: venue(c,"sat_home","night")
		box_at_home(c,day)
		if not stay:
			key(c,KEY_F2)
			check(c.slot.exists() and c.slot.snapshot(c).v==1,"ordinary checkpoint")
			var saved := Book.read(l)
			c.free()
			c = isolated()
			key(c,KEY_F3)
			tick(c,35)
			check(c.life.place=="night" and saved==Book.read(c.life),"F3 gallery intact")
			key(c,KEY_G)
			check(c.showcase!=null,"reopen after F3")
			key(c,KEY_K)
		else:
			check(l.place=="home" and l.minutes==455,"Monday commute intact")
			act(c,"wash")
			check(c.offer_bento(),"Monday lunch prompt still works")
	c.free()

func repeat_visits(c) -> void:
	var l = c.life
	var t = c.RailTrip.new(c)
	t.go("gifts")
	check(not Book.take(l,t,0,true),"no ticket")
	t.paid = true
	var amount:int = l.coins
	for i in 14:
		l.day = (i+1)*7
		check(Book.take(l,t,i%3,true) and not Book.take(l,t,0,true),"one delivery per journey")
		check(Book.take(l,t,i%3,false)==(i<3),"no duplicate models")
	var data := Book.read(l)
	check(l.coins==amount-12 and data.gifts.size()==3,"all three gifts")
	check(data.cards.size()==12 and data.cards[0].day==98 and data.cards[-1].day==21,"newest first")
	l.souvenirs.qinghai.cards[0].seen = ["broken"]
	check(not Book.read(l).cards[0].seen,"ignore corrupt read marker")

func run() -> void:
	folder = OS.get_temp_dir().path_join("gifts-%d"%Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	outing_test(false)
	if not failures: outing_test(true)
	var c = isolated()
	var l = c.life
	l.souvenirs.qinghai = {"shells":[0,-1,999],"cards":[null,{"kind":42}],"gifts":"bad"}
	check(not Book.any(Book.read(l)),"skip malformed data")
	repeat_visits(c)
	c.free()
	print("GIFTS ",checks," checks, ",failures," failures.")
	quit(int(failures>0))
