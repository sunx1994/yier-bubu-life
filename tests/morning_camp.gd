extends "res://tests/morning_motor.gd"

func leg_to(c,code:Key,target:String) -> void:
	key(c,code)
	tick(c,106)
	key(c,KEY_G)
	tick(c,1620)
	check(c.motoring.parked(),"parked before "+target)
	key(c,KEY_E)
	tick(c,90)
	check(c.motoring.mode==target,"arrival "+target)

func stay(sunday:bool) -> void:
	path = folder.path_join("sun.bin" if sunday else "sat.bin")
	var c = sunday_pair() if sunday else saturday_pair()
	var l = c.life
	var d:int = l.day
	l.coins = 90
	l.lease = true
	key(c,KEY_J)
	key(c,KEY_E)
	key(c,KEY_E)
	if not c.motoring: check(false,"car shop"); c.free(); return
	leg_to(c,KEY_E,"lake")
	check(l.coins==48 and l.souvenirs.motor.trips==1,"one lake fare")
	var time:int = l.minutes
	l.minutes = 1141
	key(c,KEY_T)
	check(c.motoring.mode=="lake","too late to camp")
	l.minutes = time
	leg_to(c,KEY_T,"camp")
	var n = c.motoring.camp
	if not n: c.free(); return
	check(n.phase=="pitch" and l.minutes==990,"camp")
	key(c,KEY_E)
	key(c,KEY_E)
	check(not c.slot.allowed(c,false),"no save while raising")
	tick(c,220)
	check(n.phase=="peg","tent up")
	key(c,KEY_E)
	tick(c,210)
	key(c,KEY_2)
	key(c,KEY_E)
	check(not n.corn and n.phase=="cook","pepper skewers")
	for i in 2:
		tick(c,45)
		key(c,KEY_E)
	check(n.score==2 and n.phase=="share","two sides")
	tick(c,301)
	check(n.phase=="fire" and c.slot.allowed(c,false),"fire")
	key(c,KEY_E)
	tick(c,75)
	key(c,KEY_1)
	tick(c,128)
	key(c,KEY_F2)
	check(c.slot.last_ok and c.slot.snapshot(c).v==4,"camp stars saved")
	var saved:Dictionary = c.slot.snapshot(c)
	saved.camp.day += 1
	check(c.slot.decode(c,saved).is_empty(),"invalid date")
	c.free()
	c = isolated()
	c.start_profiles()
	key(c,KEY_E)
	if not c.motoring: check(false,"camp restore"); c.free(); return
	l = c.life
	n = c.motoring.camp
	check(n.wish==0 and n.phase=="stars" and l.day==d,"wish restore")
	key(c,KEY_E)
	tick(c,60)
	key(c,KEY_PAUSE)
	tick(c,440)
	check(l.day==d and n.phase=="sleep" and not c.slot.allowed(c,false),"paused midnight")
	key(c,KEY_ESCAPE)
	tick(c,800)
	check(n.phase=="dawn" and l.day==d+1 and l.coins==40 and l.minutes==360,"rent exactly once")
	check(c.Journal.book(l).days[d].has("camp") and c.Journal.book(l).days[d+1].has("camp"),"two memories")
	c.free()
	c = isolated()
	c.start_profiles()
	key(c,KEY_E)
	check(c.motoring!=null and c.life.day==d+1 and c.life.coins==40,"dawn autosave")
	if sunday:
		key(c,KEY_K)
		check(c.motoring.asking and not c.slot.allowed(c,false),"confirming shortcut blocks save")
	key(c,KEY_E)
	tick(c,200)
	check(not c.motoring and c.life.panel=="" and c.life.coins==40,"return with car")
	if sunday: check(c.life.place=="home" and c.life.minutes==410 and not c.life.weekend(),"Monday morning")
	else: check(c.on_date() and c.life.minutes==405,"Sunday outing")
	c.free()

func replay_camp(where:String) -> void:
	# Copy the recorded checkpoint before starting autosaves, even on replay.
	var src := where.path_join("pair.bin")
	path = folder.path_join("copy.bin")
	check(DirAccess.copy_absolute(src,path)==OK,"copy star checkpoint")
	var c = isolated()
	c.album = where.path_join("photos")
	c.start_profiles()
	key(c,KEY_E)
	tick(c,8)
	if not c.motoring:
		check(false,"restore stars")
		c.free()
		return
	var n = c.motoring.camp
	check(n.phase=="stars" and not n.corn and n.wish==1 and n.score==2,"recorded choices")
	check(c.life.day==6 and c.life.coins==8 and c.shift.money==0 and c.life.souvenirs.motor.trips==1,"recorded balances")
	check(c.Pages.picture(c,"camp",c.Journal.clean(c.life).days[6].camp)!=null,"camp photo in diary")
	if DisplayServer.get_name()!="headless":
		check(c.motor_view and c.motor_view.site and c.motor_view.site.flame.visible,"live 3D restored")
	key(c,KEY_F3)
	check(c.motoring.camp.phase=="stars","in-place F3")
	key(c,KEY_E)
	tick(c,800)
	check(c.life.day==7 and c.life.coins==8,"replay to sunrise")
	key(c,KEY_E)
	tick(c,20)
	check(c.on_date() and c.life.minutes==405 and not c.motoring,"Sunday date after cold boot")
	c.request("phone")
	c.request("phone_album")
	tick(c,3)
	check(c.memories.picture!=null and c.memories.current().begins_with("camp-"),"album after restart")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("camp-%d"%Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(folder)
	var args := OS.get_cmdline_user_args()
	if args.size()==2 and args[0]=="replay":
		replay_camp(args[1])
	else:
		stay(false)
		stay(true)
	print("CAMP ",checks," checks, ",failures," failures")
	quit(int(failures>0))
