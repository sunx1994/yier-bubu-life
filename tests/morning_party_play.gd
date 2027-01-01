extends "res://tests/morning_motor_play.gd"
## Isolated launcher session. Use the existing Saturday shortcut, no wallet or date injection.
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	game.start_profiles()
	if not await outing(["sat_start","wash"]): return
	await wait_for(.78,"")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.13,"flat")
	if not game.can_host():
		check(false,"cannot host "+str(game.life.place)+str(game.buttons))
		return
	if not video:
		if not await tap("party_open"): return
		for id in ["party_pick0","party_pick1","party_pick2","party_dish1"]:
			if not await tap(id,.24): return
		if not await tap("party_go",2.1): return
		if not await tap("party_go",.6): return
		press(KEY_TAB)
		await wait_for(.47,"swap")
		if not await tap("party_go",1.32): return
		if not await tap("party_go",1.2,"ordinary"): return
		check(game.gathering.stage=="toast" and game.gathering.recipient==2,"ordinary meal and Tab")
		if not await tap("party_back",.55): return
		check(game.can_host() and game.life.coins==50 and game.life.minutes==470,"cancel before toasting")
	press(KEY_F9)
	await wait_for(1.72,"invite")
	if not await tap("party_pick1",.47) or not await tap("party_pick2",.57): return
	if not await tap("party_dish2",1.36,"menu") or not await tap("party_go",2.8,"welcome"): return
	if not await tap("party_go",1.38,"gift"): return
	if not await tap("party_pick1",.83) or not await tap("party_pick0",.78): return
	if not await tap("party_go",1.93,"offer"): return
	if not await tap("party_go",2.1,"wish"): return
	if not await tap("party_go",1.24,"dinner"): return
	if not await tap("party_photo",1.31,"memory"): return
	for i in 3:
		if not await tap("party_talk",1.46): return
	if not await tap("party_view",1.1,"group"): return
	if not await tap("party_go",2.2,"out"): return
	check(game.gathering==null and game.life.coins==38 and game.life.minutes==515,"returned after one meal")
	press(KEY_F2)
	await wait_for(.72,"saved")
	check(game.slot.last_ok and game.slot.exists(),"manual save")
	press(KEY_F3)
	await wait_for(.85,"loaded")
	check(game.slot.last_ok and game.life.coins==38 and not game.can_host(),"restored after party")
	press(KEY_J)
	await wait_for(1.33,"journal")
	check(game.diary.kind=="party" and game.diary.photo!=null,"photo attached after reload")
	if game.diary.scene!="": press(KEY_ESCAPE)
	await wait_for(.51,"")
	movie = false
	check(game.slot.exists() and game.life.souvenirs.has("house_guests"),"keepsakes")
	print("PARTY PLAY ",frame," frames")
