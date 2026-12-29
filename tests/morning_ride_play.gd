extends "res://tests/morning_day_play.gd"
## Use --disable-render-loop --fixed-fps 24 -- OUT movie force for a continuous
## input-only recording, including frames when macOS occludes the window.
## Omit both movie and fixed-fps and add "timing" for real frame intervals.
var samples := {}
var before := 0
var manual_draw := "force" in OS.get_cmdline_user_args()

func wait_for(seconds:float,label:String) -> void:
	# Keep screenshot readbacks out of real-time performance samples.
	await super.wait_for(seconds,"" if "timing" in OS.get_cmdline_user_args() else label)

func _process(_dt:float) -> bool:
	if manual_draw: RenderingServer.force_draw(true,_dt)
	if not game or not is_instance_valid(game) or video: return false
	var t := Time.get_ticks_usec()
	if before:
		var dt := t-before
		var group: String = game.life.place
		if game.ride:
			group = "preview"
			if game.crossing!="": group = game.crossing
			elif game.ride.mounted: group = "ride home" if game.ride.home else "ride to office"
		if group not in samples: samples[group] = []
		samples[group].append(dt)
	before = t
	return false

func buttons(id:String) -> bool:
	for i in 920:
		if select(id):
			await wait_for(.37,"")
			return true
		await wait_for(.01,"")
	check(false,"missing %s at %s, buttons=%s"%[id,game.life.place,game.buttons.map(func(b): return b.id)])
	await wait_for(.1,"failed")
	return false

func leg(home:bool) -> bool:
	var name := "in" if home else "out"
	var budget: int = game.life.coins
	var minutes: int = game.life.minutes
	for i in 440:
		if game.offer_ride(): break
		await wait_for(.01,"")
	await wait_for(1.1,name+"_door")
	if not await buttons("ride_start"): return false
	for i in 480:
		if game.stage and game.curtain<=0.: break
		await wait_for(.01,"")
	await wait_for(1.15,name+"_park")
	if not await buttons("ride_board"): return false
	await wait_for(1.38,name+"_bike")
	if not await buttons("ride_guide"): return false
	var bridge := false
	var street := false
	for i in 2000:
		var r = game.ride
		if r.ready_to_park(): break
		if not street and r.progress()>.18:
			await wait_for(.01,name+"_street")
			street = true
		elif not bridge and r.progress()>.484:
			await wait_for(.01,name+"_bridge")
			bridge = true
		await wait_for(.01,"")
	print("leg ",name," cost=",budget-game.life.coins," minutes=",game.life.minutes-minutes," at=",game.ride.drive.center)
	check(game.ride.ready_to_park() and bridge and street and budget-game.life.coins==2,"park and pay once")
	if failures: return false
	await wait_for(.86,name+"_arrived")
	if not await buttons("ride_park"): return false
	await wait_for(1.27,name+"_stop")
	if not await buttons("ride_enter"): return false
	await wait_for(1.43,"home" if home else "lobby")
	check(game.life.place==("night" if home else "lobby") and not game.ride and not game.stage,"3D fully unloaded")
	return failures==0

func steps() -> void:
	for id in ["wake_pair","wash","breakfast","share_meal","out"]:
		if not await buttons(id): return
	for i in 420:
		if game.phase==game.Phase.EXIT: break
		await wait_for(.01,"")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.25,"choice")
	if not await buttons("leave_pair"): return
	if not await leg(false): return
	for id in ["lift","work","pair_switch","pair_order","pair_pick","pair_drop","pair_meet","pair_switch",
		"meeting","lunch","work","director","team","work","leave"]:
		if not await buttons(id): return
		if id=="lift":
			for i in 480:
				if game.life.place=="office": break
				await wait_for(.01,"")
			await wait_for(.9,"office")
		if id=="work" and game.life.work==0:
			for i in 240:
				if game.animation=="work": break
				await wait_for(.01,"")
			await wait_for(.93,"working")
		if id in ["pair_pick","pair_drop"]:
			for i in 520:
				if game.shift.target=="": break
				await wait_for(.01,"")
			await wait_for(.68,id)
		elif id.begins_with("pair_"): await wait_for(.5,"")
	for i in 420:
		if game.shift.meet=="met": break
		await wait_for(.01,"")
	check(game.shift.meet=="met" and game.life.flags.get("paid")==100 and game.shift.money==18,"pay and meet")
	if not await leg(true): return
	movie = false
	check(game.shift.meet=="home" and game.life.coins==146 and game.shift.money==18,"both home, two separate wallets")
	for group in samples:
		var a:Array = samples[group]
		var total:float = a.reduce(func(x,y):return x+y,0.)
		a.sort()
		print("TIMING ",group," frames=",a.size()," fps=",snappedf(a.size()*1e6/total,.1),
			" p95_ms=",snappedf(a[floori(.95*a.size())]*.001,.1)," peak_ms=",snappedf(a.back()*.001,.1))
