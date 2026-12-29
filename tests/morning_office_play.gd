extends "res://tests/morning_diary_play.gd"
## Launcher, wardrobe and commute use real clicks. Capture the whole visit without edits.
func orbit(delta:Vector2) -> void:
	var at := Vector2(661,369)
	for n in 29:
		if n in [0,28]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.position = at
			e.pressed = n==0
			root.push_input(e,true)
		else:
			var e := InputEventMouseMotion.new()
			e.relative = delta*(sin(n*PI/28.)/17.806)
			at += e.relative
			e.position = at
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
			root.push_input(e,true)
		await wait_for(.01,"")

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("day.bin")
	if not await outing(["wake_pair","style_open","style_pick_1","style_save","wash","out","leave_pair","guide","lift"]): return
	for i in 100:
		if game.can_tour(): break
		await wait_for(.01,"")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.68,"office")
	var snapshot:Dictionary = game.slot.snapshot(game)
	if not await buttons("sky_open"): return
	await wait_for(1.61,"tower")
	if not game.tour or game.tour.people.size()!=7 or not game.tour.camera.is_inside_tree():
		check(false,"no model")
		return
	await orbit(Vector2(-114,26))
	await wait_for(.7,"side")
	for i in [2,1,3]:
		if not await buttons("sky_"+str(i)): return
		await wait_for(1.27,game.tour.ROOMS[i])
		if not await buttons("sky_more"): return
		click(Vector2(914 if i!=1 else 346,403))
		await wait_for(1.42,"walk%d"%i)
		check(absf(game.tour.bear.position.x-10.)>2.,"walking on floor "+str(i))
		await orbit(Vector2(92 if i!=1 else -86,14))
		await wait_for(.84,"detail%d"%i)
		if i==3:
			for j in 3:
				if not await buttons("sky_more"): return
			await wait_for(1.5,"close")
	if not await buttons("sky_0"): return
	await wait_for(1.1,"panorama")
	if not await buttons("sky_exit"): return
	check(not game.tour and snapshot==game.slot.snapshot(game),"tour changed no state")
	await wait_for(.84,"back")
	if not await buttons("work"): return
	for i in 230:
		if game.animation=="work": break
		await wait_for(.01,"")
	await wait_for(1.47,"typing")
	if not await settle("first",.73): return
	if not await buttons("meeting"): return
	if not await settle("briefing",.62): return
	if not await buttons("lunch"): return
	if not await settle("break",1.): return
	check(game.life.work==1 and game.life.flags.has("lunch"),"work and lunch still reachable")
	if not await buttons("rest"): return
	if not await settle("coffee",1.): return
	check(game.life.flags.has("office_coffee"),"coffee at the pantry")
	movie = false
	print("OFFICE PLAY ",frame," frames")
