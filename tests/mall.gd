extends "res://tests/cafe.gd"
## Click-through weekend visit. --shots uses game hit targets at 1280x720.
## Add --capture for JPEG frames and the same sound timeline as the game.
func snap(label:String) -> void:
	if not shots: return
	game.queue_redraw()
	game.mouse=Vector2.ZERO
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://docs/mall-"+label+".png")==OK,label)

func finish() -> void:
	for j in 1200:
		if game.room_dest.x<0 and not game.has_route and game.timer<=0 and game.mall.waiting=="" and not game.store.waiting: return
		await tick(1)
	check(false,"stuck "+str(game.room_pos)+" -> "+str(game.room_action)+" "+game.mall.waiting)

func until(action:String) -> void:
	for j in 330:
		if game.animation==action: return
		await tick(1)
	check(false,"missing "+action)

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
	l.day=5
	l.new_day()
	l.place="street"
	l.coins=143
	l.position=game.City.GATES[5]
	l.minutes=600
	l.flags.arrived_at=5
	l.bonds["2"]=42
	l.hat=true
	l.needs=[75,95,87,67,73]
	for i in 5: game.displayed[i]=l.needs[i]
	game.sync_camera()
	await process_frame
	var m=game.mall
	await tick(13)
	await click("atlas")
	await tick(25)
	await snap("map")
	await click("pin_mall")
	check(l.panel=="outing","no invitation")
	await tick(24)
	await snap("invite")
	await click("invite_2")
	await tick(49)
	await snap("plaza")
	await finish()
	check(l.place=="mall" and m.level==1 and l.flags.get("partner")==2,"entry")
	await tick(25)
	await snap("atrium")
	await click("directory")
	await tick(36)
	await snap("directory")
	await click("mall_close")
	await visit("service")
	check(m.stamps(l)==1,"service stamp")
	await click("es_up")
	await until("mall_ride")
	await tick(18)
	await snap("escalator")
	await finish()
	check(m.level==2,"2F")
	await tick(21)
	await snap("books")
	await visit("crane")
	check(l.panel=="claw","missing claw")
	await tick(11)
	await click("claw_drop")
	await tick(46)
	await snap("claw")
	await tick(53)
	await snap("prize")
	check(m.machine.result==1 and l.souvenirs.has("蜂蜜小熊") and m.stamps(l)==2,"missing bear")
	await tick(9)
	await click("claw_close")
	await visit("mall_lift")
	await tick(22)
	await snap("buttons")
	await click("level3")
	await until("mall_ride")
	await tick(50)
	await snap("lift")
	await finish()
	check(m.level==3,"3F")
	await tick(21)
	await snap("dining")
	await visit("visit_restaurant")
	check(l.place=="store" and game.store.kind=="restaurant","restaurant")
	await tick(43)
	await snap("restaurant")
	await visit("shop_exit")
	check(l.place=="mall" and m.level==3 and game.room_pos==m.DOORS[1],"shop return")
	await visit("photo")
	check(l.panel=="postcard" and m.stamps(l)==3 and l.bonds["2"]==50,"postcard")
	await tick(44)
	await snap("photo")
	await click("mall_close")
	await click("directory")
	await tick(30)
	await snap("stamps")
	await visit("level1")
	check(m.level==1,"1F")
	await visit("service")
	check(l.flags.has("mall_bonus") and l.coins==173,"prize")
	await tick(26)
	await snap("bonus")
	await visit("mall_exit")
	check(l.place=="street" and not l.flags.has("mall_floor"),"return")
	await tick(30)
	await snap("outside")
	print("Frames: ",frame)
	if film: check(game.finish_audio()==OK,"audio")
	print("Weekend mall visit: ",failures," failures.")
	quit(1 if failures else 0)
