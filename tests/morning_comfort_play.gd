extends "res://tests/morning_saturday_play.gd"
## F5 chooser and clicks only. Record from leaving work through the shared evening.
func steps() -> void:
	game.album = out.path_join("photographs")
	var l = game.life
	await wait_for(.88,"start")
	var peaceful := "peaceful" in OS.get_cmdline_user_args()
	var route := ["care_start","wash","out","leave_pair","guide","lift","work"]
	if not peaceful: route.append_array(["pair_switch","pair_order","pair_pick","pair_drop","pair_meet","pair_switch"])
	route.append_array(["meeting","lunch","work","director","team","work"])
	for id in route:
		if not await buttons(id): return
		if id=="work" and l.work==0:
			for i in 240:
				if game.animation=="work": break
				await wait_for(.01,"")
		if id in ["pair_pick","pair_drop"]:
			for i in 520:
				if game.shift.target=="": break
				await wait_for(.01,"")
	if not await settle("office",.65): return
	if peaceful:
		check(l.work==3 and game.shift.order=="none" and game.shift.meet=="none","no order or prior plans")
	else:
		check(l.work==3 and game.shift.order=="paid" and game.shift.meet=="booked","Thursday shift and real delivery")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(.85,"")
	if not await buttons("leave"): return
	if not await settle("gate",1.37): return
	if not await buttons("care_ask"): return
	await wait_for(1.03,"notice")
	await wait_for(2.28,"reply")
	if not await buttons("care_walk"): return
	await wait_for(2.05,"walk")
	if not await settle("home",1.58): return
	var start:int = l.minutes
	if not await buttons("care_sit"): return
	for i in 400:
		if game.care.scene=="sit": break
		await wait_for(.01,"")
	check(game.care.scene=="sit","both made it to sofa")
	await wait_for(2.63,"ask")
	await wait_for(2.25,"choice")
	if peaceful:
		if not await buttons("care_space"): return
	else:
		if not await buttons("care_listen"): return
		await wait_for(3.45,"listen")
		if not await buttons("care_water"): return
		await wait_for(1.42,"cup")
		if not await buttons("care_pass"): return
		await wait_for(.34,"pass")
		await wait_for(1.6,"sip")
		await wait_for(2.1,"warm")
		if not await buttons("care_cover"): return
	await wait_for(1.18,"blanket")
	await wait_for(2.84,"covered")
	if not await buttons("care_quiet" if peaceful else "care_near"): return
	await wait_for(2.03,"rest")
	await wait_for(2.5,"peace")
	if not await buttons("care_done"): return
	await wait_for(2.86,"after")
	var record:Dictionary = game.Care.memory(l)
	check(l.minutes==start+20 and l.flags.has("relax") and record.get("close")==(not peaceful) and record.get("water")==(not peaceful),"single rest and correct memory")
	if not await buttons("dinner"): return
	if not await buttons("share_meal"): return
	for i in 380:
		if game.animation=="dinner": break
		await wait_for(.01,"")
	await wait_for(1.62,"dinner")
	if not await settle("evening",.62): return
	if not await buttons("night_bed"): return
	for i in 500:
		if game.phase==game.Phase.BEDSIDE: break
		await wait_for(.01,"")
	await wait_for(1.92,"bed")
	if not await buttons("night_tuck"): return
	await wait_for(3.17,"quilt")
	if not await buttons("next"): return
	await wait_for(.81,"morning")
	if not await buttons("wake_pair"): return
	await wait_for(2.22,"stretch")
	await wait_for(2.87,"tomorrow")
	check(l.day==5 and l.place=="home" and game.note.contains(game.Care.morning(record)),"Friday callback")
	print("COMFORT PLAY ",frame," frames, ",l.clock()," ",l.coins," ",game.shift.money," ",record)
	movie = false
