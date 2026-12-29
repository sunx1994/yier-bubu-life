extends "res://tests/morning_diary_play.gd"
## Launcher, pointer and keyboard events only. Start with an empty output directory.
func fitting(id:String,delay:float,label:String) -> bool:
	if not await buttons("style_"+id): return false
	await wait_for(delay,label)
	return true

func steps() -> void:
	game.slot.path = out.path_join("day.bin")
	game.album = out.path_join("photos")
	if not await outing(["sat_start","wash","out","leave_pair","sat_go"]): return
	var coins:int = game.life.coins
	var money:int = game.shift.money
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.54,"mall")
	if not await buttons("visit_cloth") or not await settle("entry",1.92): return
	var time:int = game.life.minutes
	if not await fitting("open",2.06,"hat"): return
	if not await fitting("tab_0",1.34,"rabbit"): return
	if not await fitting("walk",1.35,"walk"): return
	if not await fitting("tab_4",.95,"ears"): return
	if not await fitting("gift",1.54,"voucher"): return
	if not await fitting("pay",.74,"first"): return
	await wait_for(2.98,"received")
	if not await fitting("more",1.23,"complete"): return
	if not await fitting("self",1.24,"pay"): return
	if not await fitting("pay",3.65,"bought"): return
	if not await fitting("other",1.16,"fern"): return
	if not await fitting("pick_4",1.28,"twins"): return
	if not await fitting("pick_5",1.05,"deer"): return
	if not await fitting("gift",1.35,"gift"): return
	if not await fitting("pay",.7,"second"): return
	await wait_for(3.2,"thanks")
	if not await fitting("more",.6,"owned"): return
	if not await fitting("hi",.84,"pair"): return
	if not await fitting("snap",1.17,"printed"): return
	if not await fitting("cancel",.92,"shop"): return
	check(time==game.life.minutes and game.life.coins==coins-32 and game.shift.money==money,"only missing pieces billed, time frozen")
	if not await outing(["shop_exit","mall_exit","sat_home"]): return
	await wait_for(.97,"home")
	press(KEY_F2)
	await wait_for(1.32,"save")
	check(game.slot.exists(),"save after returning")
	if not await fitting("open",1.31,"closet"): return
	if not await fitting("tab_4",1.12,"yier"): return
	if not await fitting("who_1",1.02,"bubu"): return
	if not await fitting("tab_0",1.47,"sets"): return
	check(game.closet.pair==[game.Looks.PRESETS[4],game.Looks.PRESETS[5]],"both sets in the home wardrobe")
	if not await fitting("cancel",.92,"bedroom"): return
	movie = false
	print("BOUTIQUE PLAY ",frame," frames, Yier ",game.life.coins," Bubu ",game.shift.money," bought ",game.Looks.owned(game.life).size()," pieces at ",game.life.clock())
