extends "res://tests/morning_worldtrip.gd"
const Session = preload("res://scripts/morning/clawmachine/session.gd")

func run() -> void:
	folder = OS.get_temp_dir().path_join("claw-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	var c = isolated()
	var args := OS.get_cmdline_user_args()
	if args.size()==2 and args[0]=="replay":
		c.slot.source = args[1].path_join("pair.bin.auto")
		check(c.slot.read_into(c),"restart")
		var d = Session.read(c.life)
		check(d.last==1 and d.gift and d.photo!="" and d.hang==1,"gift and photo")
		check(FileAccess.file_exists(args[1].path_join("photos").path_join(d.photo)),"photo file")
		c.album = args[1].path_join("photos")
		c.memories.browse(c.album)
		check(c.memories.current()==d.photo and c.memories.picture!=null,"album load")
		check(c.memories.location(d.photo)=="松果精品娃娃机","caption")
		var row = Session.Diary.clean(c.life).days.get(d.day,{}).get("claw",[])
		check(row==[1,1,1,d.photo],"diary photo "+str(row))
		check(c.life.place=="night" and c.life.panel=="","home landing")
		finish_claw(c)
		return
	for fps in [24,60,120]:
		for i in 3:
			var r = Session.Rig.new()
			r.rail = r.START[i]
			r.drop()
			for step in 6*fps: r.advance(1./fps,Vector2.ZERO)
			check(r.received==i and r.phase=="won","centred %d at %d"%[i,fps])
	var bumped = Session.Rig.new()
	bumped.rail = bumped.START[1]+Vector2(.63,0.)
	var origin:Vector3 = bumped.pos[1]
	bumped.drop()
	for step in 310: bumped.advance(1./60.,Vector2.ZERO)
	check(bumped.pos[1].distance_to(origin)>.04 and bumped.received<0,"prong pushes missed toy")
	var miss = Session.Rig.new()
	miss.rail = miss.START[1]+Vector2(.19,0)
	miss.drop()
	for step in 420: miss.advance(1./60.,Vector2.ZERO)
	check(miss.slip>=1. and miss.received==1,"momentum carries slipped toy into exit")
	miss = Session.Rig.new()
	miss.rail = miss.START[1]+Vector2(.28,0)
	miss.drop()
	for step in 420: miss.advance(1./60.,Vector2.ZERO)
	check(miss.lifted and miss.received<0 and miss.phase=="aim","offset slips")
	check(c.slot.write(c) and c.slot.read_into(c) and not c.life.souvenirs.has("pendants"),"pre AM2 slot")
	c.start_profiles()
	c.save_action("load")
	for id in ["sat_start","wash","out","leave_pair","sat_go","service","es_up"]:
		act(c,id)
		if id=="sat_go": tick(c,1000)
		if id=="service": check(not c.can_grab(),"wrong floor")
	tick(c,60)
	var l = c.life
	var before := [l.coins,l.minutes,c.shift.money,c.bubu_first()]
	l.souvenirs.studio = {"wish":1}
	key(c,KEY_F)
	var s = c.pendant
	check(s!=null,"entry "+str([l.place,l.panel,c.mall.level,c.note]))
	if s:
		check(s.target==1,"wish")
		key(c,KEY_D)
		key(c,KEY_PAUSE)
		tick(c,60)
		check(c.paused and s.keys.is_empty() and s.rig.attempts==0,"pause clears input")
		key(c,KEY_E)
		check(not c.paused and s.rig.attempts==0,"resume without drop")
		key(c,KEY_E)
		tick(c,310)
		check(s.rig.phase=="aim" and not l.souvenirs.has("pendants"),"miss")
		key(c,KEY_TAB)
		key(c,KEY_V)
		check(s.side and s.player!=int(before[3]),"switch")
		key(c,KEY_S)
		tick(c,43)
		var release := InputEventKey.new()
		release.keycode = KEY_S
		release.pressed = false
		c._input(release)
		check(s.direction()==Vector2.ZERO,"release")
		tick(c,65)
		key(c,KEY_E)
		tick(c,400)
		check(s.mode=="prize" and s.show==1 and s.saved,"prize "+str([s.rig.axis(),s.mode,s.saved]))
		c.slot.path = folder.path_join("missing/save")
		key(c,KEY_G)
		check(not s.saved and not c.slot.read_file(c,path+".auto").data.game.souvenirs.pendants.gift,"failed write preserves last receipt")
		c.slot.path = path
		key(c,KEY_F)
		check(s.saved and not c.profiles.failed,"save retry")
		key(c,KEY_G)
		check(s.data.given==[0,1,0] and s.data.count==[0,1,0] and s.saved,"gift once")
		var file = c.slot.read_file(c,path+".auto")
		check(file.has("data") and file.data.game.souvenirs.pendants==s.data,"autosave")
		var recovered = isolated()
		recovered.slot.source = path+".auto"
		check(recovered.slot.read_into(recovered) and recovered.life.place=="street" and recovered.on_date(),"safe exit landing")
		check(Session.read(recovered.life)==s.data and not recovered.life.flags.has("seal2"),"receipt survives restart")
		recovered.free()
		key(c,KEY_K)
		tick(c,15)
		key(c,KEY_F)
		check(c.pendant!=null and c.pendant.mode=="prize","same day")
		key(c,KEY_R)
		if c.pendant:
			c.pendant.rig.rail = Vector2(0,.7)
			key(c,KEY_E)
			tick(c,390)
			check(c.pendant.practice and c.pendant.rig.received==1 and Session.read(l).count==[0,1,0],"practice")
		key(c,KEY_K)
		check(before==[l.coins,l.minutes,c.shift.money,c.bubu_first()] and not l.flags.has("seal2"),"date unchanged")
		check(l.souvenirs.studio=={"wish":1},"blind boxes intact")
		l.souvenirs.studio.owned = [0,1,0]
		var shelf = Session.new(c,true)
		check(shelf.paired==[false,true,false] and shelf.advice().contains("配成一对"),"matched pair")
		l.day += 1
		var later = Session.new(c)
		check(later.mode=="play" and later.data.count==[0,1,0],"next day unlocks")
	l.souvenirs.pendants={"count":[-1,1,"x"],"given":[1,4,9],"hang":0}
	check(Session.read(l).given==[0,1,0] and Session.read(l).hang==-1,"malformed")
	finish_claw(c)

func finish_claw(c) -> void:
	c.free()
	print("AM2 ",checks," checks, ",failures," failures")
	quit(int(failures!=0))
