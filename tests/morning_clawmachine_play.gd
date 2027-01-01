extends "res://tests/morning_hobbies_play.gd"

func steps() -> void:
	await play_claw_route()
	check(completed,"returned to display rack")

var completed := false

func play_claw_route() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	game.start_profiles()
	if not await outing(["sat_start"]): return
	await wait_for(.61,"")
	for sound in ["tap","stamp","pop","done"]:
		game.audio.sound_for(sound).save_to_wav(out.path_join(sound+".wav"))
	movie = video
	frame = 0
	pressed_at = -1.
	press(KEY_P)
	await wait_for(.93,"")
	if not await action("phone_studio",1.65): return
	if not await action("box_next",1.15): return
	if not await action("box_wish",1.6,"wish"): return
	if not await action("box_exit",.58): return
	movie = false
	var mark := frame
	if not await outing(["wash","out","leave_pair","sat_go","service","es_up"]): return
	await wait_for(.58,"mall")
	frame = mark
	movie = video
	pressed_at = -1.
	await wait_for(1.5,"")
	if not await action("plush_open",2.8,"aim"): return
	check(game.pendant!=null and game.pendant_view!=null,"3D view loaded")
	if not game.pendant or not game.pendant_view: return
	var s = game.pendant
	check(s.target==1,"wish carried into mall")
	print("DROP ",frame)
	press(KEY_E)
	await wait_for(4.89,"miss")
	check(s.rig.phase=="aim","retry")
	if not await action("plush_swap",1.54,"swap"): return
	if not await action("plush_view",1.32): return
	hold(KEY_S,true)
	await wait_for(17./24.-.001,"")
	hold(KEY_S,false)
	await wait_for(1.36,"side")
	print("AXIS ",s.rig.axis())
	if not await action("plush_view",1.37,"align"): return
	print("DROP ",frame)
	if not await action("plush_drop",1.43,"close"): return
	await wait_for(1.11,"lift")
	await wait_for(1.49,"carry")
	await wait_for(3.21,"prize")
	check(s.mode=="prize" and s.data.last==1 and s.saved,"win")
	if s.mode!="prize": return
	print("GIFT ",frame)
	if not await action("plush_give",2.14,"gift"): return
	print("PHOTO ",frame)
	if not await action("plush_photo",1.87,"photo"): return
	check(s.data.gift and s.data.photo!="" and s.saved,"gift photo")
	if not await action("plush_back",.8): return
	movie = false
	mark = frame
	if not await outing(["directory","level1","mall_exit","sat_home"]): return
	await wait_for(.65,"home")
	frame = mark
	movie = video
	pressed_at = -1.
	await wait_for(1.3,"")
	if not await action("studio_shelf",1.36,"rack"): return
	if not await action("plush_shelf",1.74,"shelf"): return
	if not await action("plush_pin",1.03): return
	if not await action("plush_pin",1.29,"pinned"): return
	check(game.pendant.saved and game.pendant.data.hang==1,"display")
	if not await action("plush_back",1.5,"end"): return
	movie = false
	completed = true
	print("CLAW PLAY ",frame," frames")
