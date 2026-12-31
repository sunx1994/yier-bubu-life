extends "res://tests/morning_plans_play.gd"
## Real launcher and pointer/keyboard input. No writes to the regular album or slot.
func hold(code:Key,down:bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = down
	root.push_input(e,true)

func drive_leg(back:bool) -> bool:
	var t = game.motoring
	if not await tap("motor_go",1.85,"in" if back else "out"): return false
	check(t.mode=="drive" and t.homeward==back,"boarded")
	if not back:
		hold(KEY_W,true)
		await wait_for(1.55,"roll")
		hold(KEY_A,true)
		await wait_for(.36,"")
		hold(KEY_A,false)
		await wait_for(.68,"steer")
		hold(KEY_W,false)
		hold(KEY_SPACE,true)
		await wait_for(1.17,"brake")
		hold(KEY_SPACE,false)
		check(t.distance>9. and t.offset<t.BAY and t.speed==0.,"manual wheel, gas and brake")
	if not await buttons("motor_auto"): return false
	var front := false
	var bridge := false
	var flowers := false
	var takeover := false
	for i in 870:
		if t.parked(): break
		if not back and not takeover and t.remaining()<27.:
			takeover = true
			hold(KEY_W,true)
		elif takeover and t.remaining()<=5.85:
			hold(KEY_W,false)
			hold(KEY_SPACE,true)
			await wait_for(1.12,"stopped")
			hold(KEY_SPACE,false)
			check(not t.auto and t.parked(),"manual braking in lake bay")
			break
		elif not front and t.distance>38.:
			front = true
			if not await tap("motor_view",1.37,"passenger" if back else "faces"): return false
		elif t.close and t.distance>82.:
			if not await tap("motor_view",.35): return false
		elif t.zone()=="蓝溪桥" and not bridge and (back or t.distance>109.):
			bridge = true
			await wait_for(.35,"river" if back else "bridge")
		elif t.zone()=="向日葵花田" and not flowers and (back or t.distance>32.):
			flowers = true
			await wait_for(.14,"field" if back else "farm")
		await wait_for(.01,"")
	check(t.parked() and bridge and flowers,"arrived at the correct bay")
	await wait_for(1.32,"town" if back else "park")
	if failures: return false
	return await tap("motor_go",2.32,"finish" if back else "lake")

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await outing(["sat_start","wash","out","leave_pair"]): return
	var l = game.life
	var start:int = l.minutes
	var wallet:int = l.coins
	var other:int = game.shift.money
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.48,"street")
	if not await tap("motor_open",1.77,"shop"): return
	if not game.motoring:
		check(false,"opened car shop")
		return
	if not await tap("motor_sport",1.14,"sport"): return
	if not await tap("motor_trail",1.18,"trail"): return
	if not await tap("motor_view",1.17,"inspect"): return
	if not await tap("motor_pick",1.68,"pick"): return
	if not await tap("motor_view",.74): return
	if not await tap("motor_paint",1.21,"color"): return
	if not await tap("motor_go",1.37,"buy"): return
	if not await tap("motor_go",2.29,"keys"): return
	check(l.coins==wallet-42 and game.shift.money==other and game.motoring.own,"one payment")
	if failures or not await drive_leg(false): return
	check(l.minutes==start+30 and l.souvenirs.motor.trips==1,"arrival")
	if not await tap("motor_view",1.2,"near"): return
	if not await tap("motor_view",.93): return
	if not await tap("motor_photo",1.41,"photo"): return
	check(game.motoring.snap.begins_with("drive-"),"lake photo")
	if not await tap("motor_swap",1.35,"swap"): return
	if not await drive_leg(true): return
	check(game.motoring.brown and l.minutes==start+60,"Bubu returned")
	if not await tap("motor_go",1.24,"back"): return
	check(game.can_motor() and not game.motor_view and l.coins==wallet-42,"back on the original street")
	if not await outing(["sat_home"]): return
	if not await tap("log_open",2.23,"diary"): return
	check(game.diary.kind=="drive" and game.diary.photo!=null,"drive photo inside diary")
	if not await tap("log_close",.4): return
	press(KEY_F2)
	await wait_for(1.44,"saved")
	check(game.slot.exists() and l.place=="night" and l.coins==wallet-42 and game.shift.money==other,"evening checkpoint")
	movie = false
	print("MOTOR PLAY ",frame," frames, time ",l.clock()," wallets ",l.coins," / ",game.shift.money)
