extends "res://tests/morning_transit_play.gd"
## Launcher replay. No state injection. Use an empty output directory for each run.
func stage(p:String) -> bool:
	for i in 660:
		if game.skyride and game.flight.phase==p: return true
		await wait_for(.01,"")
	check(false,"expected "+p)
	await wait_for(.12,"missing")
	return false

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await outing(["sat_start","style_open","style_pick_1","style_who_1","style_pick_3","style_save","wash","out","leave_pair"]): return
	for i in 180:
		if game.can_transit(): break
		await wait_for(.01,"")
	movie = video
	frame = 0
	pressed_at = -1.
	var l = game.life
	var budget:int = game.shift.money
	await wait_for(.95,"street")
	if not await outing(["trip_open","trip_rail","air_open"]): return
	await wait_for(.89,"transfer")
	if not await buttons("trip_go") or not await at_stop("ready"): return
	if not await buttons("trip_go") or not await at_stop("travel"): return
	await wait_for(1.67,"metro")
	if not await buttons("trip_back"): return
	for i in 260:
		if game.can_transit(): break
		await wait_for(.01,"")
	await wait_for(1.13,"west")
	check(game.at_airport() and l.coins==47,"transfer by metro")
	var start:int = l.minutes
	if not await buttons("air_open") or not await stage("hall"): return
	await wait_for(2.6,"hall")
	if not await outing(["air_go","air_b"]): return
	await wait_for(1.79,"tickets")
	if not await buttons("air_go"): return
	await wait_for(1.21,"paid")
	check(l.coins==17 and game.flight.brown_window,"charged once, Bubu at window")
	if not await buttons("air_go"): return
	await wait_for(2.12,"printing")
	if not await stage("pass"): return
	await wait_for(1.52,"passes")
	if not await buttons("air_go"): return
	await wait_for(2.44,"security")
	if not await stage("gate"): return
	await wait_for(1.63,"gate")
	if not await buttons("air_snap"): return
	await wait_for(1.27,"")
	if not await buttons("air_go"): return
	await wait_for(3.06,"boarding")
	if not await stage("seat"): return
	await wait_for(1.9,"seats")
	if not await buttons("air_hand"): return
	await wait_for(1.6,"hand")
	if not await buttons("air_go") or not await stage("takeoff"): return
	await wait_for(2.5,"taxi")
	await wait_for(5.89,"takeoff")
	await wait_for(2.15,"climb")
	if not await stage("cruise"): return
	await wait_for(1.7,"cabin")
	if not await buttons("air_view"): return
	await wait_for(2.58,"window")
	if not await buttons("air_find"): return
	await wait_for(2.41,"heart")
	if not await buttons("air_snap"): return
	await wait_for(1.21,"")
	if not await buttons("air_find"): return
	await wait_for(1.18,"")
	if not await buttons("air_view"): return
	await wait_for(1.12,"")
	if not await buttons("air_rest"): return
	await wait_for(2.14,"lean")
	if not await buttons("air_snap"): return
	await wait_for(1.33,"")
	if not await buttons("air_go"): return
	await wait_for(2.32,"approach")
	await wait_for(3.8,"touchdown")
	if not await stage("exit"): return
	await wait_for(3.15,"arrival")
	if not await stage("island"): return
	check(l.minutes==start+90 and l.coins==17,"one leg elapsed")
	await wait_for(1.41,"island")
	if not await buttons("air_hand"): return
	await wait_for(1.62,"wave")
	if not await buttons("air_snap"): return
	await wait_for(1.4,"")
	if not await buttons("air_back"): return
	await wait_for(2.11,"return")
	await wait_for(3.97,"back")
	check(not game.flight and not game.skyride and game.can_transit() and game.on_date(),"date preserved")
	check(l.minutes==start+180 and l.coins==17 and game.shift.money==budget,"return included")
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.65,"album")
	check(game.memories.names.size()==4 and game.memories.current().begins_with("island-"),"four real photos")
	if not await buttons("album_next"): return
	await wait_for(1.25,"memory")
	if not await buttons("album_frame"): return
	await wait_for(1.12,"framed")
	check(game.memories.framed==game.memories.current() and game.memories.current().begins_with("air-"),"cabin photo on frame")
	movie = false
	print("FLIGHT PLAY ",frame," frames")
