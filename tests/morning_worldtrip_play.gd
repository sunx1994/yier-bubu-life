extends "res://tests/morning_motor_play.gd"
## Drive the weekend route with the same buttons and keys as the player.
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	game.start_profiles()
	if not await outing(["sat_start","wash","out","leave_pair"]): return
	for j in 180:
		if game.can_depart(): break
		await wait_for(.01,"")
	await wait_for(.3,"")
	movie = video
	frame = 0
	pressed_at = -1.
	var initial:int = game.life.minutes
	await wait_for(1.1,"street")
	if not await tap("world_open",1.6,"map"): return
	for i in 4:
		if not await tap("world_"+str(i),.8): return
		var span:float = game.atlas.SPAN[i]
		if not await tap("world_go",span*.42,["lift","lodge","liner","plane"][i]): return
		await wait_for(span*.58+.84,["mount","pool","deck","port"][i])
		check(game.atlas.mode=="visit" and game.vista,"arrival")
		if i==0:
			hold(KEY_A,true)
			await wait_for(.28,"")
			hold(KEY_A,false)
		if not await tap("world_1" if i>0 else "world_0",.95): return
		if not await tap("world_go",.91,["flag","soak","jump","mail"][i]): return
		await wait_for(.48 if i==2 else .98,["peak","spring","dolphins","town"][i])
		check(game.atlas.count()==i+1,"stamp")
		if not await tap("world_snap",.89): return
		check(game.vista.saved_basename!="" and FileAccess.file_exists(game.album.path_join(game.vista.saved_basename)),"photo")
		if i==3 and not await tap("world_view",1.44,"wide"): return
		if not await tap("world_back",.84): return
	check(game.life.coins==6 and game.life.minutes==initial+550,"wallet and time")
	if not await tap("world_back",.6,"return"): return
	press(KEY_F2)
	await wait_for(.78,"")
	press(KEY_F3)
	await wait_for(1.12,"restore")
	check(game.slot.last_ok and game.life.souvenirs.worldtrip.stamps==[6,6,6,6],"reload")
	press(KEY_F12)
	await wait_for(1.6,"final")
	check(game.atlas and game.atlas.count()==4,"stamps after load")
	movie = false
	press(KEY_K)
	await wait_for(.3,"")
	print("WORLDTRIP PLAY ",frame," frames")
