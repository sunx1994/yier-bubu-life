extends "res://tests/morning_saturday_play.gd"
## Same live launcher, real pointer events. "movie" plays Saturday first to
## earn a real keepsake. The recording runs continuously from Saturday home.
func steps() -> void:
	game.album = out.path_join("photographs")
	var l = game.life
	if video:
		video = false
		await super.steps()
		if failures: return
		video = true
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.25,"start_sun")
	if video:
		for id in ["night_bed","night_tuck","next","wake_pair"]:
			if not await buttons(id) or not await settle("before_"+id,1.17): return
	else:
		if not await buttons("sun_start") or not await settle("awake"): return
	for i in 210:
		if game.inviting=="ask": break
		await wait_for(.01,"")
	await wait_for(1.35,"invite")
	check(game.inviting=="ask","invitation appears without input")
	if video: check(game.coffee.recall(game).contains("昨天送你的薄荷猫"),"real Saturday gift remembered")
	for id in ["sun_yes","wash","out","leave_pair","sun_go","sun_table","sun_pick0","sun_treat","sun_share"]:
		if not await buttons(id): return
		if id=="sun_share": await wait_for(.96,"passing")
		if not await settle(id,.53 if id=="sun_share" else 1.49 if id.begins_with("sun_") else .64): return
	await wait_for(1.15,"sweet")
	await wait_for(1.69,"shared")
	for id in ["sun_chat","sun_snap","sun_leave","sat_home","phone","phone_album","album_frame","phone_close"]:
		if not await buttons(id): return
		if not await settle("sunday_"+id,1.94 if id not in ["phone","sun_leave"] else .68): return
	await wait_for(.57,"daylight")
	check(l.place=="night" and l.day==7 and l.minutes<1080 and not game.flat.night_light(l),"Sunday home during daylight")
	check(l.souvenirs.get("coffee_date",{}).get("shared",false),"shared the cake")
	check(game.memories.print_image!=null and game.memories.framed.begins_with("cafe-"),"cafe snap in frame")
	if not await buttons("night_sofa"): return
	await wait_for(2.16,"sofa")
	await wait_for(2.85,"together")
	await settle("sunday_home",1.6)
	print("SUNDAY MOVIE ",frame," frames, ",l.coins," coins, ",game.shift.money," Bubu, ",l.souvenirs)
	movie = false
