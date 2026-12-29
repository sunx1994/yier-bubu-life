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
	if not await buttons("meadow_open"): return
	await wait_for(1.47,"ready")
	if not await buttons("meadow_action"): return
	await wait_for(1.35,"run")
	if not await buttons("meadow_action"): return
	await wait_for(.85,"wind")
	if not await buttons("meadow_action"): return
	await wait_for(1.13,"kite")
	var model = game.meadow.props
	var root_segment:Transform3D = model.thread.get_instance_transform(0)
	var error := (root_segment*(Vector3.DOWN*.5)).distance_to(model.spool.position)
	print("Line to spool distance ",error)
	check(error<.01,"rendered line reaches reel")
	if not await buttons("meadow_pair"): return
	await wait_for(.29,"handover")
	await wait_for(1.34,"bubu")
	check(game.meadow.holder==1 and game.meadow.lift>.95,"Bubu holds the reel")
	if not await buttons("meadow_photo"): return
	await wait_for(.82,"")
	if not await buttons("meadow_disc"): return
	await wait_for(1.33,"disc")
	for i in 3:
		if not await buttons("meadow_action"): return
		await wait_for(.64,"throw%d"%i)
		if not await buttons("meadow_action"): return
		await wait_for(.63,"catch%d"%i)
		check(game.meadow.rally==i+1,"catch after release")
	if not await buttons("meadow_picnic"): return
	await wait_for(1.15,"picnic")
	if not await buttons("meadow_action"): return
	await wait_for(.91,"share")
	await wait_for(.75,"bite")
	await wait_for(1.08,"ate")
	if not await buttons("meadow_view"): return
	await wait_for(.67,"")
	if not await buttons("meadow_action"): return
	await wait_for(1.65,"return_gift")
	await wait_for(1.14,"")
	if not await buttons("meadow_pair"): return
	await wait_for(.94,"toast")
	if not await buttons("meadow_photo"): return
	await wait_for(1.86,"tea")
	check(game.meadow.shared==2 and game.meadow.drinks==1,"took turns sharing and toasted")
	if not await buttons("meadow_back"): return
	check(not game.park_visit and game.slot.snapshot(game)==checkpoint,"unmodified date")
	await wait_for(.76,"back")
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.1,"album")
	if not await buttons("album_frame"): return
	await wait_for(1.07,"framed")
	check(game.memories.framed.begins_with("picnic-") and game.memories.names.size()==2,"both photos, picnic framed")
	if not await buttons("album_next"): return
	await wait_for(1.38,"fly")
	if not await buttons("phone_close"): return
	await wait_for(.72,"again")
	movie = false
	print("MEADOW PLAY ",frame," frames")
	if not await outing(["sat_go"]): return
	check(game.life.place=="mall","can still shop together")
