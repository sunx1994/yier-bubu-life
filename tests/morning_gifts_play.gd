extends "res://tests/morning_beach_play.gd"
## Isolated launcher replay, only player inputs. The recording begins on arrival.
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await outing(["sat_start","style_open","style_pick_1","style_who_1","style_pick_3","style_save","wash","out","leave_pair"]): return
	if not await outing(["trip_open","trip_rail","rail_open"]): return
	if not await buttons("trip_go") or not await at_stop("ready"): return
	if not await buttons("trip_go") or not await at_stop("travel"): return
	if not await buttons("trip_back"): return
	for i in 260:
		if game.can_transit(): break
		await wait_for(.01,"")
	var l = game.life
	var start:int = l.minutes
	var other:int = game.shift.money
	if not await buttons("rail_open") or not await stage("hall"): return
	for id in ["rail_go","rail_b","rail_go","rail_go"]:
		if not await buttons(id): return
	if not await stage("ready") or not await buttons("rail_go"): return
	if not await stage("travel") or not await buttons("rail_go") or not await stage("arrive"): return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.27,"")
	if not await buttons("rail_go") or not await stage("shore"): return
	await wait_for(1.69,"pier")
	if not await buttons("rail_beach") or not await stage("beach"): return
	var d = game.express.beach
	await wait_for(1.07,"sand")
	for i in 3:
		if i>0:
			if not await buttons("rail_shell") or not await pause_on_sand(): return
			await wait_for(.52,"")
		if not await buttons("rail_go"): return
		await wait_for(.72,"shell" if i==1 else "")
		if not await pause_on_sand(): return
	check(d.found.count(true)==3,"three finds")
	if not await buttons("rail_back") or not await stage("shore"): return
	await wait_for(.62,"")
	if not await buttons("rail_gifts") or not await stage("gifts"): return
	await wait_for(1.86,"shop")
	if not await buttons("rail_b"): return
	await wait_for(1.2,"sail")
	if not await buttons("rail_c"): return
	await wait_for(1.31,"chime")
	if not await buttons("rail_go"): return
	await wait_for(1.25,"purchase")
	if not await buttons("rail_go"): return
	await wait_for(1.32,"wrapped")
	check(l.coins==22 and game.shift.money==other,"one wind chime")
	if not await buttons("rail_write"): return
	await wait_for(1.38,"card")
	if not await buttons("rail_a"): return
	await wait_for(1.51,"tower")
	if not await buttons("rail_b"): return
	await wait_for(1.29,"bay")
	if not await buttons("rail_hand"): return
	await wait_for(2.15,"note")
	if not await buttons("rail_go"): return
	await wait_for(.51,"post")
	await wait_for(1.83,"sent")
	if not await buttons("rail_go") or not await stage("shore"): return
	await wait_for(.91,"")
	if not await buttons("rail_back"): return
	await wait_for(5.39,"back")
	check(not game.excursion and game.can_transit() and l.minutes==start+120,"return included")
	if not await outing(["sat_home"]): return
	await wait_for(1.27,"home")
	if not await buttons("case_open"): return
	await wait_for(1.35,"parcel")
	if not await buttons("case_do"): return
	await wait_for(1.23,"hug")
	await wait_for(1.42,"")
	if not await buttons("case_shell"): return
	await wait_for(1.2,"tray")
	if not await buttons("case_next"): return
	await wait_for(.47,"")
	if not await buttons("case_next"): return
	if not await buttons("case_do"): return
	await wait_for(1.36,"listen")
	if not await buttons("case_card"): return
	await wait_for(1.73,"delivered")
	if not await buttons("case_do"): return
	await wait_for(2.48,"letter")
	if not await buttons("case_close"): return
	await wait_for(.76,"")
	press(KEY_F2)
	await wait_for(1.38,"saved")
	check(game.slot.exists() and l.place=="night" and l.coins==22 and game.shift.money==other,"home checkpoint")
	movie = false
	print("GIFTS PLAY ",frame," frames")
