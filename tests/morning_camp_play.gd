extends "res://tests/morning_motor_play.gd"

func drive_to(id:String,may_record:bool) -> bool:
	if not await tap(id,1.38): return false
	if not await buttons("motor_auto"): return false
	for i in 730:
		if game.motoring.parked(): break
		if may_record and i==62: await wait_for(.04,"road")
		await wait_for(.01,"")
	check(game.motoring.parked(),"bay")
	return await tap("motor_go",1.28)

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	if not await outing(["sat_start","wash","out","leave_pair"]): return
	if not await buttons("motor_open") or not await buttons("motor_go") or not await buttons("motor_go"): return
	if not await drive_to("motor_go",false): return
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.7,"lake")
	if not await drive_to("motor_camp",true): return
	await wait_for(1.15,"pitch")
	if not await tap("motor_go",3.41,"tent"): return
	if not await tap("motor_go",3.48,"grill"): return
	if not await tap("motor_two",.63): return
	if not await tap("motor_go",.38): return
	if not await tap("motor_go",.38,"turn"): return
	if not await tap("motor_go",1.77,"share"): return
	await wait_for(4.12,"fire")
	if not await tap("motor_go",2.32,"sky"): return
	if not await tap("motor_two",.67,"stars"): return
	if not await tap("motor_photo",1.75): return
	check(game.motoring.camp.picture.begins_with("camp-"),"camp photo")
	press(KEY_F2)
	await wait_for(1.64,"")
	if not await tap("motor_go",3.42,"sleep"): return
	await wait_for(9.76,"dawn")
	check(game.life.day==7 and game.life.minutes==360,"Sunday sunrise")
	if not await tap("motor_view",1.08,"morning"): return
	if not await tap("motor_photo",1.38): return
	if not await tap("motor_go",1.62,"back"): return
	check(game.on_date() and game.life.minutes==405,"Sunday street")
	movie = false
	print("CAMP PLAY ",frame," frames")
