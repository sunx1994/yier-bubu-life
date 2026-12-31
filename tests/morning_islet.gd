extends "res://tests/morning_flight_wrap.gd"
## Use Saturday and Sunday journeys through the original transit and flight inputs.
const Passport = preload("res://scripts/morning/islet/passport.gd")

func arrive(c) -> bool:
	c.request("isle_open")
	check(not c.on_pier(),"no shortcut from street")
	if not west_metro(c) or not airport(c): return false
	for p in ["buy","check","pass","gate","seat","cruise","island"]:
		if not go(c,p): return false
		if p!="island":
			key(c,KEY_B)
			check(not c.on_pier(),"cannot explore before arrival at "+p)
	key(c,KEY_B)
	tick(c,40)
	check(c.on_pier() and c.outing.scene=="walk","entered island on foot")
	return c.on_pier()

func visit_stop(c,i:int) -> void:
	key(c,KEY_1+i)
	tick(c,460)
	check(c.outing.beside() and c.outing.closest()==i,"walk to stop "+str(i))
	key(c,KEY_E)
	tick(c,43)
	check(c.outing.scene==c.outing.AREAS[i],"enter "+str(i))

func collect(c) -> void:
	var a = c.outing
	visit_stop(c,0)
	key(c,KEY_1)
	key(c,KEY_V)
	check(a.portions==0,"change first scoop")
	key(c,KEY_3)
	key(c,KEY_2)
	key(c,KEY_E)
	tick(c,80)
	check(not c.life.souvenirs.has("cloud_isle"),"no early stamp")
	key(c,KEY_E)
	tick(c,185)
	var saved := Passport.read(c.life)
	check(a.exchanged and a.flipped and saved.scoops==[2,1] and saved.marks[0]==6,"flavours and date")
	key(c,KEY_E)
	tick(c,240)
	check(not a.flipped and Passport.read(c.life)==saved,"can exchange back")
	key(c,KEY_K)
	visit_stop(c,1)
	key(c,KEY_E)
	key(c,KEY_E)
	check(a.found==0 and a.watching,"early observation")
	for i in 3:
		for j in 520:
			if a.species==i and a.in_frame(): break
			tick(c,1)
		key(c,KEY_E)
		key(c,KEY_E)
		check(a.found==i+1 and Passport.read(c.life).fish[i]==6,"log once "+str(i))
		check(a.marks==(2 if i==2 else 1),"wait for all three fish")
		if i==0:
			key(c,KEY_K)
			visit_stop(c,1)
			check(a.species==1,"resume next unseen creature")
			key(c,KEY_E)
	key(c,KEY_K)

func respond(c) -> void:
	visit_stop(c,2)
	var a = c.outing
	key(c,KEY_1)
	check(a.replies==0 and c.life.minutes<1050,"daylight locked")
	key(c,KEY_E)
	key(c,KEY_E)
	tick(c,188)
	check(c.life.minutes==1050 and c.flight.clock_minutes()==1050,"explicit sunset once")
	key(c,KEY_2)
	tick(c,60)
	check(a.replies==0,"wrong signal resets")
	for press in [KEY_1,KEY_2,KEY_1]:
		key(c,press)
		tick(c,60)
	check(a.replies==3 and a.marks==3 and Passport.read(c.life).marks==[6,6,6],"lighthouse first date")
	key(c,KEY_H)
	tick(c,377)
	check(a.festival>6. and a.sky_show.multimesh.visible_instance_count>0,"heart fireworks")
	key(c,KEY_O)
	key(c,KEY_3)
	key(c,KEY_E)
	check(c.booklet and Passport.read(c.life).favorite==2,"favorite stamp")
	key(c,KEY_K)
	key(c,KEY_K)
	key(c,KEY_K)
	check(not c.on_pier() and c.flight.phase=="island" and c.flight.clock_minutes()==1050,"harbour restored")
	key(c,KEY_B)
	tick(c,12)
	check(c.outing==a and a.marks==3,"reenter once")
	key(c,KEY_K)
	key(c,KEY_K)
	tick(c,347)

func full_day() -> void:
	var c = saturday_pair()
	plant_w4(c)
	var before := Book.read(c.life)
	var other:int = c.shift.money
	if arrive(c):
		for code in [KEY_F2,KEY_F3,KEY_P,KEY_X,KEY_Y,KEY_G,KEY_Z,KEY_TAB]: key(c,code)
		check(c.life.panel=="flight" and c.on_pier() and not c.ticket and not c.slot.allowed(c,false),"inputs isolated")
		var start:int = c.life.minutes
		key(c,KEY_H)
		tick(c,54)
		check(c.outing.pair.reach==0.,"let go")
		key(c,KEY_H)
		tick(c,56)
		check(c.outing.pair.together>.99,"hold hands")
		c.outing.walk_to(Vector2(10,410))
		tick(c,134)
		check(c.outing.at.x<0.,"tap to walk")
		collect(c)
		check(c.life.minutes==start and c.life.coins==17,"free play and included scoops")
		respond(c)
		check(not c.skyride and not c.flight and c.on_date() and c.life.minutes==1140,"return at 19:00")
		check(c.life.coins==17 and c.shift.money==other and Book.read(c.life)==before,"other wallets and W4")
		c.request("sat_home")
		tick(c,4300)
		check(c.life.place=="night" and c.can_read_isle(),"home button")
		key(c,KEY_O)
		check(c.booklet and c.booklet.page==2,"read favorite again")
		key(c,KEY_K)
		key(c,KEY_F2)
		check(c.slot.exists(),"save home")
	c.free()
	c = isolated()
	key(c,KEY_F3)
	tick(c,30)
	var data := Passport.read(c.life)
	check(data.favorite==2 and data.marks==[6,6,6] and data.fish==[6,6,6] and data.scoops==[2,1],"save round trip")
	check(Book.read(c.life)==before,"W4 survives Y")
	c.life.souvenirs.cloud_isle = {"marks":[1,-9,"bad"],"scoops":"bad","fish":null,"favorite":9}
	data = Passport.read(c.life)
	check(data.favorite==-1 and data.marks==[1,0,0] and data.fish.count(0)==3,"malformed passport")
	c.free()

func no_wait() -> void:
	var c = sunday_pair()
	if arrive(c):
		var start:int = c.life.minutes
		visit_stop(c,2)
		key(c,KEY_K)
		key(c,KEY_K)
		check(c.flight.clock_minutes()==start and c.flight.stopover==0 and not c.life.souvenirs.has("cloud_isle"),"daytime exit leaves no event")
		tick(c,26) # Let the observation deck fade in before pressing E.
		if go(c,"seat") and go(c,"cruise"):
			key(c,KEY_E)
			tick(c,1099)
			check(not c.flight and c.life.minutes==start+90 and c.cafe_invited() and c.on_date(),"Sunday full return")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("islet-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	full_day()
	no_wait()
	print("ISLET ",checks," checks, ",failures," failures.")
	quit(int(failures>0))
