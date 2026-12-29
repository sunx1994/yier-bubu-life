extends "res://tests/morning_night.gd"
## Player commands only on the main route. The other branches use isolated trials.
func venue(c,id:String,goal:String,floor_no:=0) -> bool:
	c.request(id)
	tick(c,1450 if id in ["sat_go","sat_home"] else 625)
	var ok:bool = c.life.place==goal and (floor_no==0 or c.mall.level==floor_no)
	check(ok and c.mall.waiting=="","%s -> %s"%[id,str([c.life.place,c.life.panel,c.mall.level,c.life.position,c.room_pos,c.store.pal.feet,c.mall.waiting,c.note])])
	return ok and c.mall.waiting==""

func try_claw(c,miss:bool) -> void:
	for i in 330:
		if absf(c.mall.machine.x-(515. if miss else 706.))<4.: break
		tick(c,1)
	c.request("claw_drop")
	key(c,KEY_TAB)
	tick(c,240)

func date_day(c) -> void:
	var l = c.life
	act(c,"sat_start")
	check(l.day==6 and l.weekend() and c.breakfast.active,"opt-in Saturday")
	act(c,"wash")
	act(c,"out")
	act(c,"leave_pair")
	check(c.on_date() and not c.shift.active and not c.offer_ride() and not l.flags.has("partner"),"weekend pair")
	check(c.traffic.trailing_feet.is_finite(),"cars yield for both bears")
	if not venue(c,"sat_go","mall",1): return
	var coins:int = l.coins
	venue(c,"service","mall",1)
	check(l.flags.has("seal1"),"first stamp")
	if not venue(c,"es_up","mall",2): return
	key(c,KEY_TAB)
	check(c.bubu_first() and c.mall.can_stand(c.room_pos),"switch in mall")
	key(c,KEY_TAB)
	check(not c.bubu_first(),"switch back")
	venue(c,"crane","mall",2)
	check(l.panel=="claw","opened machine")
	var t:int = l.minutes
	try_claw(c,true)
	check(not c.bubu_first() and c.mall.machine.result<0 and l.minutes==t and not l.flags.has("mall_toy"),"no charge or transfer for miss")
	key(c,KEY_TAB)
	check(c.bubu_first() and c.mall.machine.result==0,"swap and retry")
	try_claw(c,false)
	check(c.bubu_first() and c.mall.machine.result==1 and l.flags.has("seal2") and l.minutes==t+15,"one win after retry")
	c.request("sat_give")
	c.request("sat_keep")
	key(c,KEY_ESCAPE)
	tick(c,270)
	check(l.panel=="" and l.flags.get("date_toy")=="薄荷猫","gift ends")
	if not l.flags.has("date_toy"): return
	check(l.souvenirs.pair_owners["薄荷猫"]=={"owner":"一二","giver":"布布","day":6},"giver and recipient")
	venue(c,"crane","mall",2)
	check(l.panel=="toys" and l.minutes==t+15,"one toy per day")
	c.request("mall_close")
	if not venue(c,"es_up","mall",3): return
	t = l.minutes
	venue(c,"photo","mall",3)
	check(l.panel=="postcard" and l.souvenirs.photo.get("bubu",false) and l.souvenirs.photo.toy=="薄荷猫" and l.minutes==t+10,"joint postcard")
	c.request("mall_close")
	venue(c,"photo","mall",3)
	check(c.mall.stamps(l)==3 and l.minutes==t+10,"retake cannot duplicate reward")
	c.request("mall_close")
	c.request("directory")
	if not venue(c,"level1","mall",1): return
	venue(c,"service","mall",1)
	check(l.coins==coins+30 and c.shift.money==0,"original bonus, Bubu wallet untouched")
	venue(c,"service","mall",1)
	check(l.coins==coins+30,"pay only once")
	c.request("mall_close")
	venue(c,"mall_exit","street")
	check(c.on_date(),"leave as a pair")
	if not venue(c,"sat_home","night"): return
	check(c.breakfast.dining(c) and not c.on_date() and not c.shift.active,"weekend dinner")
	key(c,KEY_F2)
	check(c.slot.exists(),"independent home checkpoint")
	var restored = trial()
	key(restored,KEY_F3)
	check(restored.life.souvenirs==l.souvenirs and restored.life.place=="night","restore gift and photo")
	act(restored,"dinner")
	act(restored,"share_meal")
	check(restored.life.flags.has("dinner"),"date followed by dinner")
	act(restored,"night_bed")
	check(restored.phase==restored.Phase.BEDSIDE,"shared goodnight after date")
	act(restored,"night_tuck")
	act(restored,"next")
	act(restored,"wake_pair")
	check(restored.life.place=="home" and restored.life.day==7 and restored.life.souvenirs.get("display_toy")=="薄荷猫","toy kept after sleeping and waking together")
	restored.free()
	act(c,"sleep")
	act(c,"next")
	check(l.day==7 and not l.flags.has("bubu_date") and l.souvenirs.has("pair_owners"),"next morning clears daily state but keeps gift")

func alternate_route(keep:bool) -> void:
	var c = trial()
	var l = c.life
	# FIXTURE: start on the calendar weekend, no shortcut or work shift.
	l.day = 6
	for id in ["wake_pair","wash","out","leave_pair"]: act(c,id)
	check(c.on_date(),"normal Saturday")
	var coins:int = l.coins
	c.request("metro")
	tick(c,380)
	check(l.panel=="metro","station reached")
	c.request("rail5")
	tick(c,400)
	check(l.coins==coins-c.city.FARE and c.on_date() and l.position.distance_to(c.store.pal.feet)<170.,"one original fare, arrive together")
	if not venue(c,"mall","mall",1):
		c.free()
		return
	venue(c,"visit_flower","store")
	check(c.on_date() and c.store.can_stand(c.store.pal.feet),"store kept both characters")
	venue(c,"shop_exit","mall",1)
	c.request("directory")
	venue(c,"level2","mall",2)
	venue(c,"crane","mall",2)
	key(c,KEY_ESCAPE)
	check(l.panel=="" and not l.flags.has("mall_toy"),"exit before drop")
	venue(c,"crane","mall",2)
	try_claw(c,false)
	check(c.mall.machine.result==1 and not c.bubu_first(),"Yier caught toy")
	if c.mall.machine.result==1:
		key(c,KEY_TAB)
		if keep: key(c,KEY_E)
		else: c.request("sat_give")
		c.request("sat_swap")
		c.request("sat_give")
		tick(c,255)
		var entry = l.souvenirs.pair_owners["薄荷猫"]
		check(entry.giver=="一二" and entry.owner==("一二" if keep else "布布"),"keep or reverse gift with repeated input")
		check(l.souvenirs.display_toy=="薄荷猫" and not c.bubu_first(),"display toy and held driver")
		venue(c,"es_down","mall",1)
		venue(c,"mall_exit","street")
	c.free()

func mixed_album() -> void:
	# FIXTURE: mixed locations, stale file, no production album or save.
	var c = trial()
	c.album = folder
	var name := "mall-2026-04-02T08-57-00-24-d6-m537.png"
	var photo := Image.create(1280,720,false,Image.FORMAT_RGB8)
	for file in [OLD,name,NEW]:
		check(photo.save_png(folder.path_join(file))==OK,"FIXTURE "+file)
	var book = c.memories
	book.browse(folder)
	check(book.current()==name and book.caption()=="第 6 天    08:57","mixed locations ordered by capture, no filename prefix bias")
	check(not book._valid("mall-../bad.png") and not book._valid("mall-..\\bad.png"),"reject relative paths")
	book.apply("album_star")
	book.apply("album_frame")
	var reread = c.Album.new()
	reread.browse(folder,true)
	check(reread.print_image!=null and reread.current()==name and name in reread.stars,"restore favorite and pinned photo")
	reread.turn(1)
	check(reread.current()==NEW,"next river picture retained")
	c.life.souvenirs.photo = {"bubu":true,"file":name}
	c.mall.show_panel(c,"postcard")
	check(c.mall.printout!=null and c.mall.print_name==name,"restored photo in mall directory")
	c.life.souvenirs.photo.file = "mall-missing.png"
	c.mall.show_panel(c,"postcard")
	check(c.mall.printout==null,"missing file never shows previous image")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("saturday-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	mixed_album()
	alternate_route(false)
	alternate_route(true)
	var c = trial()
	date_day(c)
	c.free()
	var solo = trial()
	solo.life.day = 6
	for id in ["wake_pair","wash","out","leave_alone"]: act(solo,id)
	check(solo.life.place=="street" and not solo.on_date(),"solo weekend unchanged")
	solo.free()
	print("SATURDAY ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
