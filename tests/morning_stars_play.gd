extends "res://tests/morning_diary_play.gd"
## Run from launcher using a copy of the two-week checkpoint and its photos.
func steps() -> void:
	game.album = out.path_join("photos")
	if "home" in OS.get_cmdline_user_args():
		await first_breakfast()
		return
	game.slot.path = out.path_join("repeat.bin")
	press(KEY_F3)
	await wait_for(.72,"load")
	var l = game.life
	check(l.day==14 and l.place=="bed","second Sunday")
	if failures: return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(.92,"bed")
	if not await buttons("wake_pair"): return
	for i in 260:
		if game.inviting=="ask": break
		await wait_for(.01,"")
	await wait_for(3.3,"invite")
	check(game.inviting=="ask" and game.old_print.get("day")==7 and game.old_print.get("photo")!=null,"original photo alongside invitation")
	if failures: return
	for id in ["sun_yes","wash","out","leave_pair","sun_go","sun_table","sun_pick2","sun_treat","sun_share"]:
		if not await buttons(id): return
		if not await settle(id,1.45 if id in ["sun_table","sun_pick2","sun_treat"] else .51): return
	await wait_for(3.5,"sweet")
	if not await buttons("sun_chat"): return
	await wait_for(2.3,"chat")
	if not await buttons("sun_snap"): return
	await wait_for(2.16,"photo")
	if not await outing(["sun_leave","sat_home"]): return
	await wait_for(1.4,"home")
	var before = take_stats()
	if not await buttons("log_post"): return
	await wait_for(3.1,"pair")
	var p = game.diary.prints
	check(p.size()==2 and p[0].photo!=null and p[1].photo!=null and p[0].data[0]!=p[1].data[0] and p[0].data[2]!=p[1].data[2],"different dates, dishes and photographs")
	if not await buttons("log_now"): return
	await wait_for(3.5,"answer")
	if not await buttons("log_close") or not await buttons("log_open"): return
	await wait_for(1.9,"entry")
	if not await buttons("log_prev"): return
	await wait_for(1.7,"past")
	if not await buttons("log_link"): return
	await wait_for(2.6,"kept")
	movie = false
	print("STARS PLAY ",frame," frames ",l.souvenirs.journal.links)
	check(before==take_stats(),"reading a postcard is free")
	if not await buttons("log_close") or not await buttons("log_close"): return
	game.slot.path = out.path_join("after.bin")
	press(KEY_F2)
	await wait_for(.4,"")
	press(KEY_F3)
	await wait_for(.4,"")
	check(game.life!=l and game.life.souvenirs.journal.links[14].reply=="now","reload handwritten response")

# New player route, with no previous archive, special date shortcut or save file.
func first_breakfast() -> void:
	game.slot.path = out.path_join("home.bin")
	game.set_process(false)
	Week.apply(game,"wake_pair wash breakfast share_meal log_open log_read log_star log_close log_close")
	Week.apply(game,"out leave_pair guide lift work meeting lunch work director team work leave guide night_bed night_tuck next")
	game.set_process(true)
	check(game.life.day==2 and game.life.place=="bed","first day through ordinary work")
	if failures: return
	await wait_for(.7,"")
	if not await outing(["wake_pair","wash"]): return
	await wait_for(.8,"door")
	if not await buttons("log_post"): return
	await wait_for(1.1,"request")
	if not await buttons("log_yes") or not await buttons("share_meal"): return
	if not await buttons("log_post"): return
	await wait_for(1.2,"morning")
	if not await buttons("log_then"): return
	await wait_for(.9,"toast")
	check(game.diary.j.links.get(2,{}).get("reply")=="then","starred breakfast remembered on day two")

func take_stats() -> Array:
	return [game.life.minutes,game.life.coins,game.shift.money,game.life.needs.duplicate(),game.breakfast.needs.duplicate()]
