extends "res://tests/morning_saturday_play.gd"
## Pointer input in the launcher only. Movie prelude really shares Sunday's cake.
## --disable-render-loop --fixed-fps 24 -s res://tests/morning_lunch_play.gd -- OUT movie force
func wait_box(state:String) -> bool:
	for i in 300:
		if game.bento==state: return true
		await wait_for(.01,"")
	check(false,"expected "+state+" got "+game.bento)
	await wait_for(.1,"failed")
	return false

func steps() -> void:
	game.album = out.path_join("photographs")
	var l = game.life
	var sunday:bool = video or "sunday" in OS.get_cmdline_user_args()
	if sunday:
		for id in ["sun_start","sun_yes","wash","out","leave_pair","sun_go","sun_table","sun_pick1","sun_treat"]:
			if not await buttons(id): return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.2,"start")
	if sunday:
		for id in ["sun_share","sun_leave","sat_home","sleep","next"]:
			if not await buttons(id): return
			if id=="sun_share":
				await wait_for(1.09,"cake")
				await wait_for(3.76,"promise")
		check(l.day==8 and l.souvenirs.coffee_date.shared,"Sunday -> Monday")
		await wait_for(1.2,"monday")
	if not await buttons("wake_pair") or not await settle("offer",1.25): return
	if not await buttons("wash") or not await settle("clean",.87): return
	if not await buttons("bento_offer"): return
	await wait_for(1.4,"choose")
	if not await buttons("bento_toast" if sunday else "bento_egg"): return
	await wait_for(1.16,"help")
	if not await buttons("bento_solo" if sunday else "bento_both"): return
	if not await wait_box("packing"): return
	await wait_for(1.24,"rice")
	await wait_for(1.74,"packing")
	await wait_for(1.17,"packed")
	await wait_for(1.8,"bag")
	check(l.flags.has("bento"),"finished packing")
	for id in ["out","leave_pair","guide","lift"]:
		if not await buttons(id): return
	if not await settle("office",1.24): return
	for id in ["phone","bento_chat","bento_reply1","phone_close","work","meeting","lunch"]:
		if not await buttons(id): return
		if id in ["phone","bento_chat","bento_reply1"]:
			await wait_for(1.93 if id=="bento_reply1" else .97,id)
	if not await wait_box("closed"): return
	await wait_for(1.38,"closed")
	if not await buttons("bento_open") or not await wait_box("open"): return
	await wait_for(3.28,"letter")
	check(l.flags.bento.cake==sunday,"letter reflects the previous day")
	if not await buttons("bento_snap"): return
	await wait_for(1.12,"sent")
	if not await buttons("bento_eat"): return
	await wait_for(1.38,"eat")
	if not await settle("finished",1.28): return
	check(l.flags.has("lunch") and l.souvenirs.get("last_bento",{}).get("photo",false),"meal and memory")
	if not await buttons("bento_message"): return
	await wait_for(2.63,"answer")
	for id in ["phone_close","work","director","team","work","leave","guide","night_sofa"]:
		if not await buttons(id): return
		if id=="guide" and not await settle("home",1.1): return
	for i in 180:
		if game.evening.resting: break
		await wait_for(.01,"")
	check(game.evening.resting and l.flags.has("paid") and game.flat.sofa_open(game).contains("照片"),"sofa after payday")
	await wait_for(1.43,"sofa")
	await wait_for(2.76,"memory")
	await wait_for(3.9,"end")
	movie = false
	print("LUNCH PLAY ",frame," frames ",l.day," ",l.minutes," ",l.souvenirs)
