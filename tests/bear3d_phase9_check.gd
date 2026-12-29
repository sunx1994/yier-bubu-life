extends "res://tests/bear3d_phase8_check.gd"
## Run the production house with keyboard movement and private slots.
const HOUSE = preload("res://bear3d_phase9.tscn")
var home
func launch() -> void:
	g = HOUSE.instantiate()
	c = g
	c.testing = true
	c.checkpoint.directory = scratch
	root.add_child(c)
	c.set_process(false)
	s = c.district

func x(goal: float) -> void:
	var delta := goal-k.actors[k.lead].position.x
	walk(KEY_D if delta>0 else KEY_A,absf(delta))

func z(goal: float) -> void:
	var delta := goal-k.actors[k.lead].position.z
	walk(KEY_S if delta>0 else KEY_W,absf(delta))

func at(id: String) -> void:
	if k.nearest()!=id: print("FEET ",k.actors[k.lead].position," sees ",k.nearest())
	check(k.nearest()==id,"reach "+id)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name() != "headless":
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	scratch = OS.get_temp_dir().path_join("bear9-"+str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	launch()
	await process_frame
	key(KEY_E)
	settle()
	step(0.5)
	k = g.kitchen
	home = k
	check(g.in_kitchen and c.save_path.ends_with("bear_home_3d_v1.bin"),"wake in isolated home")
	if not k: quit(1); return
	check(home.area(k.actors[0].position)=="卧室" and not home.solo,"pair at bed")
	await shot("bedroom")
	key(KEY_V)
	key(KEY_V)
	step(0.1)
	check(k.cam.projection==Camera3D.PROJECTION_ORTHOGONAL,"whole floor after camera update")
	await shot("home")
	key(KEY_V)
	step(0.1)
	check(k.cam.projection==Camera3D.PROJECTION_PERSPECTIVE,"back to follow")
	key(KEY_TAB)
	z(6.7)
	check(k.actors[0].position==home.START[0],"independent feet")
	key(KEY_TAB)
	x(17.58)
	z(1.04)
	x(7.75)
	z(-0.85)
	x(-1.5)
	at("prep")
	z(0.06)
	x(-4.4)
	at("fridge")
	use()
	use()
	check(k.holder==0 and item()=="hand","kitchen reused")
	x(-1.55)
	z(7.2)
	check(home.area(k.actors[0].position)=="浴室" and k.holder==0,"carry across door")
	key(KEY_K)
	check(not g.in_kitchen and item()=="hand","flat shared")
	key(KEY_K)
	check(k.holder==0 and k.actors[0].position.z>7,"back at same door")
	z(0.03)
	x(-4.4)
	use()
	check(item()=="fridge","return egg")
	x(-1.55)
	z(7.1)
	x(0.33)
	at("wash")
	var t := c.life.minutes
	use()
	use()
	check(c.life.flags.has("wash") and c.life.minutes==t+15,"one wash")
	await shot("bath")
	z(8.55)
	x(7.75)
	z(6.21)
	x(11.7)
	at("relax")
	step(0.7)
	await shot("living")
	key(KEY_F2)
	var saved := k.actors[0].position
	await close_game()
	launch()
	await process_frame
	key(KEY_F3)
	k = g.kitchen
	home = k
	check(g.in_kitchen and k!=null,"cold load")
	if not k: quit(1); return
	check(k.actors[0].position==saved and k.actors[1].position.z>6.5,"both positions restored")
	key(KEY_P)
	key(KEY_3)
	key(KEY_2)
	key(KEY_3)
	key(KEY_P)
	check(home.solo and not k.actors[1].visible and s.life.bubu.order_id=="pine_01","dispatch from living room")
	key(KEY_TAB)
	check(c.outdoors and s.life.lead_id=="bubu","remote street")
	key(KEY_TAB)
	check(g.in_kitchen and home.solo and k.actors[0].position==saved,"return home without recall")
	x(7.75)
	z(0)
	x(9.25)
	z(-2.42)
	at("out")
	use()
	check(c.outdoors and not k.visible and c.life.place=="street","front door")
	key(KEY_1)
	step(15)
	key(KEY_E)
	check(c.life.place=="lobby","commute")
	for action in ["lift","work","lunch","meeting","work","director","team","work","leave"]: act(action)
	check(s.life.together and s.life.bubu.income==18 and c.life.flags.has("paid"),"reunion paid once")
	key(KEY_1)
	step(15)
	key(KEY_E)
	step(0.4)
	check(g.in_kitchen and c.life.place=="night" and not home.solo,"return inside together")
	if g.in_kitchen:
		x(7.75)
		z(6.21)
		x(11.7)
		at("relax")
		t = c.life.minutes
		key(KEY_E)
		step(0.5)
		await shot("sofa")
		check(k.actors[0].pose_name=="sit","seat pose")
		step(1.5)
		use()
		check(c.life.minutes==t+20 and c.life.flags.has("relax"),"one rest")
		x(7.75)
		z(1)
		x(17.66)
		# Owned-book fixture. Test the existing reader, including cancellation.
		c.life.library.append(0)
		z(-1.85)
		at("read")
		t = c.life.minutes
		use()
		check(c.life.panel=="library" and not g.in_kitchen,"choose owned book")
		key(KEY_E)
		check(c.life.panel=="reader","original reader")
		key(KEY_ESCAPE)
		step(0.4)
		check(g.in_kitchen and k.nearest()=="read" and c.life.minutes==t,"cancel reader without reward")
		c.life.library.clear()
		z(1)
		z(3.4)
		x(21.82)
		at("sleep")
		use()
		check(c.life.place=="report" and not g.in_kitchen,"sleep to report")
		if c.life.place=="report":
			act("next")
			act("wake")
			check(g.in_kitchen and c.life.day==2 and not c.life.flags.has("wash"),"new day")
			# Day gate fixture, not a simulated three-day run.
			x(17.58)
			z(1.04)
			x(13.8)
			z(-1.95)
			at("visit")
			check(not home.allowed(c,"visit"),"phone event locked before day three")
			c.life.day = 3
			t = c.life.minutes
			use()
			use()
			check(c.life.minutes==t+10 and c.life.flags.has("event"),"daily event once")
	DirAccess.remove_absolute(c.save_path)
	await close_game()
	DirAccess.remove_absolute(scratch)
	print("BEAR_PHASE9 ", "PASS" if failures==0 else "FAIL"," / ",checks)
	quit(0 if failures==0 else 1)
