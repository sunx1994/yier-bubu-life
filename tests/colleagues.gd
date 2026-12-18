extends SceneTree
## Add -- --shots in graphical mode for 1280×720 snapshots. No real player data is used.
const Life=preload("res://scripts/life.gd")
const Social=preload("res://scripts/colleagues.gd")
var game
var failures:=0
var capture:=false

func _initialize() -> void: run.call_deferred()

func check(ok:bool,why:String) -> void:
	if not ok:
		push_error(why)
		failures+=1

func snap(id:String) -> void:
	if not capture: return
	game.mouse=Vector2.ZERO
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	check(img.save_png("res://docs/friends-"+id+".png")==OK,id)

func click(p:Vector2) -> void:
	var event:=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	event.position=p
	game._input(event)

func key(k:Key) -> void:
	var event:=InputEventKey.new()
	event.keycode=k
	event.pressed=true
	game._input(event)

func advance(count:int) -> void:
	for i in count: game._process(1./24.)

func finish() -> void:
	for i in 320:
		if game.timer<=0 and game.room_dest.x<0: return
		advance(1)
	check(false,"interaction timed out")

func verify_rules() -> void:
	for job in 3:
		var leave:=Life.new()
		leave.job=job
		leave.day=4
		leave.place="office"
		leave.work=1
		check(Social.absent(leave,2*job+1) and not Social.allowed(leave,2*job+1,"topic"),"leave day")
		for index in [leave.help_dept()*2,leave.help_dept()*2+1,leave.partner_dept()*2,leave.partner_dept()*2+1]:
			check(not Social.absent(leave,index),"all tasks staffed")
	for i in 6:
		var a:=Life.new()
		a.place="office"
		a.flags.seat=i
		a.execute("smalltalk")
		a.execute("topic")
		check(Social.score(a,i)==5 and a.minutes==455,"one chat per person")
		a.new_day()
		a.place="office"
		a.flags.seat=i
		a.execute("topic")
		check(Social.score(a,i)==17 and a.minutes==470,"fresh conversation")
		a.flags.meeting=true
		a.work=1
		a.execute("invite")
		a.execute("lunch")
		check(a.minutes==515 and Social.score(a,i)==32,"shared lunch only once")
		a.new_day()
		a.place="office"
		a.flags.seat=i
		a.work=1
		a.flags.meeting=true
		a.needs[1]=10
		a.execute("invite")
		check(a.needs[1]==30,"friend brings food")
		a.new_day()
		a.place="lobby"
		a.needs[1]=32
		a.bonds[str(i)]=60
		a.execute("lift")
		check(a.needs[1]==42 and a.place=="office","close friend brings coffee")
	var b:=Life.new()
	b.place="office"
	b.work=1
	b.execute("assist")
	b.execute("assist")
	b.work=2
	b.flags.assignment="team"
	b.execute("team")
	b.execute("chat")
	check(Social.score(b,b.help_dept()*2+1)==12 and Social.score(b,b.partner_dept()*2)==10 and Social.score(b,0)==12,"task credit")

func run() -> void:
	verify_rules()
	capture="--shots" in OS.get_cmdline_user_args()
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	var l=game.life
	l.place="office"
	l.day=13
	l.minutes=687
	l.job=1
	l.rank=1
	l.coat=true
	l.hat=true
	l.scarf=true
	l.coins=1115
	l.work=1
	l.needs=[56,63,86,34,58]
	game.sync_camera()
	advance(25)
	await snap("floor")
	key(KEY_C)
	check(l.panel=="roster","keyboard roster")
	await snap("roster")
	if capture: click(Vector2(540,252))
	else: key(KEY_3)
	check(l.panel=="pal" and Social.who(l)==2,"pick a friend")
	await snap("profile")
	key(KEY_1)
	check(game.room_action=="topic","walk to desk first")
	game.walk_room(.1,Vector2.UP)
	check(l.bonds.is_empty() and game.room_action=="","cancel before chat")
	if capture:
		await snap("cancelled")
		click(game.hq.screen(Vector2(8.17,7.28))-Vector2(0,59))
	else: game.request("pal2")
	check(l.panel=="pal" and Social.who(l)==2,"click coworker")
	key(KEY_1)
	for i in 160:
		if game.pending=="topic": break
		advance(1)
	advance(14)
	await snap("talk")
	finish()
	check(Social.score(l,2)==12 and l.minutes==707,"hobby")
	game.request("pal2")
	key(KEY_1)
	check(l.panel=="pal","prevent duplicates")
	key(KEY_3)
	check(game.room_action=="meal_pair","bring coworker along")
	advance(26)
	await snap("walk")
	check(game.hq.meal_seat==2 and game.hq.meal_at>0,"walking partner")
	game.walk_room(.1,Vector2.LEFT)
	advance(50)
	check(game.hq.meal_seat<0 and not l.flags.has("lunch"),"interrupted invitation")
	game.request("pal2")
	key(KEY_3)
	for i in 180:
		if game.pending=="invite": break
		advance(1)
	advance(49)
	await snap("meal")
	check(game.hq.meal_at==game.hq.meal_path.get_baked_length(),"seated for meal")
	finish()
	check(l.flags.get("lunch_pal")==2 and l.minutes==752 and Social.score(l,2)==27,"friendship after meal")
	advance(130)
	check(game.hq.meal_seat==-1,"back at desk")
	key(KEY_C)
	await snap("friends")
	key(KEY_ESCAPE)
	game.request("meeting")
	finish()
	check(l.flags.has("meeting"),"back to normal shift")
	var path:="user://friend-test-%d.cfg"%Time.get_ticks_usec()
	check(l.store_game(path),"save temporary fixture")
	var reload:=Life.new()
	reload.load_game(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	reload.flags.next_job=2
	reload.new_day()
	check(reload.job==2 and Social.score(reload,2)==27 and not Social.talked(reload,2),"kept friends after changing jobs")
	l.day=16
	l.work=0
	l.flags.clear()
	l.minutes=530
	game.sync_camera()
	advance(109)
	await snap("rounds")
	advance(105)
	check(game.hq.round_time>=8.2,"manager returns")
	print("Coworker checks finished with ",failures," failures.")
	quit(1 if failures else 0)
