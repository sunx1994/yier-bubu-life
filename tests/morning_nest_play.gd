extends "res://tests/morning_diary_play.gd"
## Start with a copy of the week produced by morning_diary_play.gd prepare.
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("before.bin")
	press(KEY_F3)
	await wait_for(.86,"load")
	var l = game.life
	var starting:int = l.coins
	var clock:int = l.minutes
	check(l.day==7 and l.place=="night" and l.souvenirs.has("薄荷猫"),"Sunday after the café, with Saturday's toy")
	if failures: return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.54,"home")
	for action in [
		["open",3.6,"catalogue"],["suggest",2.7,"shelf"],["buy_sofa",2.2,"cushions"],
		["buy_lamp",1.78,"lamp"],["move",2.35,"move"],["buy_plant",1.98,"plant"],
		["photos",2.55,"photos"],["reverse",1.4,"swap"],["put_window",2.18,"window"],["put_tv",2.18,"console"],
		["toys",1.78,"toy"],["set_desk",1.95,"desk"],["set_shelf",2.58,"display"],
		["review",2.74,"review"],["yes",3.56,"done"],["back",1.82,"after"]]:
		if not await buttons("nest_"+action[0]): return
		await wait_for(action[1],action[2])
		if action[0]=="review": check(l.coins==starting and not l.shelf,"no early purchases")
	check(l.shelf and l.plant and l.lamp and l.sofa and l.coins==starting-79 and l.minutes==clock,"original prices and clock")
	check(game.nest.toys.get("shelf")=="薄荷猫" and game.nest.spot=="tv" and game.nest.complete(),"actual collectibles")
	if failures: return
	game.slot.path = out.path_join("after.bin")
	press(KEY_F2)
	await wait_for(1.36,"saved")
	press(KEY_F3)
	await wait_for(1.48,"reload")
	check(game.life!=l and game.life.coins==starting-79 and game.nest.toys.get("shelf")=="薄荷猫" and game.nest.complete(),"restore")
	if not await buttons("nest_zoom"): return
	await wait_for(4.1,"together")
	if not await buttons("nest_back"): return
	await wait_for(1.28,"kept")
	if not await buttons("log_open"): return
	await wait_for(1.23,"week")
	for i in game.diary.kinds.size():
		if game.diary.kind=="nest": break
		if not await buttons("log_other"): return
	check(game.diary.kind=="nest","the new corner is in the diary")
	await wait_for(3.45,"entry")
	if not await buttons("log_close"): return
	await wait_for(1.6,"last")
	movie = false
	print("NEST PLAY ",frame," frames, ",starting," -> ",game.life.coins," at ",game.life.clock())
