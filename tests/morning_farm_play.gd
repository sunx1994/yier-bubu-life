extends "res://tests/morning_plans_play.gd"
## One continuous run from Monday at home to Tuesday's first customer.
func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	var l = game.life
	movie = video
	frame = 0
	pressed_at = -1.
	if not await outing(["wake_pair"]): return
	await wait_for(.97,"home")
	if not await tap("farm_open",1.21,"open"): return
	for crop in ["tomato","carrot","berry"]:
		if crop!="tomato" and not await tap("farm_"+crop,.34): return
		if not await tap("farm_go",1.37): return
		if not await tap("farm_go",.64,"water_"+crop): return
		await wait_for(1.49,"")
	check(game.garden.pots==[1,1,1],"three watered boxes")
	if not await tap("farm_back",.61): return
	if not await tap("plan_open",.71) or not await tap("plan_separate",.34): return
	if not await outing(["wash","out","leave_pair","guide","lift"]): return
	if not await buttons("work"): return
	for i in 640:
		if game.can_clock_out(): break
		await wait_for(.01,"")
	if not await tap("plan_open",.75) or not await tap("plan_early",.92): return
	if not await outing(["plan_leave","guide"]): return
	press(KEY_F2)
	await wait_for(1.23,"saved")
	check(game.slot.exists() and game.shift.order=="paid","ordinary evening checkpoint")
	if not await buttons("sleep"): return
	for i in 360:
		if l.place=="report": break
		await wait_for(.01,"")
	if not await outing(["next","wake_pair"]): return
	if not await tap("farm_open",1.85,"ripe"): return
	check(l.day==2 and game.garden.level(0)==3,"real next morning")
	if not await tap("farm_lens",.96,"near"): return
	if not await tap("farm_photo",.83): return
	check(game.farm_view.saved_basename.begins_with("garden-"),"clean photo")
	if not await tap("farm_lens",.55): return
	for crop in ["tomato","carrot","berry"]:
		if crop!="tomato" and not await tap("farm_"+crop,.29): return
		if not await tap("farm_go",.48,"pick_"+crop): return
		await wait_for(1.22,"")
	check(game.garden.basket==[2,2,2],"picked all")
	if not await tap("farm_cook",.65,"cut"): return
	if not await tap("farm_go",1.11,"soup"): return
	if not await tap("farm_go",1.13,"share"): return
	await wait_for(1.94,"bowls")
	if not await tap("farm_go",.48): return
	if not await tap("farm_send",.53,"supply"): return
	await wait_for(1.87,"sent")
	check(game.garden.basket==[1,1,1] and l.souvenirs.roastery.stock==[0,0,1],"sent one berry")
	if not await tap("farm_back",.63): return
	if not await tap("log_open",2.26,"diary"): return
	check(game.diary.kind=="farm" and game.diary.data.size()==2 and game.diary.data[0]=="both" and game.diary.photo!=null,"shared memory")
	if not await tap("log_close",.31): return
	if not await tap("plan_open",1.43,"plan"): return
	check(game.plan_stops==["shop"],"Tuesday suggestion")
	if not await tap("plan_save",.62): return
	if not await outing(["wash","out","leave_pair"]): return
	for i in 180:
		if game.can_swing(): break
		await wait_for(.01,"")
	if not await tap("plan_open",1.) or not await tap("plan_go",1.12): return
	var money:int = l.coins
	var other:int = game.shift.money
	if not await tap("beans_shop",.57) or not await tap("beans_fill",1.93,"stock"): return
	if not await tap("beans_go",.62) or not await tap("beans_go",1.86,"order"): return
	check(l.coins==money-10,"only buy beans and milk")
	if not await tap("beans_three",.12): return
	for i in 100:
		if game.baristas.exact(): break
		await wait_for(.01,"")
	if not await tap("beans_go",1.86): return
	if not await tap("beans_two",2.59,"berry"): return
	if not await tap("beans_go",2.15,"thanks"): return
	if not await tap("beans_back",1.15) or not await tap("beans_go",2.77,"till"): return
	var book = game.baristas.ledger
	check(book.farm_used and book.stock==[2,1,0] and book.totals().used==2,"milk only, own berries")
	check(l.coins+game.shift.money==money+other-10+book.totals().sales+book.totals().tips,"wallet check")
	print("FARM PLAY ",frame," frames")
