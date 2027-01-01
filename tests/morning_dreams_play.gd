extends "res://tests/morning_motor_play.gd"
## Full price, original start. Only the two file destinations are redirected.
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	game.start_profiles()
	if not await outing(["wake_pair","wash"]): return
	await wait_for(.63,"")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.23,"home")
	for entry in [
		["open",1.48,"desk"],["role",1.77,"roles"],["two",1.22,"job"],
		["practice",.92,"paint"],["three",1.14,"night"],["go",1.55,"work"],["go",.55,""],
		["order",1.62,"brief"],["one",.68,""],["copy",.48,""],["copy",1.19,"match"],
		["go",2.01,"level"],["go",.53,""],["swap",1.02,"swap"],["role",.9,""],
		["three",.93,"writer"],["order",1.3,"book"],["two",.78,""],["copy",.91,"sea"],
		["go",1.61,"paid"],["go",.49,""],["shop",2.17,"found"],["go",1.95,"sign"],
		["go",.54,""],["shop",1.62,"stall"],["two",1.36,"mail"],["option",1.32,"compare"],
		["option",.96,""],["go",2.06,"profit"],["go",.63,""],["shop",1.64,"ledger"],
		["back",.64,""],["back",.77,"returned"]]:
		if not await tap("dream_"+entry[0],entry[1],entry[2]): return
	var d = game.life.souvenirs.dreams
	check(d.roles==[1,2] and d.xp==[[0,4,0],[0,0,3]],"independent skills")
	check(d.earned==[19,19] and d.profit==24 and d.runs==1,"two orders and a print run")
	check(game.life.coins==57 and game.shift.money==31 and game.life.minutes==660,"wallets, fees and time")
	press(KEY_F2)
	await wait_for(.78,"")
	press(KEY_F3)
	await wait_for(.97,"restore")
	check(game.slot.last_ok and game.life.souvenirs.dreams==d and game.life.job==1,"round trip")
	press(KEY_J)
	await wait_for(1.83,"journal")
	check(game.diary and game.diary.kind=="dreams","diary")
	press(KEY_ESCAPE)
	await wait_for(.6,"")
	press(KEY_F11)
	await wait_for(1.6,"final")
	movie = false
	press(KEY_K)
	await wait_for(.3,"")
	print("DREAMS PLAY ",frame," frames")
