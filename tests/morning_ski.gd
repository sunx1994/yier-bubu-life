extends "res://tests/morning_worldtrip.gd"
const Run = preload("res://scripts/morning/ski/run.gd")

func recorded(source:String) -> void:
	var c = isolated()
	for suffix in ["",".auto"]:
		c.slot.source = source.path_join("pair.bin"+suffix)
		var ok:bool = c.slot.read_into(c)
		check(ok,"read "+suffix)
		if not ok: continue
		var rec = Run.new(c.life).records
		check(c.life.place=="street" and c.life.coins==42 and c.life.minutes==580,"roundtrip")
		check(rec.met==[6,6,6,6] and rec.helped==1,"friends and cones")
		check(rec.best[5]>0 and rec.best[4]==0,"Bubu record")
		var page = Run.Journal.clean(c.life).days.get(6,{})
		check(page.has("worldtrip") and page.get("ski",[]).slice(0,2)==[2,1],"both diary entries")
	c.album = source.path_join("photos")
	c.memories.browse(c.album)
	check(c.memories.names.size()==1 and c.memories.picture!=null,"ski album")
	c.free()

func follow_forest(c) -> void:
	var sim = Run.new(c.life)
	sim.wax = true
	sim.select_course(1)
	sim.lead = 1
	sim.begin()
	sim.held[KEY_W] = true
	sim.held[KEY_SHIFT] = true
	var pilot = sim.riders[1]
	var partner = sim.riders[0]
	var gap := 0.
	for j in 240:
		var err:float = sim.center(pilot.d+pilot.speed*.32)-1.1-pilot.x-pilot.vx*.285
		sim.held.erase(KEY_A)
		sim.held.erase(KEY_D)
		if absf(err)>.15: sim.held[KEY_D if err>0. else KEY_A] = true
		sim.tick(c,1./24.)
		gap = maxf(gap,absf(pilot.d-partner.d))
		if pilot.d>100.: break
	check(partner.d>90. and partner.falls==0 and gap<7.,"avoid first forest rock together")

func run() -> void:
	folder = OS.get_temp_dir().path_join("ski-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	var args = OS.get_cmdline_user_args()
	if args.size()==2 and args[0]=="replay":
		recorded(args[1])
		print("SKI REPLAY ",checks," checks, ",failures," failures.")
		quit(int(failures>0))
		return
	var c = saturday_pair()
	tick(c,30)
	check(c.slot.write(c) and c.slot.read_into(c) and not c.life.souvenirs.has("ski"),"pre-AK pair save")
	follow_forest(c)
	var meters := []
	for hz in [24,60,120]:
		var sim = Run.new(c.life)
		sim.begin()
		sim.held[KEY_W] = true
		for frame in 5*hz: sim.tick(c,1./hz)
		meters.append(sim.riders[0].d)
	check(meters.max()-meters.min()<.001,"fixed step at 24/60/120 Hz")
	c.start_profiles()
	c.save_action("load")
	check(c.can_depart(),"continue from welcome")
	key(c,KEY_R)
	check(not c.ski,"street R ignored")
	enter_map(c)
	key(c,KEY_R)
	check(not c.ski,"no free admission")
	key(c,KEY_E)
	key(c,KEY_R)
	check(not c.ski,"no entry during lift")
	tick(c,330)
	key(c,KEY_R)
	check(c.ski!=null,"enter from an old save without ski data")
	if not c.ski:
		quit(1)
		return
	var s = c.ski
	var before := take(c)
	for i in 4: key(c,KEY_N)
	check(s.guide and s.race and s.wax and s.quest and s.records.met==[6,6,6,6],"snow friends")
	key(c,KEY_R)
	key(c,KEY_E)
	key(c,KEY_W)
	tick(c,180)
	var r = s.riders[0]
	check(r.speed>6.,"push")
	key(c,KEY_SPACE)
	tick(c,9)
	check(r.air and r.y>s.height(r.d),"lift")
	key(c,KEY_PAUSE)
	var d:float = r.d
	tick(c,143)
	check(r.d==d and s.held.is_empty(),"pause")
	key(c,KEY_PAUSE)
	tick(c,84)
	check(not r.air,"land")
	key(c,KEY_S)
	tick(c,88)
	check(r.speed<.2,"brake")
	s.stop_keys()
	key(c,KEY_TAB)
	check(s.lead==1,"free swap")
	key(c,KEY_D)
	key(c,KEY_W)
	tick(c,190)
	check(s.riders[1].falls>0,"boundary")
	s.stop_keys()
	tick(c,60)
	check(s.riders[1].down<=0.,"recover")
	key(c,KEY_K)
	check(s.mode=="lobby" and s.records.best.max()==0,"quit mid-run")
	for i in 3:
		key(c,KEY_1+i)
		if i==2: key(c,KEY_R)
		key(c,KEY_E)
		key(c,KEY_W)
		key(c,KEY_SHIFT)
		if s.race:
			key(c,KEY_TAB)
			check(s.lead==1,"no swapping in a race")
		for j in 3600:
			if s.mode=="result": break
			tick(c,1)
		r = s.riders[s.lead]
		print("TRACK ",i," time ",r.time," falls ",r.falls," gates ",r.gates," jumps ",r.launches," rank ",s.rank)
		check(s.mode=="result" and r.time>0.,"finish "+str(i))
		check(r.launches==s.ramps.size(),"ramp count")
		if i==2: check(s.records.best[5]>0 and s.records.best[4]==0,"personal best")
		key(c,KEY_K)
	var stats:Dictionary = s.records.duplicate(true)
	var podium := [2,1,s.rank]
	check(Run.Journal.clean(c.life).days.get(6,{}).get("ski")==podium,"finish in diary")
	key(c,KEY_K)
	check(not c.ski and c.atlas.mode=="visit" and not c.atlas.complete,"return summit")
	check(take(c)==before and c.life.coins==42 and c.life.minutes==580,"same return ticket")
	key(c,KEY_E)
	check(c.atlas.count()==1,"summit flag still available")
	key(c,KEY_K)
	tick(c,30)
	key(c,KEY_2)
	key(c,KEY_E)
	tick(c,199)
	key(c,KEY_R)
	check(not c.ski and c.atlas.mode=="visit","springs remain separate")
	key(c,KEY_K)
	key(c,KEY_K)
	c.free()
	c = isolated()
	c.start_profiles()
	c.save_action("load")
	check(c.life.place=="street" and c.life.souvenirs.get("ski")==stats,"restore from safe landing")
	check(Run.Journal.clean(c.life).days.get(6,{}).get("ski")==podium,"saved race diary")
	var retry = Run.new(c.life)
	retry.select_course(2)
	retry.race = true
	retry.begin()
	retry.riders[0].time = 25.
	retry.finish(c)
	retry.begin()
	retry.riders[0].time = 31.
	retry.riders[2].time = 30.
	retry.finish(c)
	check(retry.records.best[4]==25000 and retry.records.best[5]==stats.best[5],"independent best, slower retry")
	check(retry.rank==2 and retry.records.wins[2]==stats.wins[2]+1,"only first place counts")
	check(c.life.coins==36 and c.life.souvenirs.worldtrip.stamps[0]==6,"original passes")
	c.life.souvenirs.ski = {"met":7,"best":[-1,1,0,0,0,"bad"],"wins":[]}
	var safe = Run.new(c.life)
	check(safe.records.best==[0,1,0,0,0,0] and safe.records.wins==[0,0,0],"optional records")
	c.free()
	print("SKI ",checks," checks, ",failures," failures.")
	quit(int(failures>0))
