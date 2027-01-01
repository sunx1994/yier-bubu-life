extends "res://tests/morning_motor_play.gd"
## Two independent launcher runs. No real slots or album. -- OUT movie force [bakery]
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	var bakery := "bakery" in OS.get_cmdline_user_args()
	if bakery:
		if not await outing(["sat_start","wash","out","leave_pair"]): return
		for wait in 320:
			if game.on_date() and game.timer<=0: break
			await wait_for(.01,"")
		game.request("bakery")
		print("entry ",game.life.place,game.has_route,game.note)
		if not await settle("",.6): return
		check(game.life.place=="store","bakery entrance")
		if failures: return
	else:
		press(KEY_E)
		await wait_for(3.6,"")
		if not await outing(["wash","out","leave_alone","guide","lift"]): return
	movie = video
	frame = 0
	pressed_at = -1.
	if bakery:
		await wait_for(1.1,"store")
		for i in 2:
			if not await outing(["rack1","cash"]): return
			if i==0:
				if not await tap("duo_add2",1.6,"bill"): return
			else:
				await wait_for(1.18,"again")
			if not await outing(["duo_go","seat"]): return
			await wait_for(2.45,"table"+str(i))
			if i==0:
				if not await tap("duo_share",1.64,"bite"): return
				await wait_for(1.58,"")
				if not await tap("duo_talk",1.43) or not await tap("duo_snap",1.6,"photo"): return
			if not await tap("duo_go",.84): return
		check(game.life.coins==28,"total 22")
	else:
		await wait_for(1.18,"office")
		press(KEY_TAB)
		await wait_for(1.31,"home")
		if not await tap("solo_meal",3.1,"eating"): return
		await wait_for(1.93,"")
		if not await tap("solo_look",3.62,"look"): return
		if not await tap("solo_meet",1.47,"chat"): return
		if not await tap("solo_out",1.02): return
		if not await tap("solo_out",2.15,"outside"): return
		if not await tap("pair_order",1.52,"order"): return
		press(KEY_TAB)
		await wait_for(1.48,"resume")
		check(game.shift.active and not game.shift.brown and game.shift.order=="pickup","office resume")
	movie = false
	print("TOGETHER PLAY ",frame," frames")
