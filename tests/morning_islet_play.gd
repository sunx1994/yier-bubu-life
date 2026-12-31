extends "res://tests/morning_flight_play.gd"
## Launcher, metro, flight, promenade, return, original home. No state injection.
func reach_island() -> bool:
	if not await outing(["sat_start","style_open","style_pick_1","style_who_1","style_pick_3","style_save","wash","out","leave_pair"]): return false
	if not await outing(["trip_open","trip_rail","air_open"]): return false
	if not await buttons("trip_go") or not await at_stop("ready"): return false
	if not await buttons("trip_go") or not await at_stop("travel"): return false
	if not await buttons("trip_back"): return false
	for i in 260:
		if game.can_transit(): break
		await wait_for(.01,"")
	if not await buttons("air_open") or not await stage("hall"): return false
	await wait_for(.48,"")
	for id in ["air_go","air_b","air_go","air_go"]:
		if not await buttons(id): return false
	for phase in ["pass","gate","seat","cruise"]:
		if not await stage(phase): return false
		await wait_for(.51,"")
		if not await buttons("air_go"): return false
	return await stage("island")

func approach(place:String,label:String) -> bool:
	if not await buttons("isle_"+place): return false
	for i in 230:
		if game.outing.beside(): break
		await wait_for(.01,"")
	await wait_for(1.12,label)
	return await buttons("isle_do")

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await reach_island(): return
	var l = game.life
	var other:int = game.shift.money
	var start:int = l.minutes
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.85,"arrived")
	if not await buttons("isle_open"): return
	await wait_for(1.68,"walk")
	if not await approach("one","shop"): return
	await wait_for(1.14,"menu")
	if not await buttons("isle_one"): return
	await wait_for(.83,"")
	if not await buttons("isle_three"): return
	await wait_for(1.16,"cones")
	if not await buttons("isle_do"): return
	await wait_for(1.23,"trade")
	await wait_for(2.6,"taste")
	if not await buttons("isle_snap") or not await buttons("isle_back"): return
	await wait_for(.61,"")
	if not await approach("two","dock"): return
	await wait_for(2.01,"boat")
	if not await buttons("isle_snap") or not await buttons("isle_do"): return
	for i in 3:
		for j in 240:
			if game.outing.in_frame() and game.outing.swim>=2.02 and game.outing.species==i: break
			await wait_for(.01,"")
		await wait_for(.07,["fish","turtle","ray"][i])
		if not await buttons("isle_do"): return
		if i==1 and not await buttons("isle_snap"): return
		await wait_for(.95,"")
	check(game.outing.found==3 and game.outing.marks==2,"fish recorded")
	if not await buttons("isle_view"): return
	await wait_for(1.15,"")
	if not await buttons("isle_back"): return
	if not await approach("three","tower"): return
	await wait_for(1.93,"daylight")
	check(start==l.minutes,"strolling does not consume the day")
	if not await buttons("isle_do"): return
	await wait_for(3.05,"sunset")
	for id in ["one","two","one"]:
		if not await buttons("isle_"+id): return
		await wait_for(.81,"")
	await wait_for(1.05,"lantern")
	if not await buttons("isle_hold"): return
	await wait_for(2.47,"burst")
	await wait_for(3.58,"hearts")
	if not await buttons("isle_snap"): return
	await wait_for(3.86,"")
	if not await buttons("isle_book"): return
	await wait_for(1.43,"book")
	if not await buttons("isle_three") or not await buttons("isle_do"): return
	await wait_for(1.46,"favorite")
	for id in ["isle_back","isle_back","isle_back"]:
		if not await buttons(id): return
	await wait_for(1.17,"harbor")
	check(l.minutes==1050 and game.flight.clock_minutes()==1050,"sunset time")
	if not await buttons("air_back"): return
	await wait_for(2.46,"plane")
	await wait_for(3.69,"west")
	check(l.minutes==1140 and l.coins==17 and game.shift.money==other,"return ride")
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.68,"photos")
	check(game.memories.names.size()==4 and game.memories.current().begins_with("beacon-"),"four live photos")
	if not await buttons("album_frame") or not await buttons("phone_close"): return
	if not await outing(["sat_home"]): return
	await wait_for(1.35,"home")
	if not await buttons("isle_book"): return
	await wait_for(2.19,"keepsake")
	check(game.booklet and game.booklet.page==2 and game.booklet.data.marks.count(0)==0,"favorite at home")
	if not await buttons("isle_back"): return
	await wait_for(.66,"")
	press(KEY_F2)
	await wait_for(1.68,"saved")
	check(game.slot.exists() and l.place=="night" and l.coins==17 and game.shift.money==other,"save after date")
	movie = false
	print("ISLET PLAY ",frame," frames")
