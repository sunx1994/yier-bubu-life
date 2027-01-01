extends "res://tests/morning_motor_play.gd"
## Drive only with actual game buttons and keyboard events. Steering follows terrain.
func descend(i:int) -> void:
	var s = game.ski
	hold(KEY_W,true)
	hold(KEY_SHIFT,true)
	var turn := 0
	var labels := {}
	for j in 1020:
		if s.mode!="ski": break
		var r = s.riders[s.lead]
		var d:float = r.d
		var label := ""
		if i==0:
			if j==83: press(KEY_SPACE)
			if j==117: press(KEY_TAB)
			if j==146: press(KEY_V)
			if j==178: press(KEY_C)
			if j==202: press(KEY_V)
			if j==72: label = "first"
			if j==168: label = "faces"
		if i==1 and j==175: press(KEY_V)
		if i==1 and j==220: press(KEY_V)
		if i==1 and d>68.: label = "forest"
		if i==2 and d>14.: label = "racing"
		if i==2 and d>70.: label = "air"
		if i==2 and d>281.: label = "finish"
		var lane := -1.1 if i<2 else 0.
		var err:float = s.center(d+r.speed*.32)+lane-r.x-r.vx*.285
		var desired := int(signf(err)) if absf(err)>.15 else 0
		if desired!=turn:
			if turn!=0: hold(KEY_D if turn>0 else KEY_A,false)
			if desired!=0: hold(KEY_D if desired>0 else KEY_A,true)
			turn = desired
		if labels.has(label): label = ""
		labels[label] = true
		await wait_for(.01,label)
	for k in [KEY_SHIFT,KEY_W,KEY_A,KEY_D]: hold(k,false)
	check(s.mode=="result","finish course")
	var rider = s.riders[s.lead]
	print("SLOPE ",i," ",frame," t=",rider.time," falls=",rider.falls," rank=",s.rank," nuts=",s.collected.size()," launch=",rider.launches)
	check(rider.launches>=s.ramps.size(),"launch")
	await wait_for(1.35,"result"+str(i))

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	game.start_profiles()
	if not await outing(["sat_start","wash","out","leave_pair"]): return
	for j in 180:
		if game.can_depart(): break
		await wait_for(.01,"")
	if not await tap("world_open",.82): return
	if not await tap("world_go",1.04): return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(3.98,"peak")
	if not await tap("world_ski",1.16,"friends"): return
	if not game.ski: return
	for id in ["npc0","npc2","npc3"]:
		if not await tap("ski_"+id,1.06,id): return
	for i in 3:
		if i==2 and not await tap("ski_npc1",1.15,"fox"): return
		if i and not await tap("ski_"+str(i),.83): return
		if not await tap("ski_go",.11): return
		await descend(i)
		if i==0: check(game.ski.lead==1 and game.vista.saved_basename.begins_with("ski-"),"swap and ski photo")
		if not await tap("ski_back",.51): return
	var rec:Dictionary = game.ski.records.duplicate(true)
	check(rec.best[5]>0,"Bubu personal best")
	if not await tap("ski_back",.57): return
	if not await tap("world_go",.84,"flag"): return
	if not await tap("world_back",.45): return
	if not await tap("world_back",.51): return
	press(KEY_F2)
	await wait_for(.55,"")
	press(KEY_F3)
	await wait_for(.62,"return")
	check(game.slot.last_ok and game.life.coins==42 and game.life.souvenirs.ski==rec,"old ticket and medal saved")
	movie = false
	print("SKI PLAY ",frame," frames")
