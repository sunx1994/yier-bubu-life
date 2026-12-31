extends "res://tests/morning_office_play.gd"
## Continuous launcher run. No calendar, wallets, guest scores or save data injected.
func tap(id:String,t:=.48,label:="") -> bool:
	if not await buttons(id): return false
	await wait_for(t,label)
	return true

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	var l = game.life
	movie = video
	frame = 0
	pressed_at = -1.
	if not await outing(["wake_pair"]): return
	await wait_for(1.18,"morning")
	if not await tap("plan_open",2.43,"invite"): return
	if not await tap("plan_separate",1.1): return
	if not await outing(["wash","out","leave_pair","guide","lift"]): return
	await wait_for(1.26,"courier")
	if not await tap("phone",1.54,"memo") or not await buttons("phone_close"): return
	if not await buttons("work"): return
	for i in 200:
		if game.animation=="work": break
		await wait_for(.01,"")
	await wait_for(.94,"desk")
	if not await settle("",.5): return
	for i in 320:
		if game.can_clock_out(): break
		await wait_for(.01,"")
	await wait_for(1.24,"paid")
	check(game.shift.order=="paid" and game.shift.money==game.shift.JOB.fee and l.work==1,"one automatic order")
	if not await tap("plan_open",2.08,"office"): return
	if not await tap("plan_early",1.21,"confirm"): return
	if not await outing(["plan_leave"]): return
	await wait_for(1.27,"off")
	check(l.place=="street" and game.shift.meet=="met" and not l.flags.has("paid"),"early reunion")
	if not await outing(["guide"]): return
	await wait_for(.86,"return")
	if not await tap("plan_open",2.13,"book"): return
	if not await tap("plan_close"): return
	press(KEY_F2)
	await wait_for(.8,"saved")
	check(game.slot.exists() and l.minutes<900 and l.coins==50,"daytime home")
	if not await buttons("sleep"): return
	for i in 360:
		if l.place=="report": break
		await wait_for(.01,"")
	await wait_for(1.21,"report")
	if not await outing(["next","wake_pair"]): return
	await wait_for(1.2,"rain")
	if not await tap("plan_open",2.42,"tomorrow"): return
	check(l.day==2 and game.plan_stops==["shop"],"Bubu suggests a rainy-day shift")
	if not await tap("plan_park",1.68,"two"): return
	if not await tap("plan_save",.8): return
	if not await outing(["wash","out","leave_pair"]): return
	for i in 180:
		if game.can_swing(): break
		await wait_for(.01,"")
	await wait_for(1.05,"street")
	check(game.on_date() and l.day==2 and not game.shift.active,"Tuesday leave")
	if not await tap("phone",1.38,"rain_memo") or not await buttons("phone_close"): return
	if not await tap("plan_open",1.48,"route"): return
	if not await tap("plan_go",1.46,"shop"): return
	if not await tap("beans_shop",.47) or not await tap("beans_fill",.8): return
	if not await tap("beans_go",.61) or not await tap("beans_go",1.86,"order"): return
	if not await tap("beans_three",.12): return
	for i in 100:
		if game.baristas.exact(): break
		await wait_for(.01,"")
	if not await tap("beans_go",1.86): return
	if not await tap("beans_two",2.59,"berry"): return
	if not await tap("beans_go",2.15,"thank"): return
	if not await tap("beans_back",1.25) or not await tap("beans_go",1.74,"till"): return
	if not await tap("beans_back",.72) or not await tap("plan_open",1.56,"next_stop"): return
	check(game.plan_stops==["park"],"only the completed stop removed")
	if not await tap("plan_go",1.32): return
	for j in 3:
		if not await tap("meadow_action",.86): return
	if not await tap("meadow_pair",1.8,"kite"): return
	if not await tap("meadow_back",.64) or not await tap("plan_open",1.74,"together"): return
	check(game.plan_stops.is_empty(),"both stops complete")
	if not await outing(["plan_home"]): return
	if not await tap("plan_open",2.86,"history"): return
	if not await tap("plan_close",.72): return
	press(KEY_F2)
	await wait_for(1.18,"final")
	check(game.slot.exists() and l.place=="night" and l.day==2 and game.Agenda.past(l).size()==4,"two consecutive days")
	movie = false
	print("PLANS PLAY ",frame," frames")
