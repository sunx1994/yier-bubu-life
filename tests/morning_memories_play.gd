extends "res://tests/morning_stroll_play.gd"
## Run the complete day using the launcher and pointer only. Use a fresh output
## folder for the photographs and preferences. Record from the bench onwards.
var recording := false

func buttons(id:String) -> bool:
	if id=="walk_talk":
		movie = recording
		frame = 0
		pressed_at = -1.
	if id=="walk_pose":
		if not await super.buttons("walk_snap"): return false
		await wait_for(.71,"")
	return await super.buttons(id)

func steps() -> void:
	recording = video
	video = false
	await super.steps()
	if failures: return
	movie = recording
	var book = game.memories
	if not await buttons("phone"): return
	await wait_for(.94,"phone")
	if not await buttons("phone_album"): return
	await wait_for(1.4,"album")
	check(book.picture!=null and book.names.size()==2,"both saved photos")
	if not await buttons("album_prev"): return
	await wait_for(.92,"other")
	if not await buttons("album_next"): return
	await wait_for(.75,"")
	if not await buttons("album_star"): return
	await wait_for(.73,"")
	if not await buttons("album_frame"): return
	await wait_for(1.17,"pinned")
	var name:String = book.current()
	check(book.framed==name and name in book.stars,"one selection")
	if not await buttons("phone_close"): return
	await wait_for(1.6,"frame")
	if not await buttons("frame_album"): return
	await wait_for(1.08,"reopen")
	check(book.current()==name,"same print")
	if not await buttons("phone_close"): return
	await wait_for(.96,"")
	var stamp:int = game.life.minutes
	if not await buttons("dinner"): return
	await wait_for(1.18,"invite")
	if not await buttons("share_meal"): return
	for i in 180:
		if game.animation=="dinner": break
		await wait_for(.01,"")
	check(game.animation=="dinner" and game.breakfast.sharing,"dinner for two")
	await wait_for(1.6,"dinner")
	await wait_for(1.54,"talk")
	await wait_for(2.9,"")
	for i in 600:
		if game.timer<=0 and game.pending=="": break
		await wait_for(.01,"")
	await wait_for(.01,"fed")
	check(game.life.minutes==stamp+30 and game.life.flags.has("dinner"),"one dinner")
	await bedtime()
	check(game.life.day==2 and book.framed==name and book.print_image!=null,"next morning")
	movie = false
	print("MEMORIES ",frame," frames at 24 fps, selected ",name)

func bedtime() -> void:
	if not await buttons("sleep"): return
	if not await buttons("next"): return
	if not await buttons("wake_pair"): return
	for i in 200:
		if game.life.place=="home" and game.timer<=0: break
		await wait_for(.01,"")
	await wait_for(2.3,"tomorrow")
