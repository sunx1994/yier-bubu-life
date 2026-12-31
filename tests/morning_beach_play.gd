extends "res://tests/morning_rail_play.gd"
## Isolated launcher replay, only player inputs. The recording begins on arrival.
func pause_on_sand() -> bool:
	for i in 264:
		var d = game.express.beach
		if d and not d.moving and d.act=="": return true
		await wait_for(.01,"")
	check(false,"beach action did not settle")
	return false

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
	if not await buttons("rail_castle") or not await pause_on_sand(): return
	await wait_for(.63,"")
	for i in 3:
		if not await buttons("rail_go") or not await pause_on_sand(): return
		await wait_for(.37,"")
	check(d.level==3,"castle complete")
	await wait_for(.71,"castle")
	if not await buttons("rail_snap"): return
	await wait_for(.68,"")
	if not await buttons("rail_splash") or not await pause_on_sand(): return
	await wait_for(.47,"")
	for i in 2:
		for j in 85:
			if (d.crest> -1.69)==(i==1): break
			await wait_for(.01,"")
		if not await buttons("rail_go"): return
		await wait_for(.36,"splash" if i==1 else "")
		if not await pause_on_sand(): return
	check(d.wins>=1 and d.jumps==2,"jump together at high tide")
	if not await buttons("rail_view"): return
	if not await buttons("rail_picnic"): return
	await wait_for(1.19,"walk")
	if not await pause_on_sand() or not await buttons("rail_view"): return
	await wait_for(.83,"mat")
	if not await buttons("rail_go"): return
	await wait_for(.65,"picnic")
	check(d.bites==1 and d.slices[1].visible,"two slices of melon")
	if not await buttons("rail_snap") or not await pause_on_sand(): return
	await wait_for(.84,"")
	check(l.coins==27 and l.minutes==start+60 and game.shift.money==other,"outing included")
	if not await buttons("rail_back") or not await stage("shore"): return
	await wait_for(.87,"")
	if not await buttons("rail_back"): return
	await wait_for(5.27,"")
	check(not game.excursion and not game.express and game.can_transit() and l.minutes==start+120 and l.coins==27,"original interchange")
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.37,"album")
	var book = game.memories
	check(book.names.size()==2 and book.current().begins_with("beach-"),"two beach photos")
	if not await buttons("album_prev") or not await buttons("album_frame"): return
	await wait_for(1.48,"frame")
	check(book.framed==book.current() and book.print_image!=null,"framed")
	if not await buttons("phone_close"): return
	await wait_for(.74,"")
	movie = false
	print("BEACH PLAY ",frame," frames")
