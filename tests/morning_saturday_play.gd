extends "res://tests/morning_ride_play.gd"
## Real launcher and pointer events. Only the photo directory is redirected.
func settle(label:String,delay:=.55) -> bool:
	for i in 920:
		if game.room_dest.x<0 and not game.has_route and game.timer<=0 and game.mall.waiting=="":
			await wait_for(delay,label)
			return true
		await wait_for(.01,"")
	check(false,"stuck at "+label)
	return false

func drop_at(x:float) -> bool:
	for i in 290:
		if absf(game.mall.machine.x-x)<5.: return await buttons("claw_drop")
		await wait_for(.01,"")
	check(false,"claw never reached "+str(x))
	return false

func steps() -> void:
	game.album = out.path_join("photographs")
	movie = video
	frame = 0
	pressed_at = -1.
	var l = game.life
	await wait_for(1.1,"start")
	for id in ["sat_start","wash","out","leave_pair","sat_go","service","es_up","crane"]:
		if not await buttons(id): return
		if not await settle(id,.55 if id!="crane" else .25): return
	if not await drop_at(516.): return
	await wait_for(2.1,"miss")
	if not await buttons("sat_swap"): return
	await wait_for(1.1,"change")
	if not await drop_at(706.): return
	await wait_for(4.4,"caught")
	if not await buttons("sat_give"): return
	await wait_for(1.97,"gift")
	await wait_for(2.1,"after")
	for id in ["es_up","photo","mall_close","directory","level1","service","mall_exit","sat_home","phone","phone_album","album_frame","phone_close"]:
		if not await buttons(id): return
		var name:String = {"es_up":"third","service":"bonus"}.get(id,id)
		if not await settle(name,1.6 if id in ["photo","sat_home","phone_album","album_frame"] else .58): return
	await wait_for(1.1,"home")
	check(l.place=="night" and l.flags.has("mall_bonus") and l.flags.get("date_toy")=="薄荷猫","complete date")
	check(l.souvenirs.pair_owners["薄荷猫"].owner=="一二","Bubu gave the toy to Yier")
	check(game.memories.print_image!=null and game.memories.framed.begins_with("mall-"),"photo saved and pinned")
	print("SATURDAY MOVIE ",frame," frames, ",l.coins," coins, ",game.shift.money," Bubu, ",l.souvenirs)
	movie = false
