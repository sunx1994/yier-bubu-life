extends "res://tests/morning_ride_play.gd"
## Input-only route from the launcher. Redirect the photo to the test output.
## Godot --disable-render-loop --fixed-fps 24 -s res://tests/morning_stroll_play.gd -- OUT movie force
func steps() -> void:
	game.album = out
	for id in ["wake_pair","wash","breakfast","share_meal","out","leave_pair","guide","lift",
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
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.2,"office")
	if not await buttons("leave"): return
	for i in 440:
		if game.offer_stroll(): break
		await wait_for(.01,"")
	await wait_for(1.6,"meet")
	check(game.shift.meet=="met" and game.life.coins==150 and game.shift.money==18,"two paychecks")
	if not await buttons("walk_start"): return
	for i in 420:
		if game.stage and game.curtain<=0.: break
		await wait_for(.01,"")
	await wait_for(1.22,"arrival")
	if not await buttons("walk_hand"): return
	await wait_for(1.39,"hold")
	if not await buttons("walk_go"): return
	await wait_for(2.08,"walk")
	if not await buttons("walk_view"): return
	await wait_for(1.63,"bridge")
	if not await buttons("walk_view"): return
	if not await buttons("walk_hand"): return
	await wait_for(1.15,"release")
	if not await buttons("walk_hand"): return
	await wait_for(1.4,"again")
	for i in 410:
		if game.stroll and not game.stroll.guide: break
		await wait_for(.01,"")
	await wait_for(.66,"bench")
	if not await buttons("walk_sit"): return
	await wait_for(3.65,"seated")
	if not await buttons("walk_talk"): return
	await wait_for(1.15,"chat")
	await wait_for(2.84,"reply")
	if not await buttons("walk_photo"): return
	await wait_for(.73,"")
	if not await buttons("walk_pose"): return
	await wait_for(.82,"smile")
	if not await buttons("walk_snap"): return
	await wait_for(.99,"saved")
	check(FileAccess.file_exists(game.stage.last_photo),"clean photo on disk")
	if not await buttons("walk_photo"): return
	if not await buttons("walk_up"): return
	await wait_for(3.1,"leaving")
	if not await buttons("walk_home"): return
	await wait_for(1.13,"street")
	check(game.life.place=="street" and not game.stage and game.has_route,"continue on the 2D street")
	for i in 710:
		if game.life.place=="night": break
		await wait_for(.01,"")
	await wait_for(1.95,"home")
	movie = false
	check(game.life.place=="night" and game.shift.meet=="home" and game.life.coins==150 and game.shift.money==18,"home with both wallets")
	print("River ",game.life.clock(),"  Yier ",game.life.coins,"  Bubu ",game.shift.money)
