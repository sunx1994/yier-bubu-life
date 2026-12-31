extends "res://tests/morning_transit_play.gd"
## Launcher replay. No state injection. Use an empty output directory for each run.
func stage(p:String) -> bool:
	for i in 660:
		if game.express and game.excursion.phase==p: return true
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
	if not await outing(["trip_open","trip_rail","rail_open"]): return
	await wait_for(.89,"transfer")
	if not await buttons("trip_go") or not await at_stop("ready"): return
	if not await buttons("trip_go") or not await at_stop("travel"): return
	await wait_for(1.67,"metro")
	if not await buttons("trip_back"): return
	for i in 260:
		if game.can_transit(): break
		await wait_for(.01,"")
	await wait_for(1.13,"plaza")
	check(game.at_terminal() and l.coins==47,"transfer by metro")
	var start:int = l.minutes
	if not await buttons("rail_open") or not await stage("hall"): return
	await wait_for(3.71,"hall")
	if not await outing(["rail_go","rail_b"]): return
	await wait_for(1.64,"tickets")
	if not await buttons("rail_go"): return
	await wait_for(1.56,"paid")
	check(l.coins==27 and game.excursion.bubu_window,"two tickets")
	if not await buttons("rail_go"): return
	await wait_for(1.57,"gate")
	if not await stage("approach"): return
	await wait_for(2.43,"train")
	if not await stage("ready"): return
	await wait_for(1.57,"ready")
	if not await buttons("rail_go"): return
	await wait_for(.89,"step")
	await wait_for(1.25,"door")
	if not await stage("travel"): return
	await wait_for(1.62,"seats")
	if not await buttons("rail_eat"): return
	await wait_for(1.37,"picnic")
	await wait_for(2.34,"snack")
	if not await buttons("rail_hand"): return
	await wait_for(1.35,"hand")
	if not await buttons("rail_rest"): return
	await wait_for(1.68,"rest")
	await wait_for(2.2,"tunnel")
	if not await buttons("rail_rest"): return
	await wait_for(.92,"light")
	if not await buttons("rail_view"): return
	await wait_for(2.11,"sea")
	if not await buttons("rail_view"): return
	if not await buttons("rail_hand"): return
	await wait_for(1.68,"bay")
	if not await buttons("rail_snap"): return
	if not await stage("arrive"): return
	await wait_for(1.32,"arrive")
	if not await buttons("rail_go"): return
	await wait_for(2.99,"exit")
	if not await stage("shore"): return
	await wait_for(1.58,"shore")
	check(l.coins==27 and l.minutes==start+60,"one hour to sea")
	if not await buttons("rail_snap"): return
	await wait_for(.85,"")
	if not await buttons("rail_go"): return
	await wait_for(4.16,"pier")
	if not await buttons("rail_hand"): return
	await wait_for(1.33,"wave")
	if not await buttons("rail_snap"): return
	await wait_for(.97,"")
	if not await buttons("rail_back"): return
	await wait_for(1.7,"return")
	await wait_for(3.55,"back")
	check(not game.excursion and not game.express and game.can_transit(),"date preserved")
	check(l.minutes==start+120 and l.coins==27 and game.shift.money==budget,"return included")
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.8,"album")
	check(game.memories.names.size()==3 and game.memories.current().begins_with("seaside-"),"three real photos")
	if not await buttons("album_frame"): return
	await wait_for(1.12,"frame")
	if not await outing(["phone_close","trip_open","trip_bus","trip_to2"]): return
	await wait_for(1.26,"bus")
	if not await buttons("trip_go") or not await at_stop("ready"): return
	if not await buttons("trip_go") or not await at_stop("travel"): return
	if not await buttons("trip_hand"): return
	await wait_for(1.8,"bus_home")
	if not await buttons("trip_back"): return
	for i in 260:
		if game.can_transit(): break
		await wait_for(.01,"")
	await wait_for(1.64,"home_stop")
	check(game.on_date() and l.coins==25 and l.position==game.City.GATES[2] and l.minutes==start+142,"bus to Pinecone")
	movie = false
	print("RAIL PLAY ",frame," frames")
