extends "res://tests/morning_office_play.gd"

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await outing(["sat_start","style_open","style_pick_1","style_who_1","style_pick_3","style_save","wash","out","leave_pair"]): return
	for i in 180:
		if game.can_swing(): break
		await wait_for(.01,"")
	check(game.can_swing(),"weekend park entry in "+game.life.place)
	if failures: return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.45,"street")
	var before_visit:Dictionary = game.slot.snapshot(game)
	if not await buttons("swing_open"): return
	await wait_for(1.65,"grove")
	if not await buttons("swing_push"): return
	await wait_for(1.24,"first")
	if not await buttons("swing_hand"): return
	await wait_for(1.12,"hands")
	if not await buttons("swing_view"): return
	await wait_for(1.58,"close")
	await orbit(Vector2(-128,0))
	if not await buttons("swing_push"): return
	await wait_for(1.82,"high")
	if not await buttons("swing_photo"): return
	await wait_for(1.08,"photo")
	if not await buttons("swing_stop"): return
	await wait_for(2.26,"rest")
	if not await buttons("swing_back"): return
	check(game.slot.snapshot(game)==before_visit,"same date and wallets")
	await wait_for(.81,"back")
	if not await outing(["phone","phone_album"]): return
	await wait_for(1.6,"album")
	if not await buttons("album_frame"): return
	await wait_for(1.27,"framed")
	check(game.memories.framed.begins_with("swing-") and game.memories.print_image!=null,"swing photo framed")
	if not await buttons("phone_close"): return
	await wait_for(.86,"street_again")
	movie = false
	print("PARK PLAY ",frame," frames")
	if not await outing(["sat_go"]): return
	check(game.life.place=="mall","weekend outing continued")
