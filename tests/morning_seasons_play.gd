extends "res://tests/morning_motor_play.gd"
## Four Saturday fixtures on the same sidewalk. Only the date changes between cuts.
## Godot --windowed --resolution 1280x720 --fixed-fps 24 --disable-render-loop -s res://tests/morning_seasons_play.gd -- OUT movie force
func choose(id:String) -> bool:
	for n in 40:
		if select(id):
			await wait_for(.21,"")
			return true
		await wait_for(.01,"")
	check(false,"missing "+id+str(game.buttons.map(func(b): return b.id)))
	return false

func wait_for(seconds:float,label:String) -> void:
	var old := frame
	await super.wait_for(seconds,label)
	if not movie: frame = old

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await outing(["sat_start","wash","out","leave_pair"]): return
	await wait_for(1.,"")
	frame = 0
	for i in 4:
		game.life.day = 6+7*i
		game.life.flags.erase("season_done")
		pressed_at = -1.
		await wait_for(.25,"")
		movie = video
		await wait_for(1.62 if i==3 else .92,"street"+str(i))
		if not await choose("season_open"): return
		await wait_for(1.36 if i==0 else .82,"book"+str(i))
		if not await choose("season_go"): return
		var s = game.festival_view
		if not s: return
		if i!=2: await wait_for(1.14,"")
		for n in 3:
			var pick:int = [0,1,2][n]
			if i==1: pick = s.target
			if i==2:
				await wait_for(.68,"")
				pick = s.catches[n]
			if i==3: pick = 1 if n<2 else 0
			if not await choose("season_pick"+str(pick)): return
			for j in 85:
				if s.stage==n+1: break
				await wait_for(.01,"")
			check(s.stage==n+1,"step "+str(n))
			if failures: return
			await wait_for(.42 if i!=2 else .1,"")
		if not await choose("season_view"): return
		await wait_for(1.13,"scene"+str(i))
		if not await choose("season_photo"): return
		await wait_for(1.21,"")
		check(s.saved_basename!="" and game.Dates.stamps(game.life)[i]==game.life.day,"festival album")
		if not await choose("season_book"): return
		await wait_for(1.6 if i==3 else .48,"stamps"+str(i))
		if not await choose("season_back"): return
		movie = false
		print("SEASON ",i," frame ",frame)
