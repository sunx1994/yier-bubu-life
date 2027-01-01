extends "res://tests/morning_plans.gd"
const Calendar = preload("res://scripts/morning/seasons/calendar.gd")

func dates() -> void:
	var c = isolated()
	var l = c.life
	var before = c.slot.snapshot(c)
	key(c,KEY_F8)
	check(l.panel=="seasons" and not c.season_ready,"calendar at bed")
	key(c,KEY_E)
	check(not c.festival_view and not c.slot.allowed(c,false),"no solo jump or modal save")
	key(c,KEY_ESCAPE)
	check(c.slot.snapshot(c)==before,"calendar leaves old slots alone")
	l.souvenirs.festivals = ["bad",true,-1,103]
	check(Calendar.stamps(l)==[0,0,0,0],"reject malformed stamps")
	l.souvenirs.erase("festivals")
	for i in 4:
		l.day = 7*(i+1)
		check(Calendar.season(l.day)==i and Calendar.festive(l.day),"Sunday")
		l.new_day()
		check(Calendar.season(l.day)==(i+1)%4 and not Calendar.festive(l.day),"Monday rollover")
		check(c.sky_kind()==(3 if i==2 else 0),"next weather")
		l.new_day()
		check(c.sky_kind()==2,"Tuesday rain route")
	c.free()
	var classic = fresh(true)
	classic.life.day = 3
	key(classic,KEY_F8)
	check(classic.sky_kind()==3 and classic.life.panel=="","classic weather and input unchanged")
	classic.free()

func play(c,i:int) -> void:
	var s = c.festival_view
	if i==1:
		key(c,KEY_1)
		tick(c,66)
		check(s.stage==0,"wrong lamp ignored")
	if i==2:
		s.choice = (s.catches[0]+1)%3
		tick(c,155)
		check(s.stage==0,"miss and retry")
	for n in 3:
		if i==3 and n<2: key(c,KEY_E)
		elif i==1: key(c,KEY_1+s.target)
		elif i==2: key(c,KEY_1+s.catches[n])
		else: key(c,KEY_1+n)
		tick(c,155 if i==2 else 61)
		check(s.stage==n+1,"interaction %d / %d"%[i,n])
	check(c.life.flags.has("season_done"),"daily receipt")

func festivals() -> void:
	var c = saturday_pair()
	check(c.slot.write(c) and not c.life.souvenirs.has("festivals"),"pre-AF checkpoint")
	check(c.slot.read_into(c),"read old pair checkpoint")
	for i in 4:
		var l = c.life
		l.day = 6+i*7
		l.flags.erase("season_done")
		var coins := Vector2i(l.coins,c.shift.money)
		var start:int = l.minutes
		var pos:Vector2 = l.position
		key(c,KEY_F8)
		check(c.season_ready and l.panel=="seasons","F8 on sidewalk")
		key(c,KEY_E)
		check(c.festival_view!=null and not c.slot.allowed(c,false),"live outing guard")
		if not c.festival_view: break
		key(c,KEY_TAB)
		key(c,KEY_F3)
		key(c,KEY_G)
		check(not c.park_visit and c.festival_view and l==c.life,"modal owns actions")
		key(c,KEY_PAUSE)
		var t:float = c.festival_view.age
		tick(c,10)
		check(c.paused and c.festival_view.age==t,"paused")
		key(c,KEY_PAUSE)
		play(c,i)
		check(Calendar.stamps(l)[i]==l.day and l.minutes==start+15,"stamp and clock")
		key(c,KEY_R)
		play(c,i)
		check(l.minutes==start+15 and Vector2i(l.coins,c.shift.money)==coins,"no duplicate time, unchanged wallets")
		key(c,KEY_E)
		key(c,KEY_K)
		check(l.panel=="" and not c.festival_view and l.position==pos and c.on_date(),"return to same street")
		tick(c,6)
		check(c.slot.write(c) and c.slot.read_into(c),"save and reload after outing")
		check(c.Journal.collect(c.life).days[l.day].season==[i,true],"journal")
	check(Calendar.stamps(c.life)==[6,13,20,27],"yearbook")
	c.free()

func limits() -> void:
	var c = morning(1)
	depart(c,"leave_alone")
	key(c,KEY_F8)
	check(not c.season_ready,"alone")
	key(c,KEY_ESCAPE)
	c.free()
	c = morning(1)
	depart(c)
	key(c,KEY_F8)
	check(c.season_ready,"ordinary weekday pair")
	key(c,KEY_E)
	if c.festival_view:
		play(c,0)
		check(Calendar.stamps(c.life)==[0,0,0,0],"no festival stamp outside weekend")
		key(c,KEY_K)
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("seasons-%d"%Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	dates()
	festivals()
	limits()
	print("SEASONS ",checks," checks, ",failures," failures")
	quit(int(failures>0))
