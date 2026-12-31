extends "res://tests/morning_office_play.gd"
## From the launcher. Click the real UI; isolate both save paths.
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await outing(["sat_start","style_open","style_pick_1","style_who_1","style_pick_3","style_save","wash","out","leave_pair"]): return
	for i in 180:
		if game.can_neighbors(): break
		await wait_for(.01,"")
	check(game.can_neighbors(),"street entry")
	if failures: return
	movie = video
	frame = 0
	pressed_at = -1.
	var before:Dictionary = game.slot.snapshot(game)
	await wait_for(1.33,"street")
	for action in [
		["open",2.02,"square"],["rabbit",2.29,"meet"],["talk",1.73,"ask"],["other",2.07,"answer"],
		["help",2.11,""],["cat",2.06,"post"],["help",1.57,"bell"],["book",1.83,"journal"],
		["book",.65,""],["rabbit",2.1,"again"],["help",2.12,"bouquet"],["dog",2.54,"baker"],
		["help",2.21,"invite"],["group",2.31,"group"]]:
		if not await buttons("neighbors_"+action[0]): return
		await wait_for(action[1],action[2])
	check(game.neighbors.book.step==4,"invited by baker")
	await orbit(Vector2(-26,0))
	await wait_for(.77,"pose")
	if not await buttons("neighbors_photo"): return
	await wait_for(1.17,"saved")
	if not await buttons("neighbors_back"): return
	await wait_for(.87,"back")
	var after:Dictionary = game.slot.snapshot(game)
	after.game.souvenirs.erase("neighbors")
	check(after==before,"only changed friendship memory")
	if not await buttons("neighbors_open"): return
	await wait_for(1.18,"")
	if not await buttons("neighbors_rabbit"): return
	await wait_for(2.29,"remember")
	check("粉雏菊" in game.neighbors.line,"recall the player's flowers")
	if not await buttons("neighbors_back"): return
	await wait_for(.6,"")
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.75,"album")
	if not await buttons("album_frame"): return
	await wait_for(1.21,"framed")
	check(game.memories.framed.begins_with("neighbors-") and game.memories.names.size()==1,"one portrait framed")
	if not await buttons("phone_close"): return
	await wait_for(.63,"")
	if not await outing(["sat_go"]): return
	check(game.life.place=="mall","original outing continues")
	if not await outing(["mall_exit","sat_home","night_bed","night_tuck","next","wake_pair","sun_yes","wash","out","leave_pair"]): return
	await wait_for(.69,"sunday")
	if not await buttons("neighbors_open"): return
	await wait_for(1.07,"")
	if not await buttons("neighbors_rabbit"): return
	await wait_for(2.34,"daisy")
	check(game.life.day==7 and game.neighbors.book.has_gift(0),"Sunday invitation and daisy")
	if not await buttons("neighbors_talk"): return
	await wait_for(1.28,"gift")
	await wait_for(1.11,"")
	if not await buttons("neighbors_book"): return
	await wait_for(1.76,"days")
	check(game.neighbors.book.entry(0).days==2,"two days")
	if not await buttons("neighbors_book") or not await buttons("neighbors_back"): return
	await wait_for(.78,"")
	movie = false
	print("NEIGHBORS PLAY ",frame," frames")
