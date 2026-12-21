extends SceneTree
## godot --headless --path . --script tests/phone.gd
## Omit --headless to click the actual HUD, chat and calendar buttons.
## Add -- --shots to capture the phone pages in docs/.
const Life = preload("res://scripts/life.gd")
const Phone = preload("res://scripts/phone.gd")
var game
var failures := 0
var graphical := DisplayServer.get_name() != "headless"

func _initialize() -> void:
	run.call_deferred()

func check(ok:bool, why:String) -> void:
	if not ok:
		push_error(why)
		failures += 1

func shift(l, day:=5, points:=Life.Colleagues.FRIEND) -> void:
	l.day=day
	l.place="office"
	l.bonds[str(Phone.LIN_MO)]=points
	l.work=2
	l.flags.team=true
	l.minutes=990

func reload_save(l, legacy:=false):
	var path:="user://phone-test-%d.cfg" % Time.get_ticks_usec()
	check(l.store_game(path),"write private phone fixture")
	var cfg:=ConfigFile.new()
	check(cfg.load(path)==OK and not cfg.has_section_key("game","phone_preview"),"preview is transient")
	if legacy:
		cfg.erase_section_key("game","phone")
		check(cfg.save(path)==OK,"write pre-phone save")
	var restored:=Life.new()
	restored.load_game(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return restored

func rules() -> void:
	for args in [[false,5,60],[true,4,60],[true,5,Life.Colleagues.FRIEND-1]]:
		var other:=Life.new()
		other.phone_preview=args[0]
		shift(other,args[1],args[2])
		other.execute("work")
		check(other.phone.is_empty(),"preview, Friday and friendship required")
	var l:=Life.new()
	l.phone_preview=true
	shift(l)
	l.coat=true
	check(not Phone.deliver(l),"too soon before work ends")
	l.execute("work")
	check(l.minutes>1050 and Phone.unread(l) and l.phone.get("sent_minute")==l.minutes,"shift jumps past 17:30")
	var old=reload_save(l,true)
	check(old.phone.is_empty() and old.work==3 and old.coins==l.coins and old.coat and old.bonds==l.bonds,"legacy progress")
	old.phone_preview=true
	check(Phone.deliver(old) and not Phone.deliver(old),"catch up after loading a finished shift just once")
	l.execute("leave")
	l.change(0,50,[0,0,0,0,0])
	var again=reload_save(l)
	again.phone_preview=true
	check(not Phone.deliver(again) and again.phone==l.phone and Phone.unread(again),"no redelivery after travel and reload")
	Phone.read_message(again)
	check(Phone.reply(again,"decline") and not Phone.reply(again,"accept"),"decline once")
	var declined=reload_save(again)
	check(declined.phone.get("status")=="declined" and declined.phone.get("reply")=="decline" and not Phone.unread(declined),"decline persists")
	Phone.read_message(l)
	check(Phone.reply(l,"later"),"postpone")
	l.new_day()
	var pending=reload_save(l)
	check(pending.phone.get("reply")=="later" and Phone.can_reply(pending),"still pending on Saturday")
	for flag in ["partner","ticket","cinema","outing_done"]:
		pending.flags[flag]=1
		check(Phone.conflict(pending) and not Phone.reply(pending,"accept"),"conflict with "+flag)
		pending.flags.erase(flag)
	pending.minutes=14*60+1
	check(not Phone.can_reply(pending) and not Phone.reply(pending,"accept"),"expired invitation")

func key(code:Key) -> void:
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)

func click(p:Vector2) -> void:
	var e:=InputEventMouseButton.new()
	e.position=p
	e.global_position=p
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)

func choose(id:String, shortcut:Key) -> void:
	if not graphical:
		key(shortcut)
		return
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	for button in game.buttons:
		if button.id!=id: continue
		var p:Vector2=button.rect.get_center()
		if game.button_id(p)!=id: continue
		click(p)
		if id=="phone_accept": click(p)
		return
	check(false,"missing button "+id+" in "+game.life.place+" / "+game.phone.page)

func shot(label:String) -> void:
	if not graphical or "--shots" not in OS.get_cmdline_user_args(): return
	game.mouse = Vector2.ZERO
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_jpg("res://docs/phone-"+label+".jpg",.95)==OK,label)

func story() -> void:
	var l=game.life
	shift(l)
	game.sync_camera()
	key(KEY_C)
	key(KEY_P)
	check(l.panel=="roster" and game.phone.page=="","keep roster open")
	key(KEY_ESCAPE)
	game.room_pos=game.hq.spot("work",l)
	game.request("work")
	key(KEY_P)
	check(game.animation=="work" and game.phone.page=="" and l.phone.is_empty(),"no phone or delivery mid-shot")
	game._process(game.duration)
	check(game.phone.notice_time>0,"new message notification")
	await shot("notice")
	var before:Array=[l.coins,l.minutes,l.needs.duplicate(),l.bonds.duplicate(),l.flags.duplicate()]
	await choose("phone",KEY_P)
	check(game.phone.page=="home" and Phone.unread(l),"home does not mark as read")
	await shot("home")
	await choose("phone_chat",KEY_1)
	check(game.phone.page=="chat" and not Phone.unread(l),"chat clears badge")
	await shot("chat")
	key(KEY_3)
	check(l.phone.get("status")=="pending" and Phone.can_reply(l),"can reconsider")
	key(KEY_ESCAPE)
	key(KEY_2)
	key(KEY_ENTER)
	check(game.phone.page=="calendar","no event for pending reply")
	key(KEY_ESCAPE)
	key(KEY_1)
	await choose("phone_accept",KEY_1)
	check(l.phone.get("status")=="accepted" and not Phone.reply(l,"accept"),"single acceptance")
	await shot("accepted")
	check(before==[l.coins,l.minutes,l.needs,l.bonds,l.flags] and game.room_dest.x<0,"no booking, cost, reward or navigation")
	await choose("phone_calendar",KEY_ENTER)
	check(game.phone.page=="calendar","view the accepted plan from chat")
	key(KEY_ESCAPE)
	check(game.phone.page=="chat","back to the accepting chat")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	check(game.phone.page=="" and not game.paused and l.panel=="","resume office")
	l.execute("leave")
	l.execute("join2")
	l.execute("return")
	l.execute("sleep")
	l.execute("next")
	game.life=reload_save(l)
	l=game.life
	game.sync_camera()
	check(l.day==6 and l.job==2 and l.phone.get("contact")==4 and l.phone.get("sent_day")==5,"same Lin Mo after transfer")
	check(l.phone.get("day")==6 and l.phone.get("minute")==840 and l.phone.get("place")=="松果商场一楼" and l.phone.get("activity")=="看电影","Saturday event")
	check(l.phone.get("reply")=="accept" and l.phone.get("reply_day")==5 and not Phone.unread(l),"reply and read status survive")
	l.execute("wake")
	game.sync_camera()
	key(KEY_P)
	await choose("phone_calendar",KEY_2)
	await shot("calendar")
	await choose("phone_event",KEY_ENTER)
	check(game.phone.page=="chat" and not Phone.can_reply(l),"calendar returns to original chat")
	for expected in ["calendar","home",""]:
		key(KEY_ESCAPE)
		check(game.phone.page==expected and not game.paused,"back to "+expected)

func navigation() -> void:
	var l=game.life
	l.execute("out")
	game.sync_camera()
	game.route(1670,334,"")
	game._process(.1)
	var start:Vector2=l.position
	var goal:Vector2=game.destination
	var walker:float=game.traffic.walkers[0].x
	key(KEY_P)
	key(KEY_M)
	key(KEY_C)
	click(Vector2(143,387))
	game._process(.5)
	check(game.phone.page=="home" and l.panel=="" and game.has_route and game.destination==goal,"block map, outing and ground clicks")
	check(l.position==start and game.traffic.walkers[0].x==walker,"street paused")
	key(KEY_ESCAPE)
	game._process(.1)
	check(l.position!=start and game.destination==goal,"resume original route")
	game.stop_route()
	game.mall.enter(game)
	game._process(.3)
	var clock:float=game.mall.guests.clock
	await choose("phone",KEY_P)
	game._process(.5)
	check(game.phone.page=="home" and game.mall.guests.clock==clock,"mall customers paused")
	await choose("phone_close",KEY_ESCAPE)
	key(KEY_M)
	key(KEY_P)
	check(game.phone.page=="" and l.panel=="directory","mall directory keeps control")
	key(KEY_ESCAPE)
	for panel in ["tickets","take"]:
		l.flags.mall_floor=3
		game.store.enter_store(game,"cinema" if panel=="tickets" else "restaurant")
		game._process(.3)
		game.store.show_panel(game,panel)
		key(KEY_P)
		check(game.phone.page=="" and l.panel==panel,"blocked in "+panel)
		key(KEY_ESCAPE)
		game.store.leave(game)

func run() -> void:
	rules()
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	await process_frame
	await story()
	await navigation()
	print("Phone and calendar (",DisplayServer.get_name(),"): ",failures," failures.")
	quit(1 if failures else 0)
