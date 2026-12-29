extends "res://tests/morning_saturday_play.gd"
## Launch the first morning, or pass "night" for ordinary sleep after work.
## Pointer events only. No state injection.
func steps() -> void:
	game.album = out.path_join("photographs")
	var night := "night" in OS.get_cmdline_user_args()
	if night:
		for id in ["wake_pair","wash","breakfast","share_meal","out","leave_pair","guide","lift",
				"work","pair_switch","pair_order","pair_pick","pair_drop","pair_meet","pair_switch",
				"meeting","lunch","work","director","team","work","leave","guide","dinner","share_meal"]:
			if not await buttons(id): return
			if id=="work" and game.life.work==0:
				for i in 240:
					if game.animation=="work": break
					await wait_for(.01,"")
			if id in ["pair_pick","pair_drop"]:
				for i in 520:
					if game.shift.target=="": break
					await wait_for(.01,"")
			if id=="share_meal":
				for i in 480:
					if game.phase==game.Phase.FREE and game.timer<=0: break
					await wait_for(.01,"")
		if not await settle("home"): return
		check(game.life.place=="night" and game.life.flags.has("dinner"),"home after dinner")
	movie = video
	frame = 0
	pressed_at = -1.
	if night:
		await wait_for(.8,"")
		if not await buttons("sleep"): return
		for i in 240:
			if game.animation=="sleep": break
			await wait_for(.01,"")
		check(game.animation=="sleep","both walked to the bed")
		await wait_for(1.28,"tucked")
		if not await buttons("next"): return
	await wait_for(1.5,"first")
	check(game.life.place=="bed" and game.life.day==(2 if night else 1) and game.life.minutes==450,"awake at 7:30")
	if not await buttons("snooze"): return
	await wait_for(.4,"snooze")
	await wait_for(1.25,"covered")
	check(game.life.place=="bed" and game.life.minutes==480,"stay under the quilt")
	if not await buttons("wake_pair"): return
	await wait_for(.37,"uncover")
	await wait_for(1.04,"stretch")
	if not await settle("awake",1.1): return
	check(game.available() and game.breakfast.active and game.life.minutes==485,"both awake")
	check(game.bubu==game.Evening.BEDSIDE and game.room_pos==game.Flat.START,"feet on the floor")
	print("BED MOVIE ",frame," frames")
	movie = false
	if not await buttons("wash"): return
	if not await settle("washed"): return
	check(game.life.flags.has("wash"),"the way to the sink is open")
