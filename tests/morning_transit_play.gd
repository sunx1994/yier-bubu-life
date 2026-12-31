extends "res://tests/morning_office_play.gd"
## Continuous launcher replay. Only user-facing pointer events move the party.
func at_stop(stage:String) -> bool:
	for i in 460:
		if game.ticket and game.ticket.phase==stage: return true
		await wait_for(.01,"")
	check(false,"not at "+stage)
	await wait_for(.1,"failed")
	return false

func take_route(mode:String,to:int) -> bool:
	var l = game.life
	var purse:int = l.coins
	var other:int = game.shift.money
	if not await buttons("trip_open"): return false
	if not await buttons("trip_"+mode): return false
	if not await buttons("trip_to"+str(to)): return false
	await wait_for(1.24,mode+"_plan")
	if not await buttons("trip_go"): return false
	if not await at_stop("approach"): return false
	var start:int = l.minutes
	await wait_for(1.46,mode+"_enter")
	if not await at_stop("ready"): return false
	await wait_for(1.07,mode+"_stop")
	if not await buttons("trip_go"): return false
	await wait_for(1.04,mode+"_step")
	await wait_for(1.18,mode+"_door")
	if not await at_stop("travel"): return false
	await wait_for(1.28,mode+"_bench")
	if not await buttons("trip_hand"): return false
	await wait_for(.93,mode+"_hand")
	if not await buttons("trip_view"): return false
	await wait_for(1.49,mode+"_close")
	var when:int = game.ticket.clock_minutes()
	if not await buttons("trip_snap"): return false
	var prefix := "metro-" if mode=="rail" else "bus-"
	var stamped := false
	for name in DirAccess.get_files_at(game.album):
		if name.begins_with(prefix) and name.ends_with("-m%d.png"%when): stamped = true
	check(when>start and stamped,"photo matches onboard clock")
	await wait_for(.76,mode+"_saved")
	if not await at_stop("arrive"): return false
	await wait_for(1.12,mode+"_here")
	check(l.coins==purse and l.minutes==start,"no payment before exit")
	var length:int = game.ticket.duration()
	var fare:int = game.ticket.fare()
	if not await buttons("trip_go"): return false
	await wait_for(1.45,mode+"_out")
	await wait_for(1.81,mode+"_both")
	await wait_for(2.63,mode+"_back")
	check(not game.journey and l.position==game.City.GATES[to],"return to exact gate")
	check(game.on_date() and l.coins==purse-fare and game.shift.money==other and l.minutes==start+length,"fare, time and date")
	return failures==0

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await outing(["sat_start","style_open","style_pick_1","style_who_1","style_pick_3","style_save","wash","out","leave_pair"]): return
	for i in 180:
		if game.can_transit(): break
		await wait_for(.01,"")
	check(game.can_transit(),"Saturday morning")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.12,"street")
	if not await take_route("bus",3): return
	if not await take_route("rail",5): return
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.82,"album")
	check(game.memories.names.size()==2 and game.memories.current().begins_with("metro-"),"two carriage portraits")
	if not await buttons("album_frame"): return
	await wait_for(1.21,"frame")
	if not await buttons("phone_close"): return
	await wait_for(.79,"plaza")
	if not await outing(["sat_go"]): return
	await wait_for(1.05,"mall")
	check(game.life.place=="mall" and game.life.coins==45,"continue our date")
	movie = false
	print("TRANSIT PLAY ",frame," frames")
