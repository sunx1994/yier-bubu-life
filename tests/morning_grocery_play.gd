extends "res://tests/morning_saturday_play.gd"
## F5 chooser and clicks only. Record from leaving work through the shared evening.
func steps() -> void:
	game.album = out.path_join("photographs")
	var l = game.life
	await wait_for(.88,"start")
	var spontaneous := "spontaneous" in OS.get_cmdline_user_args()
	var route := ["veg_start","wash","out","leave_pair","guide","lift","work"]
	if not spontaneous: route.append_array(["pair_switch","pair_order","pair_pick","pair_drop","pair_meet","pair_switch"])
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
	if spontaneous:
		check(l.work==3 and game.shift.order=="none" and game.shift.meet=="none","no order or prior plans")
	else:
		check(l.work==3 and game.shift.order=="paid" and game.shift.meet=="booked","Wednesday shift and real delivery")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(.85,"")
	if not await buttons("leave"): return
	if not await settle("gate",1.37): return
	if not await buttons("veg_go"): return
	await wait_for(2.55,"market")
	if not await buttons("veg_right" if spontaneous else "veg_left"): return
	await wait_for(.12,"pick")
	await wait_for(1.57,"second")
	if not await buttons("veg_left" if spontaneous else "veg_right"): return
	await wait_for(1.52,"cart")
	if not await buttons("veg_bill"): return
	await wait_for(1.34,"bill")
	if not await buttons("veg_yier" if spontaneous else "veg_split"): return
	await wait_for(1.54,"bag")
	if spontaneous:
		check(game.shift.money==0 and l.coins==138,"Yier treats")
	else:
		check(game.shift.money==14 and l.coins==146,"paid once")
	if not await buttons("veg_home"): return
	await wait_for(1.74,"walk")
	if not await settle("home",1.65): return
	if not await buttons("veg_cook"): return
	await wait_for(.65,"together")
	for i in 380:
		if game.basket.scene=="board": break
		await wait_for(.01,"")
	await wait_for(1.45,"kitchen")
	if not await buttons("veg_cut"): return
	await wait_for(.34,"cut")
	await wait_for(1.62,"")
	if not await buttons("veg_add"): return
	await wait_for(.32,"pour")
	await wait_for(1.28,"")
	if not await buttons("veg_stir"): return
	await wait_for(.75,"pot")
	await wait_for(2.45,"soup")
	if not await buttons("veg_serve"): return
	for i in 400:
		if game.animation=="cook": break
		await wait_for(.01,"")
	check(game.breakfast.sharing and game.animation=="cook","eating together")
	await wait_for(1.62,"dinner")
	await wait_for(1.47,"talk")
	if not await settle("after",.83): return
	check(l.flags.get("cook",false) and l.souvenirs.get("last_soup",{}).get("state")=="shared","real memory")
	check(l.souvenirs.get("last_soup",{}).get("items")==([1,2] if spontaneous else [0,3]),"recipe matches the shopping cart")
	if not await buttons("night_sofa"): return
	for i in 300:
		if game.evening.resting: break
		await wait_for(.01,"")
	await wait_for(1.5,"sofa")
	await wait_for(2.8,"score")
	await wait_for(3.74,"end")
	print("GROCERY PLAY ",frame," frames, ",l.clock()," ",l.coins," ",game.shift.money," ",l.souvenirs)
	movie = false
