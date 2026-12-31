extends "res://tests/morning_rail.gd"
## Walk through the normal weekend interchange with an isolated save and album.
func beach_trip(c) -> void:
	var money:int = c.life.coins
	var other:int = c.shift.money
	var start:int = c.life.minutes
	if not enter(c): return
	key(c,KEY_B)
	check(c.excursion.phase=="hall","no shortcut from station")
	for code in [KEY_E,KEY_2,KEY_E,KEY_E]: key(c,code)
	if not until(c,"ready"): return
	key(c,KEY_E)
	if not until(c,"travel"): return
	key(c,KEY_B)
	check(c.excursion.phase=="travel" and not c.express.beach,"no early beach")
	key(c,KEY_E)
	if not until(c,"arrive"): return
	key(c,KEY_E)
	if not until(c,"shore"): return
	key(c,KEY_B)
	tick(c,60)
	var d = c.express.beach
	check(c.excursion.phase=="beach" and is_instance_valid(d),"walk down from pier")
	if not is_instance_valid(d): return
	check(d.visible and not c.express.world.sea.visible and not c.express.world.pier.visible,"one shoreline")
	check(c.excursion.clock_minutes()==start+60 and c.life.minutes==start+60,"clock preserved")
	for code in [KEY_P,KEY_TAB,KEY_X,KEY_F,KEY_D,KEY_5,KEY_B]: key(c,code)
	check(c.phone.page=="" and not c.ticket and c.excursion.snack==0. and not c.excursion.resting,"inputs isolated")
	for i in 3:
		key(c,KEY_1)
		tick(c,110)
		check(d.spot()=="shell" and d.nearest(d.pos)==i,"arrive at find "+str(i))
		key(c,KEY_E)
		key(c,KEY_E)
		key(c,KEY_4)
		tick(c,123)
		check(d.found.count(true)==i+1 and not d.shells[i].visible and not d.moving,"one find")
	key(c,KEY_1)
	check(not d.moving and d.nearest(d.pos)==-1,"no repeat")
	key(c,KEY_2)
	tick(c,115)
	for i in 3:
		key(c,KEY_E)
		key(c,KEY_E)
		tick(c,85)
		check(d.level==i+1 and d.act=="","castle stage")
	key(c,KEY_3)
	tick(c,139)
	check(d.spot()=="splash","at sea")
	for i in 160:
		if d.crest> -1.72: break
		tick(c,1)
	key(c,KEY_E)
	tick(c,18)
	check(d.high and d.wins==1 and c.express.actors[0].position.y>.42,"high jump")
	tick(c,20)
	check(d.drops.visible_instance_count>0,"spray")
	tick(c,42)
	check(d.drops.visible_instance_count==0,"spray recycled")
	key(c,KEY_4)
	tick(c,223)
	check(d.spot()=="picnic" and d.seat>.98,"sitting side by side")
	key(c,KEY_E)
	tick(c,76)
	check(d.slices[0].visible and not d.plates[0].visible and d.bites==1,"fruit in paws")
	key(c,KEY_K)
	check(c.excursion.phase=="shore" and not d.visible and c.express.world.sea.visible,"K during a bite")
	key(c,KEY_B)
	tick(c,135)
	check(c.express.beach==d and d.level==3 and d.found.count(true)==3 and d.plates[0].visible,"revisit")
	key(c,KEY_H)
	key(c,KEY_V)
	tick(c,55)
	check(d.grip==0. and d.zoom>.99,"release and zoom")
	d.point(c.express.camera,Vector2(381,482))
	tick(c,100)
	check(d.pos!=d.MAT and d.seat<.01,"point to walk")
	d.input_dir = Vector2.LEFT
	for i in 48: d.advance(c.express,1./60.)
	var cam:Camera3D = c.express.camera
	var a:Vector2 = cam.unproject_position(c.express.actors[0].position)
	var b:Vector2 = cam.unproject_position(c.express.actors[1].position)
	check(b.x-a.x>112.,"both bears visible when walking sideways")
	d.input_dir = Vector2.UP
	for i in 80: d.advance(c.express,1./60.)
	check(is_equal_approx(d.pos.y,-2.78),"shallow water limit")
	d.input_dir = Vector2.ZERO
	check(c.life.coins==money-20 and c.shift.money==other and c.life.minutes==start+60,"no extra charges")
	key(c,KEY_ESCAPE)
	key(c,KEY_K)
	tick(c,292)
	check(not c.express and not c.excursion and c.can_transit() and c.on_date(),"original date")
	check(c.life.coins==money-20 and c.life.minutes==start+120 and c.life.position==c.City.GATES[5],"one return")

func run() -> void:
	folder = OS.get_temp_dir().path_join("beach-%d"%Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("beach.bin")
	var c = trial()
	c.album = folder
	for id in ["sat_start","wash","out","leave_pair"]: act(c,id)
	trip(c,false,5)
	if not failures: beach_trip(c)
	c.free()
	print("BEACH ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
