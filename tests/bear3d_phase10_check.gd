extends "res://tests/bear3d_phase9_check.gd"
## Real home and street, then the original office controller in a 3D view.
const OFFICE = preload("res://bear3d_phase10.tscn")
var game

func launch() -> void:
	game = OFFICE.instantiate()
	g = game
	c = g
	c.testing = true
	c.checkpoint.directory = scratch
	root.add_child(c)
	c.set_process(false)
	s = c.district

func office_step(id: String) -> void:
	check(c.suggested()==id,"suggest "+id)
	key(KEY_E)
	settle()
	check(c.hq.can_stand(c.room_pos) and s.life.time_text()==c.life.clock(),"walkable and shared clock")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name()!="headless":
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	scratch = OS.get_temp_dir().path_join("bear10-"+str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	launch()
	await process_frame
	key(KEY_E)
	settle()
	step(0.4)
	k = g.kitchen
	check(g.in_kitchen and c.save_path.ends_with("bear_office_3d_v1.bin"),"house in private slot")
	if not k: quit(1); return
	x(17.58)
	z(1.04)
	x(7.75)
	z(8.55)
	x(0.33)
	z(7.1)
	at("wash")
	use()
	z(8.55)
	x(7.75)
	z(0)
	x(9.25)
	z(-2.42)
	at("out")
	key(KEY_P)
	key(KEY_3)
	key(KEY_2)
	key(KEY_3)
	key(KEY_P)
	use()
	check(c.outdoors and s.life.bubu.order_id=="pine_01","dispatch and leave")
	key(KEY_1)
	step(15)
	key(KEY_E)
	check(c.life.place=="lobby","reach company")
	key(KEY_E)
	settle()
	step(0.5)
	var r = game.office
	check(r!=null and c.life.place=="office" and r.visible and r.cam.current,"lift to office")
	if not r: quit(1); return
	check(not s.visible and not k.visible,"no other world")
	var entry := c.room_pos
	key(KEY_V)
	check(r.overview,"overview")
	await shot("office")
	var point := Vector2(7.625,4.75)
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.position = r.cam.unproject_position(r.Floor.world(point))
	tap.pressed = true
	c._input(tap)
	settle()
	check(c.room_pos.distance_to(point)<0.14,"screen ray to HQ floor")
	for i in 3:
		var desk := Vector2(c.HQ.DESKS[i],6.375)
		check(c.hq.can_stand(desk) and not c.hq.can_stand(desk+Vector2.DOWN),"walkable desk edge "+str(i))
	key(KEY_V)
	var start := c.room_pos
	c.walk_room(0.1,Vector2.RIGHT)
	check(c.room_pos.x>start.x and c.room_pos!=entry,"manual walk")
	start = c.room_pos
	key(KEY_K)
	check(not r.visible and c.room_pos==start,"original HQ")
	key(KEY_K)
	check(r.visible and c.room_pos==start,"back at same feet")
	key(KEY_C)
	check(c.life.panel=="roster","original roster")
	key(KEY_ESCAPE)
	key(KEY_TAB)
	check(c.outdoors and not r.visible and s.life.lead_id=="bubu","remote")
	key(KEY_TAB)
	check(r.cam.current and c.room_pos==start,"return to office")
	key(KEY_E)
	for i in 200:
		if c.timer>0: break
		c._process(0.05)
	check(c.animation=="work" and r.suite.chair.visible,"work at seat")
	await shot("desk")
	key(KEY_E)
	key(KEY_F2)
	check(not FileAccess.file_exists(c.save_path),"cannot save mid task")
	settle()
	check(c.life.work==1 and s.life.bubu.income==18,"one task and one order")
	key(KEY_F2)
	var saved := c.room_pos
	await close_game()
	launch()
	await process_frame
	key(KEY_F3)
	r = game.office
	check(r!=null and r.visible and c.room_pos==saved and c.life.work==1,"cold office restore")
	if not r: quit(1); return
	var f := FileAccess.open(c.save_path,FileAccess.READ)
	var invalid: Dictionary = f.get_var(false)
	f.close()
	invalid.feet = Vector2(3,8)
	f = FileAccess.open(c.save_path,FileAccess.WRITE)
	f.store_var(invalid)
	f.close()
	var state := c.life
	key(KEY_F3)
	check(c.life==state and c.room_pos==saved,"reject desk interior before swapping")
	key(KEY_F2)
	for id in ["lunch","meeting","work","director"]: office_step(id)
	check(c.life.panel=="boss","assignment")
	key(KEY_2)
	settle()
	check(c.life.flags.has("team"),"team via boss")
	office_step("work")
	check(c.life.work==3 and c.life.flags.get("paid")==100 and c.life.coins==150,"salary")
	act("work")
	check(c.life.coins==150 and s.life.bubu.income==18,"no duplicate salary")
	key(KEY_E)
	settle()
	check(c.outdoors and not r.visible and s.life.together,"reunion after shift")
	key(KEY_1)
	step(15)
	key(KEY_E)
	step(0.4)
	check(g.in_kitchen and g.kitchen.cam.current and c.life.place=="night","back in 3D apartment")
	DirAccess.remove_absolute(c.save_path)
	await close_game()
	DirAccess.remove_absolute(scratch)
	print("BEAR_PHASE10 ","PASS" if failures==0 else "FAIL"," / ",checks)
	quit(0 if failures==0 else 1)
