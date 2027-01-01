extends "res://tests/morning_motor_play.gd"
## The only fixture is the starting balances in a disposable pair slot.
## All subsequent transactions and movement use gameplay inputs.
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	game.life.coins = 220
	game.shift.money = 36
	game.start_profiles()
	if not await outing(["wake_pair","wash"]): return
	await wait_for(.61,"")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.18,"home")
	if not await tap("villa_open",1.93,"yard"): return
	if not await tap("villa_next",1.68,"pine"): return
	if not await tap("villa_go",1.21,"short"): return
	if not await tap("villa_next",.72): return
	if not await tap("villa_hall",1.18,"hall"): return
	if not await tap("villa_loft",1.23,"loft"): return
	if not await tap("villa_yard",.81): return
	if not await tap("villa_bank",.87): return
	if not await tap("villa_go",1.04,"saving"): return
	if not await tap("villa_back",.6): return
	if not await tap("villa_go",1.55,"confirm"): return
	if not await tap("villa_go",1.73,"keys"): return
	if not await tap("villa_go",1.44,"boxes"): return
	if not await tap("villa_go",1.44,"van"): return
	await wait_for(2.51,"moved")
	check(game.life.coins==0 and game.shift.money==16 and game.life.minutes==530,"joint purchase and move")
	var step := InputEventKey.new()
	step.keycode = KEY_D
	step.pressed = true
	Input.parse_input_event(step)
	await wait_for(.59,"walk")
	step = step.duplicate()
	step.pressed = false
	Input.parse_input_event(step)
	check(game.villa.offset.x>.5,"walk in the yard")
	await wait_for(.72,"")
	if not await tap("villa_photo",1.04,"photo"): return
	if not await tap("villa_go",1.82,"water"): return
	await wait_for(1.96,"")
	if not await tap("villa_hall",.93,""):
		return
	if not await tap("villa_go",1.75,"cocoa"): return
	await wait_for(1.48,"")
	if not await tap("villa_stairs",1.57,"steps"): return
	await wait_for(2.12,"upstairs")
	check(game.villa.room==2,"reached the reading nook")
	if not await tap("villa_go",1.76,"read"): return
	await wait_for(2.04,"")
	if not await tap("villa_back",.69,"returned"): return
	press(KEY_F2)
	await wait_for(.66,"")
	check(game.slot.last_ok and game.slot.exists(),"manual save")
	press(KEY_F3)
	await wait_for(.91,"restore")
	check(game.slot.last_ok and game.life.minutes==575 and game.life.souvenirs.villa.flowers==1,"read back")
	press(KEY_J)
	await wait_for(1.67,"journal")
	check(game.diary.kind=="villa" and game.diary.photo!=null,"housewarming diary")
	press(KEY_ESCAPE)
	await wait_for(.53,"")
	press(KEY_F10)
	await wait_for(1.56,"again")
	check(game.villa and game.villa.mode=="live","own home on return")
	movie = false
	press(KEY_K)
	await wait_for(.3,"")
	print("VILLA PLAY ",frame," frames")
