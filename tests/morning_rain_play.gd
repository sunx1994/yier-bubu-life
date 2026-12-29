extends "res://tests/morning_saturday_play.gd"
## Use launcher and pointer events only, no changes to either game state or clock.
func steps() -> void:
	game.album = out.path_join("photographs")
	var l = game.life
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.2,"start")
	for id in ["rain_start","wash","rain_take","out","leave_pair","guide","lift","work","meeting","lunch","work"]:
		if not await buttons(id): return
		match id:
			"rain_start":
				if not await settle("morning",1.18): return
			"rain_take": await wait_for(.93,"umbrella")
			"guide": await wait_for(1.05,"commute")
	if not await settle("message",1.5): return
	for id in ["phone","rain_chat","rain_yes","phone_close","director","team","work","leave"]:
		if not await buttons(id): return
		if id in ["phone","rain_chat","rain_yes"]:
			await wait_for({"phone":1.1,"rain_chat":2.1,"rain_yes":2.2}[id],id)
	if not await settle("office",1.22): return
	check(l.flags.has("paid") and game.rain_waiting(),"pickup after work")
	if not await buttons("rain_pick"): return
	await wait_for(1.6,"street")
	if not await settle("meet",2.08): return
	if not await buttons("rain_share"): return
	await wait_for(1.68,"lean")
	await wait_for(.94,"")
	if not await buttons("rain_walk"): return
	await wait_for(.76,"walk")
	if not await settle("home",1.36): return
	check(game.shift.meet=="home" and game.can_dry(),"arrived together")
	if not await buttons("rain_dry"): return
	await wait_for(.86,"wipe")
	await wait_for(2.94,"dry")
	if not await buttons("rain_tea"): return
	await wait_for(1.52,"tea")
	if not await buttons("rain_toast"): return
	await wait_for(1.38,"toast")
	await wait_for(1.65,"")
	if not await buttons("rain_done"): return
	await wait_for(.86,"rest")
	if not await buttons("night_sofa"): return
	for i in 220:
		if game.evening.resting: break
		await wait_for(.01,"")
	check(game.evening.resting and l.souvenirs.last_rain.day==l.day and game.flat.sofa_open(game).contains("肩膀"),"memory at home")
	await wait_for(1.63,"sofa")
	await wait_for(2.78,"sofa_mid")
	await wait_for(2.33,"sofa_end")
	await wait_for(2.18,"end")
	print("RAIN PLAY ",frame," frames, ",l.day," ",l.minutes," ",l.coins," ",game.shift.money," ",l.souvenirs)
	movie = false
