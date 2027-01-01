extends "res://tests/morning_worldtrip.gd"
const Toys = preload("res://scripts/morning/hobbies/collection.gd")

func enter(c) -> bool:
	key(c,KEY_P)
	check(c.phone.page=="home","phone at home")
	key(c,KEY_5)
	check(c.unbox!=null,"screening room")
	return c.unbox!=null

func run() -> void:
	folder = OS.get_temp_dir().path_join("am-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(folder)
	path = folder.path_join("pair.bin")
	var c = isolated()
	var args := OS.get_cmdline_user_args()
	if args.size()==2 and args[0]=="replay":
		for suffix in ["",".auto"]:
			c.slot.source = args[1].path_join("pair.bin"+suffix)
			check(c.slot.read_into(c),"read "+suffix)
			var d = Toys.read(c.life)
			check(d.opened>=1 and d.center>=0 and d.items!=0,"collection")
			check(d.gifts.max()==1 and d.pending==-1 and d.wish>=0,"gift")
		c.free()
		finish_boxes()
		return
	act(c,"wake_pair")
	tick(c,40)
	check(c.slot.write(c) and c.slot.read_into(c),"pre AM file")
	c.start_profiles()
	c.save_action("load")
	if not enter(c):
		print(c.life.place,c.phone.page,c.life.panel,c.can_pet(),c.slot.allowed(c,false))
		quit(1)
		return
	var l = c.life
	var cash:int = l.coins
	var other:int = c.shift.money
	var minutes:int = l.minutes
	key(c,KEY_K)
	check(not c.unbox and not l.souvenirs.has("studio"),"free browse")
	tick(c,30)
	if not enter(c):
		quit(1)
		return
	var s = c.unbox
	for k in [KEY_F,KEY_E,KEY_1,KEY_A,KEY_E,KEY_ENTER,KEY_ENTER]: key(c,k)
	var sealed:int = s.data.pending
	check(s.stage=="seal" and sealed>=0 and l.coins==cash,"free once")
	key(c,KEY_E)
	tick(c,20)
	check(s.progress>0 and s.progress<1,"hold")
	key(c,KEY_PAUSE)
	var p:float = s.progress
	tick(c,60)
	check(s.progress==p,"paused")
	key(c,KEY_PAUSE)
	key(c,KEY_K)
	c.free()
	c = isolated()
	c.start_profiles()
	c.save_action("load")
	if not enter(c):
		quit(1)
		return
	l = c.life
	s = c.unbox
	check(s.stage=="seal" and s.progress==0 and s.data.pending==sealed,"same box on restart")
	key(c,KEY_SPACE)
	tick(c,80)
	check(s.stage=="bag","seal")
	key(c,KEY_E)
	tick(c,104)
	check(s.stage=="prize" and s.data.owned[sealed]==1 and s.data.wish==0,"reveal")
	for k in [KEY_G,KEY_G,KEY_B]: key(c,k)
	check(s.data.gifts[sealed]==1 and s.data.items==1<<sealed,"present and display")
	for k in [KEY_ESCAPE,KEY_E,KEY_E]: key(c,k)
	l.coins = 3
	key(c,KEY_ENTER)
	check(s.stage=="confirm" and l.coins==3 and s.data.pending<0,"not enough")
	l.coins = cash
	var base:String = c.slot.path
	c.slot.path = folder.path_join("missing/bad.bin")
	key(c,KEY_ENTER)
	check(s.error and l.coins==cash and s.data.pending==-1,"rollback")
	c.slot.path = base
	s.tray[s.chosen] = sealed
	for k in [KEY_ENTER,KEY_ENTER]: key(c,k)
	check(s.data.pending==sealed and l.coins==cash-4,"paid once")
	key(c,KEY_K)
	c.free()
	c = isolated()
	c.start_profiles()
	c.save_action("load")
	if not enter(c):
		quit(1)
		return
	l = c.life
	s = c.unbox
	check(s.data.pending==sealed and l.coins==cash-4,"paid box persisted")
	for k in [KEY_X,KEY_X]: key(c,k)
	check(s.stage=="prize" and l.coins==cash-4 and s.data.owned[sealed]==2,"no double charge")
	check(c.shift.money==other and l.minutes==minutes,"other wallet and clock")
	for k in [KEY_T,KEY_ENTER,KEY_ENTER]: key(c,k)
	check(s.data.owned.count(1)==2 and s.data.owned[sealed]==1 and s.data.gifts[sealed]==1,"fair exchange")
	var readback = c.slot.read_file(c,c.slot.path+".auto")
	check(readback.data.game.souvenirs.studio==s.data,"exchange saved")
	s.data.owned[sealed] += 2
	s.focus = sealed
	for k in [KEY_T,KEY_Q,KEY_ENTER,KEY_L]: key(c,k)
	check(s.data.owned.min()==1 and not s.data.lit,"stage unlocked")
	key(c,KEY_K)
	tick(c,40)
	check(c.slot.write(c) and c.slot.read_into(c) and Toys.read(c.life).owned.min()==1,"manual")
	c.life.souvenirs.studio = {"pending":12,"owned":[-1,"x",0],"gifts":[1,5,7],"items":7}
	check(Toys.read(c.life)==Toys.EMPTY,"corrupt optional data")
	c.free()
	finish_boxes()

func finish_boxes() -> void:
	print("AM ",checks," checks, ",failures," failures")
	quit(int(failures!=0))
