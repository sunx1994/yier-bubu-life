extends "res://tests/morning_diary_play.gd"
## Use a new empty OUT each run. --disable-render-loop --fixed-fps 24 -- OUT movie force
func rotate_pair() -> void:
	var start := Vector2(131,401)
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = start
	root.push_input(down,true)
	for i in 62:
		var motion := InputEventMouseMotion.new()
		motion.position = start+Vector2(502.*smoothstep(0.,61.,i),0)
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(motion,true)
		await wait_for(.01,"turn" if i==31 else "")
	down.pressed = false
	down.position = Vector2(633,401)
	root.push_input(down,true)

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("street.bin")
	if not await buttons("wake_pair"): return
	for i in 320:
		if game.can_dress(): break
		await wait_for(.01,"")
	var before = [game.life.coins,game.life.minutes,game.room_pos,game.bubu]
	frame = 0
	pressed_at = -1.
	movie = video
	await wait_for(1.52,"bedroom")
	for action in [
		["open",1.65,"wardrobe"],["pick_1",1.53,"berry"],["who_1",.69,"switch"],
		["pick_2",1.55,"sailor"],["tab_3",.82,"shoes"],["pick_3",1.32,"boots"],
		["tab_4",.66,"hats"],["pick_3",.95,"hat"],["tab_5",1.14,"bags"],
		["pick_1",1.5,"pack"],["front",1.15,"front"],["tab_0",.8,"mixed"],
		["pick_3",1.32,"trail"],["match",1.2,"twins"]]:
		if not await buttons("style_"+action[0]): return
		await wait_for(action[1],action[2])
	await rotate_pair()
	if not await buttons("style_front"): return
	if not await buttons("style_walk"): return
	await wait_for(2.18,"walk")
	if not await buttons("style_who_0"): return
	if not await buttons("style_pick_1"): return
	await wait_for(.93,"pair")
	if not await buttons("style_hi"): return
	await wait_for(1.05,"wave")
	if not await buttons("style_snap"): return
	await wait_for(1.38,"kept")
	if not await buttons("style_save"): return
	await wait_for(1.23,"back")
	check(not game.closet and not game.studio and before==[game.life.coins,game.life.minutes,game.room_pos,game.bubu],"no time, money or movement")
	if not await buttons("phone") or not await buttons("phone_album"): return
	await wait_for(1.86,"album")
	check(game.memories.current().begins_with("style-"),"pair photo without HUD")
	if not await buttons("album_frame"): return
	await wait_for(1.05,"frame")
	if not await buttons("phone_close"): return
	await wait_for(1.12,"window")
	if failures: return
	for id in ["wash","out","leave_pair","ride_start","ride_board","ride_guide"]:
		if not await buttons(id): return
		if id=="ride_start":
			for i in 420:
				if game.stage and game.curtain<=0.: break
				await wait_for(.01,"")
			await wait_for(1.76,"outside")
		if id=="ride_board": await wait_for(.93,"helmets")
	for i in 300:
		if game.ride.progress()>.24: break
		await wait_for(.01,"")
	await wait_for(1.29,"ride")
	check(game.ride.mounted and game.stage.outdoor_hats.size()==2 and not game.stage.outdoor_hats[0].visible,"helmet precedence")
	movie = false
	print("CLOSET PLAY ",frame," frames ",game.life.clock())

