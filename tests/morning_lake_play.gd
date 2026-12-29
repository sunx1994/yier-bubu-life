extends "res://tests/morning_office_play.gd"

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await outing(["sat_start","style_open","style_pick_1","style_who_1","style_pick_3","style_save","wash","out","leave_pair"]): return
	for i in 180:
		if game.can_swing(): break
		await wait_for(.01,"")
	check(game.can_swing(),"weekend park entry")
	if failures: return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.33,"street")
	var checkpoint:Dictionary = game.slot.snapshot(game)
	if not await buttons("lake_open"): return
	await wait_for(1.36,"pier")
	if not await buttons("lake_right"): return
	for i in 3:
		if not await buttons("lake_action"): return
		await wait_for(.16,"rowing" if i==0 else "")
		await wait_for(1.07,"glide" if i==1 else "")
	check(game.lake.strokes==3 and game.lake.path.y<-3.,"moved from dock")
	if not await buttons("lake_fish"): return
	await wait_for(1.13,"rod")
	if not await buttons("lake_action"): return
	await wait_for(.89,"float")
	await wait_for(1.93,"bite")
	if not await buttons("lake_action"): return
	await wait_for(.54,"fish")
	check(game.lake.caught==1 and game.lake.gear.fish.visible,"successful hook")
	await wait_for(1.65,"release")
	if not await buttons("lake_feed"): return
	await wait_for(1.79,"ducks")
	for i in 2:
		if not await buttons("lake_action"): return
		await wait_for(.21,"toss%d"%i)
		await wait_for(1.19,"eat%d"%i)
		await wait_for(2.23,"gather%d"%i)
	check(game.lake.fed==2,"both feed the ducks")
	if not await buttons("lake_pose"): return
	await wait_for(1.61,"together")
	await orbit(Vector2(-50,0))
	if not await buttons("lake_pair"): return
	await wait_for(1.2,"wave")
	if not await buttons("lake_pair"): return
	await wait_for(1.26,"look")
	if not await buttons("lake_photo"): return
	await wait_for(1.62,"saved")
	if not await buttons("lake_back"): return
	check(not game.park_visit and game.slot.snapshot(game)==checkpoint,"original date restored")
	await wait_for(.82,"back")
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.32,"album")
	if not await buttons("album_frame"): return
	await wait_for(1.46,"framed")
	check(game.memories.framed.begins_with("lake-") and game.memories.names.size()==1,"one lake picture framed")
	if not await buttons("phone_close"): return
	await wait_for(.7,"again")
	movie = false
	print("LAKE PLAY ",frame," frames")
	if not await outing(["sat_go"]): return
	check(game.life.place=="mall","can still shop together")
