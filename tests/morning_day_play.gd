extends "res://tests/morning_play.gd"
## Launcher, real pointer events only. Run with --fixed-fps 24 -- OUT [movie].
## No save or test state injection. Save the continuous office-to-home segment.
var video := false

func select(id:String) -> bool:
	if game.room_dest.x>=0 or game.has_route: return false
	if game.timer>0 and not id.begins_with("pair_"): return false
	for button in game.buttons:
		if button.id!=id: continue
		var at:Vector2 = button.rect.get_center()
		if game.button_id(at)!=id: continue
		click(at)
		print(frame," click ",id," ",game.life.clock()," ",game.life.place," ",game.shift.order," ",game.shift.meet)
		return true
	return false

func steps() -> void:
	var l = game.life
	var first_work := true
	for id in ["wake_pair","wash","breakfast","share_meal","out","leave_pair","guide","lift",
		"work","pair_switch","pair_order","pair_pick","pair_drop","pair_meet","pair_switch",
		"meeting","lunch","work","director","team","work","leave","guide","sleep","next"]:
		var ok := false
		for i in 390:
			if select(id):
				ok = true
				break
			await wait_for(.01,"")
		if not ok:
			print("Targets ",game.buttons.map(func(b): return b.id))
			check(false,"missing "+id)
			await wait_for(.2,"failed")
			return
		await wait_for(.36,"")
		match id:
			"lift":
				while l.place=="lobby" and game.timer>0: await wait_for(.01,"")
				if video:
					frame = 0
					pressed_at = -1.
					movie = true
				await wait_for(1.25,"office")
			"work":
				if first_work:
					for i in 180:
						if game.animation=="work": break
						await wait_for(.01,"")
					await wait_for(1.02,"typing")
					check(game.animation=="work","switch during first task")
					first_work = false
			"pair_switch":
				if game.shift.brown: await wait_for(1.16,"order")
				else: await wait_for(.98,"resume")
			"pair_order": await wait_for(.97,"accepted")
			"pair_pick","pair_drop":
				for i in 212:
					if game.shift.target=="": break
					if i==43: await wait_for(.01,"walking" if id=="pair_pick" else "carrying")
					await wait_for(.01,"")
				await wait_for(1.16,"cafe" if id=="pair_pick" else "paid")
			"pair_meet": await wait_for(1.5,"booked")
			"leave":
				for i in 240:
					if l.place=="street": break
					await wait_for(.01,"")
				await wait_for(1.65,"reunion")
				check(game.shift.meet=="met" and l.flags.has("paid"),"both met after payday")
			"guide":
				if l.flags.has("off"):
					for i in 360:
						if l.place=="night": break
						await wait_for(.01,"")
					await wait_for(1.5,"home")
					check(game.shift.meet=="home","both home")
					movie = false
			"next":
				await wait_for(.7,"tomorrow")
				check(l.day==2 and game.shift.money==18 and l.coins==150,"independent balances across days")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	out = args[0]
	video = "movie" in args
	DirAccess.make_dir_recursive_absolute(out.path_join("clip/frames"))
	var layer := CanvasLayer.new()
	layer.layer = 150
	root.add_child(layer)
	overlay = Node2D.new()
	layer.add_child(overlay)
	overlay.draw.connect(ring)
	app = load("res://launcher.tscn").instantiate()
	root.add_child(app)
	await wait_for(.7,"")
	click(Vector2(416,527))
	var deadline := Time.get_ticks_msec()+15000
	while not app.morning and Time.get_ticks_msec()<deadline: await wait_for(.15,"")
	game = app.morning
	if not game:
		quit(1)
		return
	await wait_for(.5,"")
	await steps()
	click(Vector2(52,120))
	await process_frame
	await process_frame
	check(not app.morning and app.active==-1,"return to launcher")
	print("DAY PLAY failures=",failures)
	app.free()
	quit(1 if failures else 0)
