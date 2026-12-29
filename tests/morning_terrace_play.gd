extends "res://tests/morning_diary_play.gd"
## Copy the after.bin and photos/ from morning_nest_play into OUT first.
## Godot --disable-render-loop --fixed-fps 24 -s tests/morning_terrace_play.gd -- OUT movie force
func visit(point:Vector2,label:String) -> bool:
	var at:Vector2 = game.flat.camera*game.flat.screen(point)
	check(game.button_id(at)=="","clear floor "+label+" "+game.button_id(at))
	click(at)
	await wait_for(.32,"")
	for i in 270:
		var feet:Vector2 = game.bubu if game.lead_bubu else game.room_pos
		if feet.distance_to(point)<.1:
			await wait_for(.85,label)
			return true
		if not game.walking and not game.stepping and game.room_dest.x<0: break
		await wait_for(.01,"")
	check(false,"walk to "+label+" "+str([game.room_pos,game.bubu]))
	await wait_for(.55,"stuck")
	return false

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("after.bin")
	press(KEY_F3)
	await wait_for(3.5,"load")
	var l = game.life
	var clock:int = l.minutes
	var money:int = l.coins
	check(l.day==7 and l.place=="night" and game.nest.complete(),"Q checkpoint")
	if failures: return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(2.25,"before")
	if not await buttons("terrace_swap"): return
	await wait_for(3.18,"after")
	check(l.coins==money and l.minutes==clock and game.flat.expanded,"no cost")
	if not await visit(Vector2(13.875,8.375),"study"): return
	if not await buttons("terrace_camera"): return
	await wait_for(2.13,"desk")
	if not await visit(Vector2(17.125,7.125),"deck"): return
	if not await buttons("terrace_camera"): return
	await wait_for(.8,"")
	if not await buttons("to_bubu"): return
	if not await visit(Vector2(18.625,6.875),"both"): return
	if not await buttons("terrace_camera"): return
	await wait_for(1.8,"balcony")
	if not await buttons("greet_pair"): return
	if not await buttons("embrace"): return
	await wait_for(1.27,"hug")
	await wait_for(2.6,"wind")
	if not await buttons("terrace_camera"): return
	await wait_for(1.1,"")
	if not await buttons("night_sofa"): return
	for i in 300:
		if game.animation=="relax": break
		await wait_for(.01,"")
	await wait_for(3.2,"lean")
	await wait_for(4.9,"evening")
	check(l.minutes==clock+20,"original rest")
	if not await buttons("night_bed"): return
	if not await buttons("night_tuck"): return
	await wait_for(2.56,"quilt")
	await wait_for(3.45,"report")
	if not await buttons("next"): return
	await wait_for(1.52,"dawn")
	if not await buttons("wake_pair"): return
	await wait_for(2.24,"wake")
	await wait_for(2.38,"morning")
	if not await buttons("wash"): return
	if not await settle("wash",.95): return
	check(l.day==8 and l.flags.has("wash") and game.flat.expanded,"same home and morning")
	movie = false
	print("TERRACE PLAY ",frame," frames at ",l.clock())
