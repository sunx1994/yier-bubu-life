extends "res://tests/cafe.gd"
## Real clicks with --shots. --capture writes a 24 fps visit with audio.
## Add --tour to include a short montage of every other service afterwards.
func snap(label:String) -> void:
	if not shots: return
	game.queue_redraw()
	game.mouse=Vector2.ZERO
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://docs/diner-"+label+".png")==OK,label)

func start() -> void:
	film="--capture" in OS.get_cmdline_user_args()
	shots="--shots" in OS.get_cmdline_user_args()
	if film:
		DirAccess.make_dir_recursive_absolute("res://frames")
		FileAccess.open("res://frames/.gdignore",FileAccess.WRITE).close()
	game=load("res://main.tscn").instantiate()
	if film:
		game.audio.free()
		game.acting.key_sound.free()
		game.set_script(Recording)
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	var l=game.life
	l.place="street"
	l.position=Vector2(900,334)
	l.minutes=731
	l.coins=128
	l.day=5
	l.needs=[34,55,94,78,85]
	game.sync_camera()
	await process_frame
	game.request("shop0")
	var s=game.store
	var d=s.crowd.dining
	await tick(24)
	await snap("welcome")
	await visit("rack1")
	await tick(11)
	check(s.selected_id(l)=="curry","select")
	await click("cash")
	await tick(31)
	await snap("orders")
	await finish()
	check(l.panel=="take","confirm")
	await tick(16)
	await click("pick0")
	await tick(40)
	await snap("counter")
	await finish()
	check(l.coins==112 and l.flags.get("paid_restaurant")==1 and not l.flags.has("curry"),"paid once")
	await tick(12)
	await snap("floor")
	await click("seat")
	await tick(39)
	await snap("aisle")
	for i in 160:
		if game.animation=="table": break
		await tick(1)
	check(game.animation=="table","never sat")
	var captured:={}
	for i in 850:
		if game.animation!="table": break
		check(l.minutes==731 and l.coins==112 and not l.flags.has("curry"),"premature credit")
		var label:=""
		if d.chef==d.player_job:
			var t:float=d.chef.fraction()
			if t>.14 and t<.2: label="chop"
			if t>.638 and t<.66: label="wok"
			if t>.934: label="dish"
		elif d.tray==d.player_job:
			if d.phase=="pickup" and d.seconds>.36: label="pickup"
			if d.phase=="deliver" and d.travel>.61: label="tray"
			if d.phase=="present" and d.seconds>.61: label="serve"
		if label!="" and not captured.has(label):
			captured[label]=frame
			await snap(label)
		await tick(1)
	print("Kitchen beats ",captured)
	check(game.animation=="meal" and captured.size()==6 and d.served>=1,"missed a beat")
	await tick(20)
	await snap("eat")
	await finish()
	check(l.flags.has("curry") and not l.flags.has("paid_restaurant") and l.coins==112 and l.minutes==756,"one meal")
	await tick(22)
	await snap("after")
	print("Restaurant frames: ",frame)
	if "--tour" in OS.get_cmdline_user_args():
		for id in ["bakery","snackbar","flower","cloth","mart","books","record","gallery","cinema","cafe"]:
			await counter(id)
	print("Total frames: ",frame)
	if film: check(game.finish_audio()==OK,"capture sound")
	print("Diner test ended with ",failures," failures.")
	quit(1 if failures else 0)

func counter(kind:String) -> void:
	var s=game.store
	var l=game.life
	# Jump between the shops outside the recorded time. The animation itself
	# always runs on the same clock and input path as a normal customer.
	var capture:=film
	film=false
	var old_frame:=frame
	var old_time:float=game.elapsed
	game.stop_route()
	l.place="store"
	l.panel=""
	l.flags={"shop":kind}
	l.coins=112
	game.sync_camera()
	if kind!="cinema":
		var slot:=1 if kind in ["cafe","cloth","flower"] else 0
		await visit("rack"+str(slot))
		if l.panel in ["titles","art"]: await click("pick0")
	# Keep the free demonstration visible from its first frame.
	if kind in ["gallery","record"]:
		game.room_pos=s.spots.cash
		s.crowd.reset(s,l.day)
		await click("cash")
	else:
		await visit("cash")
		check(l.panel in ["take","tickets"],"missing "+kind)
		await click("pick0")
	film=capture
	frame=old_frame
	game.elapsed=old_time
	check(game.animation in ["pay","ticket","demo"],"animation of "+kind)
	var f:float={"books":.43,"record":.37,"flower":.54,"mart":.245,"snackbar":.368}.get(kind,.45)
	await tick(roundi(f*game.duration*24))
	await snap(kind)
	await finish()
	if kind in ["gallery","record"]: check(l.coins==112 and s.selection(l)>=0,"free demo")
	if kind=="cinema": check(l.flags.has("ticket"),"movie ticket")
	await tick(6)
	await snap(kind+"-room")
	print(kind," through ",frame)
