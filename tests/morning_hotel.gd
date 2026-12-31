extends "res://tests/morning_beach_wrap.gd"
## Both weekend boundaries, the real metro and train, independent pair save.
func hotel_key(c,code:Key,mode:String) -> void:
	key(c,code)
	tick(c,38)
	check(c.excursion and c.excursion.stay.mode==mode,"hotel "+mode)

func overnighter(sunday:bool) -> void:
	var c = sunday_pair() if sunday else saturday_pair()
	if sunday:
		key(c,KEY_TAB)
		check(c.bubu_first(),"Bubu leads the Sunday trip")
	if not pair_metro_plaza(c):
		c.free()
		return
	if sunday:
		c.life.minutes = 990
	if not ride_to_shore(c):
		c.free()
		return
	if sunday: check(c.excursion.start==990,"16:30 at the gate")
	var l = c.life
	var start:int = l.minutes
	var balance:int = l.coins
	var money:int = c.shift.money
	var day:int = l.day
	var rate := 18 if sunday else 12
	hotel_key(c,KEY_J,"desk")
	hotel_key(c,KEY_2,"desk")
	hotel_key(c,KEY_E,"preview")
	var old:bool = c.slot.exists()
	key(c,KEY_F2)
	check(old==c.slot.exists() and not c.slot.allowed(c,false),"cannot save unbooked")
	l.coins = 11
	hotel_key(c,KEY_E,"preview")
	check(l.coins==11 and l.minutes==start,"insufficient funds")
	l.coins = balance
	hotel_key(c,KEY_K,"desk")
	hotel_key(c,KEY_K,"")
	check(c.excursion.phase=="shore" and l.minutes==start and l.coins==balance,"free previews")
	hotel_key(c,KEY_J,"desk")
	hotel_key(c,KEY_E,"preview")
	hotel_key(c,KEY_2 if sunday else KEY_1,"preview")
	key(c,KEY_E)
	key(c,KEY_E)
	tick(c,39)
	check(l.coins==balance-rate and l.minutes==1065 and c.excursion.stay.mode=="room","one payment")
	hotel_key(c,KEY_E,"sunset")
	hotel_key(c,KEY_H,"sunset")
	hotel_key(c,KEY_V,"sunset")
	check(c.excursion.stay.hold and not c.excursion.stay.seaward,"sunset pose")
	check(c.slot.allowed(c,false),"stable room checkpoint")
	key(c,KEY_F2)
	var saved:Dictionary = c.slot.snapshot(c)
	check(saved.v==2 and c.slot.exists(),"saved hotel")
	c.free()
	c = isolated()
	key(c,KEY_F3)
	if not wait_phase(c,"hotel"):
		c.free()
		return
	l = c.life
	var h = c.excursion.stay
	check(h.mode=="sunset" and h.hold and not h.seaward and h.room==int(sunday),"restore exact room and pose")
	check(l.coins==balance-rate and c.shift.money==money and h.booked==day,"no charge on restore")
	var corrupt := saved.duplicate(true)
	corrupt.hotel.booked += 1
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_var(corrupt)
	f.close()
	key(c,KEY_F3)
	check(l==c.life and c.excursion.stay==h and l.day==day,"reject corrupt date before changes")
	tick(c,650)
	check(l.minutes==1120,"sunset stops")
	hotel_key(c,KEY_E,"night")
	l.lease = true
	key(c,KEY_F2)
	var night := FileAccess.get_file_as_bytes(path)
	key(c,KEY_F3)
	if not wait_phase(c,"hotel"):
		c.free()
		return
	l = c.life
	h = c.excursion.stay
	check(h.mode=="night" and l.minutes==1260 and l.lease,"resume inside room")
	hotel_key(c,KEY_E,"sleep")
	for code in [KEY_F2,KEY_F3,KEY_E,KEY_K,KEY_J,KEY_C,KEY_B]: key(c,code)
	tick(c,164)
	check(c.express.lids.visible and c.express.inn.white.lids.visible,"both asleep")
	check(l.day==day and h.mode=="sleep" and FileAccess.get_file_as_bytes(path)==night,"sleep atomic")
	tick(c,395)
	var due:int = maxi(0,balance-rate-8)
	var dawn := 390 if sunday else 450
	check(l.day==day+1 and l.minutes==dawn and h.mode=="dawn","calendar advances once")
	check(not c.express.world.evening,"late train light cleared")
	check(l.coins==due and c.shift.money==money and l.work==0,"one rent and no surprise earnings")
	check(not c.express.lids.visible and not c.express.inn.white.lids.visible,"awake")
	key(c,KEY_F2)
	c.free()
	c = isolated()
	key(c,KEY_F3)
	if not wait_phase(c,"hotel"):
		c.free()
		return
	l = c.life
	check(l.day==day+1 and l.coins==due and l.minutes==dawn,"no second midnight or rent")
	hotel_key(c,KEY_E,"morning")
	hotel_key(c,KEY_E,"out")
	key(c,KEY_J)
	check(c.excursion.phase=="shore" and c.excursion.clock_minutes()==dawn,"single stay")
	key(c,KEY_B)
	tick(c,32)
	check(c.excursion.phase=="beach" and c.express.beach.level==0,"next morning on the beach")
	key(c,KEY_K)
	key(c,KEY_K)
	if wait_street(c):
		check(l.coins==due and c.shift.money==money and l.day==day+1,"return included")
		if sunday:
			check(l.minutes==455 and l.place=="home" and not l.weekend() and c.breakfast.active,"Monday morning at home")
			act(c,"wash")
			check(l.flags.has("wash"),"original wash")
			check(c.offer_bento(),"Monday invitation")
			c.request("bento_offer")
			key(c,KEY_1)
			key(c,KEY_1)
			tick(c,690)
			check(l.flags.has("bento"),"packed a lunch after the early train")
			act(c,"out")
			if reach(c,"leave_pair",func(): return l.place=="street") and reach(c,"guide",func(): return l.place=="lobby"):
				reach(c,"lift",func(): return l.place=="office")
				check(l.flags.bento.arrived and c.shift.active and not l.flags.has("off"),"original Monday commute")
		else:
			check(l.minutes==510 and l.place=="street" and c.on_date() and c.can_transit(),"Sunday date resumes")
			if venue(c,"sat_home","night"):
				key(c,KEY_F2)
				check(c.slot.snapshot(c).v==1,"classic pair save after hotel")
				key(c,KEY_F3)
				check(c.life.place=="night" and c.life.day==7 and not c.excursion,"regular save restored")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("hotel-%d"%Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	overnighter(false)
	if not failures: overnighter(true)
	print("HOTEL ",checks," checks, ",failures," failures.")
	quit(int(failures>0))
