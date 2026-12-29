extends SceneTree
## godot --headless --path . -s tests/bear3d_phase7_check.gd
## For graphical evidence pass -- <temporary directory> with a real display.
const Game = preload("res://scripts/bear3d_lab/phase7.gd")
const SCENE = preload("res://bear3d_phase7.tscn")
var c: Game
var s: Game.District
var checks := 0
var failures := 0
var folder := ""
var scratch := ""

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ",label)

func key(k: Key) -> void:
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = k
	c._input(e)

func settle() -> void:
	for i in 450:
		if c.timer <= 0 and c.room_dest.x < 0: return
		c._process(0.08)
	check(false,"stuck action "+c.room_action)

func act(id: String) -> void:
	c.request(id)
	settle()
	print("ROUTE ",id," ",c.life.place," ",c.life.clock()," ",c.life.coins," Bubu=",s.life.bubu.activity,"/",s.life.bubu.income)
	check(s.life.day()+1 == c.life.day and s.life.time_text() == c.life.clock(),"shared time "+id)

func step(seconds: float) -> void:
	for i in roundi(seconds*10): c._process(0.1)

func shot(label: String) -> void:
	if folder.is_empty(): return
	# Capture the room once its original entrance fade has finished.
	if not c.outdoors and c.fade > 0: step(0.3)
	c.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png(folder.path_join(label+".png"))==OK,label+" captured")

func launch() -> void:
	c = SCENE.instantiate()
	c.testing = true
	c.checkpoint.directory = scratch
	root.add_child(c)
	c.set_process(false)
	s = c.district

func close_game() -> void:
	# Never replace a 3D world from inside the frame_post_draw callback.
	await process_frame
	c.queue_free()
	for i in 3: await process_frame

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name() != "headless":
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	scratch = OS.get_temp_dir().path_join("bear7-"+str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	launch()
	await process_frame
	check(c.life.place == "bed" and not c.outdoors and not s.hud.visible,"indoor spawn")
	check(c.save_path != c.Life.FILE and c.save_path != s.slot.FILENAME and not FileAccess.file_exists(c.save_path),"isolated")
	check(not s.is_processing() and not s.is_processing_unhandled_input(),"single driver")
	key(KEY_E)
	settle()
	check(c.life.place == "home","wake with E")
	act("wash")
	act("breakfast")
	await shot("home")
	key(KEY_P)
	key(KEY_5)
	key(KEY_2)
	key(KEY_3)
	check(not s.yier.slot_on("Pack") and not s.bubu.slot_on("Top") and s.bubu.slot_on("Pack"),"independent wear")
	await shot("closet")
	key(KEY_ESCAPE)
	key(KEY_3)
	key(KEY_O)
	key(KEY_2)
	key(KEY_3)
	check(s.life.bubu.order_id == "nut_02" and s.day_state.meet_at == c.off_time()*20,"plan with shift")
	var before := s.life.ticks
	step(2)
	key(KEY_E)
	check(s.life.ticks == before and c.life.place == "home","handset blocks E")
	await shot("plans")
	key(KEY_P)
	act("out")
	check(c.outdoors and s.hud.visible and s.visible and c.life.place=="street","out")
	key(KEY_M)
	check(c.phone.page=="map" and not s.hud.visible,"map")
	key(KEY_TAB)
	key(KEY_F)
	step(2)
	check(s.life.lead_id=="yier" and s.life.ticks==before and not s.riders,"street blocked")
	await shot("map")
	key(KEY_P)
	key(KEY_1)
	step(3)
	await shot("street")
	key(KEY_F2)
	var pos := s.life.yier.pos
	var timestamp := s.life.ticks
	check(FileAccess.file_exists(c.save_path),"write")
	key(KEY_O)
	step(2)
	key(KEY_F3)
	check(s.life.ticks == timestamp and s.life.yier.pos == pos and s.selected_order().id=="nut_02" and s.life.bubu.order_id=="nut_02","active order, preview, path restored")
	check(not s.yier.slot_on("Pack") and not s.bubu.slot_on("Top"),"outfit restored")
	var cafe_point := s.life.yier.pos
	key(KEY_E)
	check(c.life.place=="store" and c.store.kind=="cafe" and not c.outdoors,"cafe portal")
	await shot("cafe")
	key(KEY_F2)
	act("shop_exit")
	check(c.outdoors and s.life.yier.pos==cafe_point,"cafe preserves outside feet")
	key(KEY_F3)
	check(c.life.place=="store" and c.store.kind=="cafe","cafe reload")
	act("shop_exit")
	key(KEY_1)
	key(KEY_ESCAPE)
	step(1)
	check(s.life.ticks==timestamp,"pause")
	key(KEY_ESCAPE)
	step(11)
	check(s.life.at_place(s.life.yier,"office"),"company")
	key(KEY_E)
	check(c.life.place=="lobby" and not c.outdoors,"entered lobby")
	act("lift")
	check(c.life.place=="office" and not s.hud.visible and not s.visible,"real office")
	var feet := c.room_pos
	key(KEY_TAB)
	step(1)
	check(c.outdoors and s.life.lead_id=="bubu" and not s.yier.visible,"remote Bubu")
	await shot("bubu")
	key(KEY_F2)
	key(KEY_TAB)
	key(KEY_F3)
	check(c.outdoors and s.life.lead_id=="bubu" and not s.yier.visible and c.life.place=="office","remote save")
	key(KEY_TAB)
	check(not c.outdoors and c.life.place=="office" and c.room_pos==feet,"return to desk")
	act("work")
	check(c.life.work==1 and s.life.bubu.income==14 and s.life.yier.income==0,"work and delivery")
	act("lunch")
	act("meeting")
	await shot("office")
	var desk := c.room_pos
	key(KEY_F2)
	act("work")
	key(KEY_F3)
	check(c.life.work==1 and c.room_pos==desk and c.life.flags.has("meeting"),"desk restore")
	act("work")
	act("director")
	check(c.life.panel=="boss","choose")
	act("team")
	var wallet := c.life.coins
	act("work")
	check(c.life.work == 3 and c.life.coins==wallet+c.life.total_pay() and s.life.yier.income==0,"exactly one wage")
	check(s.life.bubu.income==14 and s.life.bubu.leisure=="office","delivery paid once and pickup")
	await shot("paid")
	act("leave")
	check(c.outdoors and s.life.together and s.life.met_day==0,"pickup")
	await shot("reunion")
	var button := InputEventMouseButton.new()
	button.button_index = MOUSE_BUTTON_LEFT
	button.pressed = true
	c._input(button)
	var orbit := InputEventMouseMotion.new()
	orbit.relative = Vector2(PI/0.0055,23)
	c._input(orbit)
	button.pressed = false
	c._input(button)
	check(absf(s.camera.yaw)<0.001,"turn camera without changing destination")
	await shot("together")
	key(KEY_1)
	step(15)
	check(s.life.at_place(s.life.yier,"home"),"home")
	key(KEY_E)
	check(c.life.place=="night" and not c.outdoors,"entered home")
	await shot("night")
	act("sleep")
	act("next")
	check(c.life.day==2 and c.life.work==0 and s.life.bubu.income==14,"overnight")
	check(s.life.bubu.energy>=80 and s.life.bubu.fullness>=40,"both rested at home")
	act("wake")
	act("wash")
	act("out")
	key(KEY_F)
	check(s.riders!=null,"board")
	if s.riders:
		for i in 34: s.ride_step(1,0,false,.1)
		await shot("ride")
		key(KEY_P)
		var stopped := s.drive.center
		step(1)
		check(s.drive.center==stopped,"phone freezes bike")
		key(KEY_P)
		key(KEY_F)
		check(s.riders!=null,"moving exit refused")
		for i in 10: s.ride_step(0,0,true,.1)
		s.day_state.to_room(c.life)
		key(KEY_F)
		check(not s.riders and s.life.yier.pos.distance_to(s.life.bubu.pos)>2.2,"both exited")
		var parked := s.drive.center
		check(parked.z < -2,"rode across bridge")
		key(KEY_1)
		step(6)
		key(KEY_E)
		check(c.life.place=="lobby","ride to office")
		act("lift")
		key(KEY_F2)
		var file := c.save_path
		await close_game()
		launch()
		await process_frame
		key(KEY_F3)
		check(c.life.place=="office" and c.life.day==2 and s.drive.center==parked and not s.bubu.slot_on("Top"),"cold reload with parked bike")
		await shot("reload")
		var saved := FileAccess.open(file,FileAccess.READ)
		var row: Dictionary = saved.get_var(false)
		saved.close()
		row.district.ticks += 20
		var mismatched := FileAccess.open(file,FileAccess.WRITE)
		mismatched.store_var(row)
		mismatched.close()
		check(not c.checkpoint.read_into(c),"reject clocks from two different instants")
		var corrupt := FileAccess.open(file,FileAccess.WRITE)
		corrupt.store_var({"v":1,"room":{},"district":{}})
		corrupt.close()
		var old := c.life
		var old_day := s.life
		key(KEY_F3)
		check(c.life==old and s.life==old_day,"bad snapshot leaves both halves untouched")
		c.interact("reset")
		check(c.life.day==1 and c.life.place=="bed" and s.life.bubu.income==0 and not c.outdoors,"reset both worlds")
		c.life.flags.partner = 4
		key(KEY_TAB)
		check(c.life.flags.partner == 4 and s.life.lead_id=="bubu","colleague independent of lead")
		key(KEY_TAB)
		c.life.minutes = 1439
		s.day_state.from_room(c.life)
		key(KEY_TAB)
		step(2)
		check(s.life.day()==0 and c.life.day==1 and c.life.minutes==1439,"no street-only rollover")
		key(KEY_TAB)
		c.life.job = 1
		c.life.minutes = 450
		c.life.day = 6
		c.new_pair()
		act("wake")
		act("wash")
		act("out")
		key(KEY_3)
		check(s.day_state.meet_at<0 and c.portal()=="home","weekend does not schedule work")
		key(KEY_E)
		check(c.life.place=="night","weekend reentry")
		act("out")
		check(c.outdoors and c.portal()=="home","weekend second exit")
	await close_game()
	DirAccess.remove_absolute(scratch.path_join("bear_commute_3d_v1.bin"))
	DirAccess.remove_absolute(scratch)
	await process_frame
	print("BEAR_PHASE7 ", "PASS" if failures==0 else "FAIL"," / ",checks," checks")
	quit(0 if failures==0 else 1)
