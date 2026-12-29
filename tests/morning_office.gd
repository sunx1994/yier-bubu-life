extends "res://tests/morning_day_edges.gd"
## Touring is optional. It must never write scene state or run a second job.
func run() -> void:
	var c = office()
	var classic = fresh(true)
	check(classic.hq.art=="hq/" and not classic.has_method("can_tour"),"classic art unchanged")
	check(c.hq.art=="morning/office/" and c.hq.regions.size()==10,"ten depth passes")
	for seat in c.hq.DESKS:
		check(c.hq.screen(Vector2(seat,7.28))==classic.hq.screen(Vector2(seat,7.28)),"same seat")
	for item in c.hq.regions:
		check(Rect2(Vector2.ZERO,c.tex(c.hq.art+"front").get_size()).encloses(Rect2(item[1],item[0].size)),"atlas bounds")
	classic.free()
	c.life.souvenirs.closet = {"yier":c.Looks.PRESETS[1].duplicate()}
	var snapshot:Dictionary = c.slot.snapshot(c)
	key(c,KEY_V)
	check(c.tour!=null and c.life.panel=="sky","entered")
	if c.tour:
		check(c.tour.people.size()==7 and c.tour.levels.size()==4,"floor meshes and original staff")
		check(not c.tour.bear.bear.parts.Top.visible,"wears confirmed outfit")
		for i in 4:
			key(c,KEY_0+i)
			tick(c,6)
			for n in 4: check(c.tour.levels[n].visible==(i==0 or i==n),"isolate "+str(i))
			check(c.tour.floor_id==i,"keyboard floor")
		var old:float = c.tour.angle
		key(c,KEY_LEFT)
		key(c,KEY_UP)
		check(c.tour.angle!=old and c.tour.zoom>1.,"orbit and zoom")
		c.request("sky_reset")
		check(c.tour.zoom==1.,"reset")
		c.tour.target=14.
		tick(c,160)
		check(is_equal_approx(c.tour.bear.position.x,14.),"walk")
		for code in [KEY_E,KEY_TAB,KEY_F2,KEY_F3,KEY_P,KEY_C]: key(c,code)
		for action in ["work","leave","pal0","pair_switch","sky_open"]: c.request(action)
		check(not c.slot.exists() and c.tour!=null and c.phone.page=="","no click through")
		key(c,KEY_ESCAPE)
		check(not c.tour and c.slot.snapshot(c)==snapshot,"same save and job")
		check(not c.paused,"escape returns to office")
	for prop in ["paused","walking"]:
		c.set(prop,true)
		c.request("sky_open")
		check(c.tour==null,"blocked during "+prop)
		c.set(prop,false)
	c.life.panel="roster"
	key(c,KEY_V)
	check(c.tour==null and c.life.panel=="roster","roster")
	c.life.panel=""
	key(c,KEY_TAB)
	key(c,KEY_V)
	check(not c.tour and c.shift.brown,"Bubu's deliveries")
	key(c,KEY_TAB)
	c.request("work")
	tick(c,2)
	c.request("sky_open")
	check(c.tour==null,"not during auto path")
	tick(c,600)
	check(c.life.work==1,"work still pays progress")
	key(c,KEY_V)
	tick(c,4)
	check(c.tour!=null,"reopen")
	key(c,KEY_V)
	check(c.tour==null and c.life.work==1,"no double completion")
	c.free()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("OFFICE ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
