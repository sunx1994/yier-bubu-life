extends "res://tests/morning_sunday.gd"
## Isolated trials. Keep the original schedule, production saves and photo album untouched.
const Box = preload("res://scripts/morning/lunch/box.gd")

func make_box(c,toast:bool,both:bool) -> void:
	var l = c.life
	var clock:int = l.minutes
	var cost:int = l.coins
	check(c.offer_bento(),"Monday kitchen available")
	c.request("bento_offer")
	key(c,KEY_TAB)
	key(c,KEY_P)
	key(c,KEY_F2)
	check(not c.lead_bubu and c.phone.page=="" and not c.slot.exists(),"menu isolated")
	key(c,KEY_2 if toast else KEY_1)
	key(c,KEY_2 if both else KEY_1)
	check(c.bento=="walking" and not l.flags.has("bento"),"approach before packing")
	tick(c,690)
	var b := Box.today(l)
	check(c.bento=="" and l.panel=="" and not b.is_empty(),"bag ready")
	if b.is_empty(): return
	check(b.dish==("toast" if toast else "egg") and b.together==both,"player's choice")
	check(l.minutes==clock+10 and l.coins==cost and not b.arrived,"one preparation and no debit")
	check(not l.flags.has("breakfast") and not l.flags.has("lunch"),"independent of breakfast and lunch")
	c.request("bento_offer")
	c.request("bento_solo")
	check(c.bento=="" and l.minutes==clock+10,"no second box")

func commute(c) -> bool:
	act(c,"out")
	if not reach(c,"leave_pair",func(): return c.life.place=="street"): return false
	if not reach(c,"guide",func(): return c.life.place=="lobby"): return false
	if not reach(c,"lift",func(): return c.life.place=="office"): return false
	check(Box.today(c.life).get("arrived",false) and not Box.today(c.life).get("read",true),"unread on arrival")
	return failures==0

func from_sunday() -> void:
	var c = invited()
	if not reach_table(c):
		c.free()
		return
	var l = c.life
	for id in ["sun_pick1","sun_treat","sun_chat"]: c.request(id)
	check(c.coffee.notice.contains("你的蛋糕"),"Yier ordered cake")
	act(c,"sun_share")
	check(c.coffee.notice.begins_with("布布："),"Bubu promises the next bite")
	act(c,"sun_leave")
	venue(c,"sat_home","night")
	for id in ["sleep","next","wake_pair","wash"]: act(c,id)
	check(l.day==8 and l.souvenirs.coffee_date.shared,"Sunday carried to Monday")
	make_box(c,true,false)
	if failures or not commute(c):
		c.free()
		return
	var b := Box.today(l)
	check(b.cake and Box.letter(b)[0].contains("蛋糕") and Box.letter(b)[1].contains("草莓"),"genuine thank-you note")
	var base := take(c)
	key(c,KEY_TAB)
	c.request("bento_message")
	check(c.shift.brown and c.phone.page=="" and not b.read,"Bubu cannot reply as Yier")
	key(c,KEY_TAB)
	key(c,KEY_P)
	key(c,KEY_4)
	check(c.phone.page=="bubu" and b.read,"phone inbox")
	key(c,KEY_2)
	key(c,KEY_1)
	key(c,KEY_ESCAPE)
	check(c.phone.page=="home" and b.reply==1,"one reply, back stack intact")
	key(c,KEY_1)
	check(c.phone.page=="chat","regular chat still present")
	key(c,KEY_P)
	check(c.phone.page=="" and l.phone==base[7] and l.minutes==base[2],"no coworker or clock changes")
	if not reach(c,"work",func(): return l.work==1) or not reach(c,"meeting",func(): return l.flags.has("meeting")):
		c.free()
		return
	var before := take(c)
	act(c,"lunch")
	check(c.bento=="closed" and l.panel=="bento","pantry opens closed box")
	key(c,KEY_E)
	key(c,KEY_C)
	key(c,KEY_F2)
	key(c,KEY_TAB)
	key(c,KEY_P)
	check(c.bento=="opening" and not b.photo and not c.slot.exists() and not c.shift.brown and c.phone.page=="","no leaks while lifting lid")
	tick(c,100)
	key(c,KEY_ESCAPE)
	check(take(c)==before and not l.souvenirs.has("last_bento"),"no early lunch on cancel")
	act(c,"lunch")
	act(c,"bento_open")
	key(c,KEY_C)
	key(c,KEY_C)
	check(b.photo and not b.eaten,"optional photo distinct from eating")
	key(c,KEY_ESCAPE)
	check(c.slot.write(c),"save after opening")
	c.free()
	c = trial()
	check(c.slot.read_into(c),"reopen trial")
	l = c.life
	b = Box.today(l)
	if b.is_empty():
		check(false,"lost bag")
		c.free()
		return
	check(b.reply==1 and b.photo and not b.eaten and b.cake,"photo, note and response survive F3")
	c.request("bento_message")
	check(c.phone.page=="bubu","notification opens direct")
	key(c,KEY_P)
	var classic = c.Life.new()
	for k in c.Life.SAVE_FIELDS: classic.set(k,l.get(k))
	classic.flags = l.flags.duplicate(true)
	classic.needs = l.needs.duplicate()
	classic.execute("lunch")
	act(c,"lunch")
	act(c,"bento_open")
	key(c,KEY_E)
	key(c,KEY_E)
	tick(c,60)
	check(not b.eaten and not l.flags.has("lunch") and c.pending=="lunch","commit delayed until last bite")
	tick(c,230)
	check(b.eaten and l.souvenirs.get("last_bento",{}).get("photo",false),"finished lunch remembered")
	check(l.needs==classic.needs and l.minutes==classic.minutes and l.coins==classic.coins and l.work==classic.work,"identical to vanilla settlement")
	var eaten := take(c)
	act(c,"lunch")
	check(take(c)==eaten and c.bento=="","no double lunch")
	check(c.slot.write(c) and c.slot.read_into(c),"completed bag can be restored")
	l = c.life
	check(Box.today(l).eaten and c.flat.sofa_open(c).contains("照片"),"same evening after load")
	for id in ["work","director","team","work","leave","guide"]: act(c,id)
	check(l.place=="night" and l.flags.has("paid") and c.flat.sofa_open(c).contains("照片"),"ordinary day and sofa follow-up")
	for id in ["sleep","next","wake_pair"]: act(c,id)
	check(l.day==9 and Box.today(l).is_empty() and not c.offer_bento() and c.note.contains("草莓吐司"),"Tuesday keeps only a memory")
	c.free()
	DirAccess.remove_absolute(path)

func branches_j() -> void:
	var c = trial()
	act(c,"wake")
	check(not c.offer_bento(),"solo wake unchanged")
	c.free()
	c = trial()
	act(c,"wake_pair")
	act(c,"wash")
	var start := take(c)
	c.request("bento_offer")
	key(c,KEY_ESCAPE)
	check(take(c)==start,"skip free")
	for id in ["bento_offer","bento_egg","bento_both"]: c.request(id)
	key(c,KEY_ESCAPE)
	check(take(c)==start and c.phase==c.Phase.FREE and c.bento=="","cancel walking")
	make_box(c,false,true)
	var b := Box.today(c.life)
	if not b.is_empty():
		check(not b.cake and Box.letter(b)[0].contains("帮忙"),"fresh Monday has no invented memory")
		check(c.flat.sofa_open(c).contains("没吃上"),"missed lunch has its own line")
		c.life.flags.bento = {"day":1,"dish":"broken"}
		check(Box.today(c.life).is_empty(),"malformed optional bag ignored")
	c.free()

func other_notes() -> void:
	# FIXTURE: check both directions, stale weeks and coffee without sharing.
	var l = Life.new()
	l.day = 8
	l.souvenirs.coffee_date = {"day":7,"yier":"coffee","bubu":"cake","shared":true}
	for sample in [[7,true,true],[7,false,false],[0,true,false]]:
		l.souvenirs.coffee_date.day = sample[0]
		l.souvenirs.coffee_date.shared = sample[1]
		Box.pack(l,"egg",false)
		var b := Box.today(l)
		check(not b.cake and Box.letter(b)[0].contains("昨天那颗草莓")==sample[2],"who shared yesterday "+str(sample))
		l.flags.erase("bento")
	var c = trial()
	act(c,"wake_pair")
	act(c,"wash")
	for id in ["bento_offer","bento_toast","bento_solo"]: c.request(id)
	for i in 280:
		if c.bento=="packing": break
		tick(c,1)
	check(c.bento=="packing","kitchen reached")
	var time:int = c.life.minutes
	key(c,KEY_ESCAPE)
	check(c.life.minutes==time and not c.life.flags.has("bento") and c.offer_bento(),"cancel packing without a charge")
	make_box(c,false,false)
	act(c,"breakfast")
	act(c,"share_meal")
	check(c.life.flags.has("breakfast") and not Box.today(c.life).is_empty(),"breakfast stays independent")
	if not failures and commute(c):
		c.request("bento_message")
		key(c,KEY_1)
		key(c,KEY_P)
		for id in ["lunch","bento_open","bento_eat"]: act(c,id)
		var last := Box.today(c.life)
		check(last.eaten and not last.photo and last.reply==0,"lunch without a photo")
		check(c.flat.sofa_open(c).contains("煎蛋饭团"),"no photo dialogue without a photo")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("lunch-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(2)
		return
	path = folder.path_join("pair.bin")
	other_notes()
	branches_j()
	if not failures: from_sunday()
	print("LUNCH ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
