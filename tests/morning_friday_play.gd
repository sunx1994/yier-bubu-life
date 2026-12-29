extends "res://tests/morning_saturday_play.gd"
## F5 chooser and clicks only. Record from leaving work through the shared evening.
func steps() -> void:
	game.album = out.path_join("photographs")
	var l = game.life
	await wait_for(.88,"start")
	var spontaneous := "spontaneous" in OS.get_cmdline_user_args()
	var route := ["fri_start","wash","out","leave_pair","guide","lift","work"]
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
		check(l.work==3 and game.shift.order=="paid" and game.shift.meet=="booked","Friday shift and real delivery")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(.85,"")
	if not await buttons("leave"): return
	if not await stage("invite"): return
	await wait_for(3.51,"invite")
	if not await buttons("fri_late" if spontaneous else "fri_early"): return
	await wait_for(1.49,"street")
	if not await settle("cinema",1.47): return
	check(game.at_screen(),"entered cinema")
	if not await buttons("cash"): return
	for i in 540:
		if l.panel=="tickets": break
		await wait_for(.01,"")
	await wait_for(2.05,"tickets")
	if not await buttons("pick0" if spontaneous else "pick1"): return
	await wait_for(1.41,"sale")
	if not spontaneous:
		if not await buttons("popcorn"): return
		if not await settle("popcorn",.65): return
	if not await buttons("verify"): return
	if not await settle("admitted",.82): return
	if not await buttons("seat"): return
	if not await stage("ready"): return
	await wait_for(2.25,"seated")
	if not await buttons("fri_begin"): return
	await wait_for(1.45,"title")
	await wait_for(2.26,"screen")
	if not spontaneous:
		if not await stage("offer"): return
		await wait_for(2.96,"pop")
		if not await buttons("fri_take"): return
		await wait_for(.56,"take")
		await wait_for(.64,"taste")
		await wait_for(2.06,"smile")
		if not await buttons("fri_more"): return
		await wait_for(.54,"give")
		await wait_for(.56,"crunch")
		await wait_for(2.34,"both")
		if not await buttons("fri_watch"): return
		await wait_for(.65,"whale")
	if not await stage("credits"): return
	await wait_for(3.28,"credits")
	check(l.minutes==(1320 if spontaneous else 1200) and l.coins==(138 if spontaneous else 133),"film and ticket once")
	if not await buttons("fri_home"): return
	await wait_for(2.45,"exit")
	if not await settle("home",1.86): return
	if not await buttons("fri_sofa"): return
	if not await stage("talk"): return
	await wait_for(1.97,"stub")
	await wait_for(2.02,"question")
	if not await buttons("fri_story" if spontaneous else "fri_us"): return
	await wait_for(1.25,"answer")
	await wait_for(2.48,"reply")
	if not await buttons("fri_keep"): return
	await wait_for(3.05,"keepsake")
	if not await buttons("fri_put"): return
	await wait_for(2.05,"kept")
	var m:Dictionary = game.Screening.memory(l)
	check(m.get("answer")==("story" if spontaneous else "us") and m.get("share")==("" if spontaneous else "both"),"saved only real choices")
	if not await buttons("night_bed"): return
	for i in 420:
		if game.phase==game.Phase.BEDSIDE: break
		await wait_for(.01,"")
	await wait_for(1.54,"bed")
	if not await buttons("night_tuck"): return
	await wait_for(3.08,"quilt")
	if not await buttons("next"): return
	await wait_for(.87,"morning")
	if not await buttons("wake_pair"): return
	await wait_for(4.95,"tomorrow")
	check(l.day==6 and l.place=="home" and game.note.contains(game.Screening.next_morning(m)),"Saturday morning")
	print("FRIDAY PLAY ",frame," frames, ",l.clock()," ",l.coins," ",game.shift.money," ",m)
	movie = false

func stage(which:String) -> bool:
	for i in 460:
		if game.friday.scene==which: return true
		await wait_for(.01,"")
	check(false,"expected "+which+", got "+game.friday.scene+" at "+game.life.place)
	await wait_for(.1,"failed")
	return false
