extends "res://tests/morning_saturday_play.gd"
## Run via launcher with a fresh private output folder. No inventory injection.
func steps() -> void:
	game.slot.path = out.path_join("day.bin")
	game.album = out.path_join("photos")
	if not await buttons("wake_pair"): return
	if not await settle("awake",.45): return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(.75,"before")
	for id in ["open","pick_1","who_1","pick_3","walk","save"]:
		if not await buttons("style_"+id): return
		await wait_for(1.27 if id in ["pick_3","walk","save"] else .56,id)
	var expected := [game.Looks.PRESETS[1],game.Looks.PRESETS[3]]
	check(game.Looks.read(game.life)==expected,"confirmed pair")
	for id in ["greet_pair","embrace"]:
		if not await buttons(id): return
	await wait_for(4.53,"hug")
	for id in ["wash","breakfast","share_meal","out","leave_pair"]:
		if not await buttons(id): return
		if not await settle(id,.72): return
	for i in 300:
		if game.offer_ride(): break
		await wait_for(.01,"")
	await wait_for(1.1,"street")
	var door:Vector2 = game.life.position
	for goal in [door-Vector2(300,0),door]:
		click(goal-Vector2(game.camera_x,game.camera_y))
		await wait_for(.77,"")
		if not await settle("pavement",.5): return
		check(game.life.position.distance_to(goal)<22.,"2D street walk")
	if not await buttons("ride_start"): return
	for i in 420:
		if game.stage and game.curtain<=0.: break
		await wait_for(.01,"")
	check(game.stage!=null and game.stage.outdoor_hats.size()==2,"both dressed outside")
	await wait_for(2.2,"outside")
	if not await buttons("ride_board"): return
	await wait_for(2.75,"helmets")
	check(game.Looks.read(game.life)==expected,"boarding preserved pair")
	if not await buttons("ride_back"): return
	for i in 220:
		if not game.stage and game.curtain<=0.: break
		await wait_for(.01,"")
	await wait_for(1.35,"street_again")
	check(game.life.place=="street" and game.daily.pair==expected,"2D restores confirmed pair")
	movie = false
	# Let the existing day play through. Resume capture with the same two actors.
	var resume_at := frame
	for id in ["guide","lift",
		"work","pair_switch","pair_order","pair_pick","pair_drop","pair_meet","pair_switch",
		"meeting","lunch","work","director","team","work"]:
		if not await buttons(id): return
		if id=="work" and game.life.work==0:
			for i in 240:
				if game.animation=="work": break
				await wait_for(.01,"")
			await wait_for(.93,"")
		if id in ["pair_pick","pair_drop"]:
			for i in 520:
				if game.shift.target=="": break
				await wait_for(.01,"")
			await wait_for(.48,"")
	for i in 520:
		if game.life.work==3 and game.timer<=0: break
		await wait_for(.01,"")
	if not await buttons("leave"): return
	for i in 440:
		if game.offer_stroll(): break
		await wait_for(.01,"")
	check(game.shift.meet=="met" and game.life.flags.has("paid"),"off work together")
	movie = video
	frame = resume_at
	pressed_at = -1.
	await wait_for(1.54,"reunion")
	if not await buttons("guide"): return
	for i in 680:
		if game.life.place=="night": break
		await wait_for(.01,"")
	await wait_for(1.24,"home")
	if not await buttons("night_sofa"): return
	for i in 520:
		if game.animation=="relax": break
		await wait_for(.01,"")
	await wait_for(3.25,"lean")
	check(game.evening.resting and game.daily.pair==expected,"still dressed on sofa")
	await wait_for(4.77,"rested")
	if not await buttons("night_bed"): return
	for i in 480:
		if game.phase==game.Phase.HUG: break
		await wait_for(.01,"")
	await wait_for(1.72,"pajamas")
	check(game.daily.pair.is_empty() and game.Looks.read(game.life)==expected,"sleepwear only at bedtime")
	await wait_for(2.17,"goodnight")
	if not await buttons("night_tuck"): return
	await wait_for(6.01,"quilt")
	if not await buttons("next"): return
	await wait_for(1.35,"morning")
	if not await buttons("wake_pair"): return
	await wait_for(5.94,"tomorrow")
	check(game.life.day==2 and game.daily.pair==expected,"dressed again tomorrow")
	movie = false
	print("DAILY PLAY ",frame," frames")
