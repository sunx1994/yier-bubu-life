extends "res://tests/morning_saturday_play.gd"
## -- OUT prepare force builds a real seven-day checkpoint for other runs.
## -- OUT movie force CHECKPOINT_DIRECTORY records only interactive gameplay.
const Week = preload("res://tests/diary_week.gd")

func press(code:Key) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.pressed = true
	root.push_input(key,true)
	key.pressed = false
	root.push_input(key,true)

func outing(route:Array) -> bool:
	for id in route:
		if not await buttons(id): return false
		if not await settle("",.18): return false
	return true

func prepare_week() -> void:
	game.set_process(false)
	var ok:bool = Week.weekdays(game)
	game.set_process(true)
	check(ok,"workdays with five completed stories")
	if not ok: return
	await wait_for(.84,"saturday")
	if not await outing(["wake_pair","wash","out","leave_pair","sat_go","service","es_up","crane"]): return
	if not await drop_at(516.): return
	await wait_for(2.25,"miss")
	if not await buttons("sat_swap"): return
	await wait_for(1.1,"")
	if not await drop_at(706.): return
	await wait_for(4.4,"caught")
	if not await buttons("sat_give"): return
	await wait_for(4.1,"gift")
	if not await outing(["es_up","photo","mall_close","directory","level1","service","mall_exit","sat_home"]): return
	if not await outing(["night_bed","night_tuck","next","wake_pair","sun_yes","wash","out","leave_pair","sun_go","sun_table","sun_pick0","sun_treat","sun_share"]): return
	await wait_for(3.9,"cake")
	if not await buttons("sun_snap"): return
	await wait_for(1.95,"photo")
	if not await outing(["sun_leave","sat_home"]): return
	await wait_for(1.35,"at_home")
	var l = game.life
	check(l.day==7 and l.place=="night" and l.souvenirs.get("photo",{}).get("file","")!="" and l.souvenirs.get("coffee_date",{}).get("photo","")!="" and l.souvenirs.get("pair_owners",{}).has("薄荷猫"),"two photos and toy")
	press(KEY_F2)
	await wait_for(.65,"saved")
	check(game.slot.exists(),"Sunday checkpoint")

func steps() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := out if "prepare" in args else args[-1]
	game.album = folder.path_join("photos")
	game.slot.path = folder.path_join("this-week.bin")
	if "prepare" in args:
		await prepare_week()
		return
	press(KEY_F3)
	await wait_for(.65,"load")
	check(game.life.day==7 and game.life.place=="night","restore seven days")
	if failures: return
	await read_week()

func read_week() -> void:
	movie = video
	frame = 0
	pressed_at = -1.
	var l = game.life
	var before := [l.minutes,l.coins,game.shift.money,l.needs.duplicate(),game.breakfast.needs.duplicate()]
	await wait_for(1.6,"home")
	if not await buttons("log_open"): return
	await wait_for(2.4,"sun")
	check(game.diary.count_week()==7 and game.diary.photo!=null,"seven days and real photo")
	for i in 6:
		if not await buttons("log_day"+str(i)): return
		await wait_for(2.05,"day"+str(i+1))
	if not await buttons("log_other"): return
	await wait_for(1.96,"toy")
	if not await buttons("log_day4"): return
	await wait_for(1.34,"film")
	if not await buttons("log_read"): return
	if not await settle("sit",2.19): return
	await wait_for(2.34,"talk")
	if not await buttons("log_heart"): return
	await wait_for(1.23,"heart")
	await wait_for(1.78,"signed")
	if not await buttons("log_close"): return
	await wait_for(1.43,"marked")
	if not await buttons("log_choose"): return
	await wait_for(2.36,"chosen")
	if not await buttons("log_read"): return
	await wait_for(3.95,"together")
	if not await buttons("log_star"): return
	await wait_for(2.91,"star")
	if not await buttons("log_close"): return
	await wait_for(1.6,"bond")
	if not await buttons("log_letter"): return
	await wait_for(4.65,"letter")
	if not await buttons("log_breakfast"): return
	await wait_for(2.22,"promise")
	if not await buttons("log_close") or not await buttons("log_close"): return
	await wait_for(.76,"back")
	check(before==[l.minutes,l.coins,game.shift.money,l.needs,game.breakfast.needs],"no money, time or stats from reading")
	if not await buttons("night_bed"): return
	for i in 420:
		if game.phase==game.Phase.BEDSIDE: break
		await wait_for(.01,"")
	await wait_for(.87,"bed")
	if not await buttons("night_tuck") or not await buttons("next"): return
	await wait_for(.9,"quilt")
	if not await buttons("wake_pair") or not await settle("wake",2.76): return
	if not await buttons("wash") or not await buttons("breakfast"): return
	if not await buttons("share_meal") or not await settle("",2.07): return
	await wait_for(.97,"kept")
	if not await buttons("log_open"): return
	await wait_for(2.14,"new_week")
	if not await buttons("log_prev"): return
	await wait_for(1.48,"old_week")
	if not await buttons("log_letter"): return
	await wait_for(3.74,"fulfilled")
	var j = game.diary.j
	check(l.day==8 and j.plans.get(1,{}).get("done")==8 and game.Journal.level(j)==3,"actual next week promise completed")
	movie = false
	press(KEY_F1)
	await process_frame
	await process_frame
	check(app.active==-1,"F1 suspends the letter")
	press(KEY_1)
	await process_frame
	await process_frame
	check(app.morning==game and game.diary.scene=="letter" and game.diary.day==1,"resume at the same letter")
	print("DIARY PLAY ",frame," frames, ",l.clock()," ",l.coins," ",game.shift.money," days ",j.days.size()," marks ",j.marks," plans ",j.plans)
