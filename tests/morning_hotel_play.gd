extends "res://tests/morning_rail_play.gd"
## Real pointer path through the launcher, pair metro, train and inn. Isolated files.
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
	var other:int = game.shift.money
	if not await buttons("rail_open") or not await stage("hall"): return
	for id in ["rail_go","rail_b","rail_go","rail_go"]:
		if not await buttons(id): return
	if not await stage("ready") or not await buttons("rail_go"): return
	if not await stage("travel") or not await buttons("rail_go") or not await stage("arrive"): return
	if not await buttons("rail_go") or not await stage("shore"): return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.67,"pier")
	if not await buttons("rail_inn"): return
	await wait_for(2.05,"inn")
	if not await buttons("rail_go"): return
	await wait_for(1.57,"shell")
	if not await buttons("rail_b"): return
	await wait_for(1.88,"suite")
	check(l.coins==27 and game.excursion.stay.mode=="preview","free room tour")
	if not await buttons("rail_go"): return
	await wait_for(1.19,"book")
	check(l.coins==9 and l.minutes==1065,"single check-in")
	if not await buttons("rail_go"): return
	await wait_for(1.42,"deck")
	if not await buttons("rail_hand"): return
	await wait_for(1.49,"sun")
	if not await buttons("rail_view"): return
	await wait_for(1.14,"hug")
	if not await buttons("rail_snap"): return
	await wait_for(1.03,"")
	if not await buttons("rail_view"): return
	await wait_for(2.53,"dusk")
	if not await buttons("rail_go"): return
	await wait_for(1.41,"night")
	if not await buttons("rail_save"): return
	await wait_for(1.03,"saved")
	check(game.slot.exists(),"checkpoint")
	if not await buttons("rail_go"): return
	await wait_for(.82,"quilt")
	await wait_for(2.89,"sleep")
	await wait_for(2.13,"")
	await wait_for(4.26,"dawn")
	check(l.day==7 and l.minutes==450 and l.coins==9 and game.shift.money==other,"one Sunday morning")
	if not await buttons("rail_go"): return
	await wait_for(2.04,"morning")
	if not await buttons("rail_snap"): return
	await wait_for(.93,"")
	if not await buttons("rail_go") or not await stage("shore"): return
	await wait_for(1.36,"Sunday")
	if not await buttons("rail_beach") or not await stage("beach"): return
	await wait_for(.83,"")
	if not await buttons("rail_go"): return
	await wait_for(1.64,"sand")
	if not await buttons("rail_back") or not await stage("shore"): return
	await wait_for(.93,"")
	if not await buttons("rail_back"): return
	await wait_for(5.38,"back")
	check(not game.excursion and not game.express and game.can_transit() and game.on_date() and l.minutes==510 and l.coins==9,"Sunday date")
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.32,"album")
	var book = game.memories
	check(book.names.size()==2 and book.current().begins_with("hotel-"),"two hotel photos")
	if not await buttons("album_prev") or not await buttons("album_frame"): return
	await wait_for(1.44,"frame")
	check(book.framed==book.current() and book.print_image!=null,"framed")
	if not await buttons("phone_close"): return
	await wait_for(.71,"")
	movie = false
	print("HOTEL PLAY ",frame," frames")
