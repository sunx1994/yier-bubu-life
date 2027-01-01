extends "res://tests/morning_motor_play.gd"
## Isolated input-only run. Export the same generated PCM as the game for
## the 24 fps offscreen capture, whose wall time differs from the audio device.
func choose(id:String,t:=.8,label:="") -> bool:
	for i in 24:
		var cooking:bool = game.club!=null and game.club.stage in ["stall","cook"]
		if select("club_"+id):
			if cooking and id=="go": print("CLUB GRILL ",frame)
			await wait_for(t,label)
			return true
		await wait_for(.01,"")
	check(false,"missing club_"+id)
	return false

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	game.start_profiles()
	if not await outing(["sat_start","wash","out","leave_pair"]): return
	for i in 180:
		if game.can_club(): break
		await wait_for(.01,"")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.4,"street")
	for cue in ["toss","bell","pop"]: game.audio.sound_for(cue).save_to_wav(out.path_join(cue+".wav"))
	if not await choose("open",1.64,"invite"): return
	for id in ["0","1","2","talk"]:
		if not await choose(id,.88): return
	await wait_for(.65,"friends")
	print("CLUB AUDIO ",frame)
	if not await choose("go",.05): return
	var s = game.club
	if not s or not s.music: return
	check(s.music.save_to_wav(out.path_join("duet.wav"))==OK,"music")
	var down := false
	for i in 540:
		if s.stage!="sing": break
		if down and not s.holding:
			hold(KEY_SPACE,false)
			down = false
		if s.next<s.chart.size() and s.beat()>=s.chart[s.next][0] and not down:
			hold(KEY_SPACE,true)
			down = true
		await wait_for(.01,"duet" if i==271 else "")
	hold(KEY_SPACE,false)
	print("CLUB RESULT ",frame," ",s.score," ",s.combo)
	check(s.stage=="result" and s.score>75,"song score")
	await wait_for(1.3,"result")
	if not await choose("photo",1.1): return
	if not await choose("food",1.55,"river"): return
	if not await choose("go",1.1): return
	if not await choose("help",1.07): return
	if not await choose("spice",1.12,"grill"): return
	for i in 3:
		for j in 250:
			if s.grill[i].warm: break
			await wait_for(.01,"")
		if not await choose(str(i),.3): return
		if not await choose("go",.61): return
	for i in 3:
		for j in 250:
			if s.grill[i].warm: break
			await wait_for(.01,"")
		if not await choose(str(i),.31): return
		if i==1 and not await choose("share",.57): return
		if not await choose("serve",1.15): return
	check(s.stage=="table","seated")
	await wait_for(.6,"table")
	for id in ["order","0","0","2","3","5","go","talk","photo"]:
		if not await choose(id,1.28,"order" if id=="5" else ""): return
	await wait_for(1.1,"night")
	if not await choose("back",.88): return
	press(KEY_F2)
	await wait_for(.58,"")
	press(KEY_F3)
	await wait_for(.84,"return")
	check(game.slot.last_ok and game.had_wine() and game.life.coins==18,"night readback")
	print("CLUB PLAY ",frame," frames ",game.life.coins)
	movie = false
