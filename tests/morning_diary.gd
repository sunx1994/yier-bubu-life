extends "res://tests/morning_grocery.gd"
const Week = preload("res://tests/diary_week.gd")
const Book = preload("res://scripts/morning/diary/journal.gd")

func blank() -> void:
	var c = trial()
	key(c,KEY_J)
	check(c.diary.scene=="","bed has priority")
	act(c,"wake_pair")
	var before = take(c)
	key(c,KEY_J)
	check(c.diary.scene=="pages" and c.diary.kinds.is_empty(),"no invented Monday")
	for id in ["log_read","log_heart","log_day4","log_next","sleep","fridge","breakfast"]:
		c.request(id)
	key(c,KEY_F2)
	key(c,KEY_TAB)
	key(c,KEY_P)
	check(c.diary.day==1 and not c.lead_bubu and c.phone.page=="" and take(c)==before,"ignore future dates and world input")
	c.request("log_letter")
	c.request("log_hug")
	check(c.diary.j.plans.is_empty(),"no early promises")
	key(c,KEY_ESCAPE)
	key(c,KEY_J)
	check(c.diary.scene=="" and c.life.panel=="","close both layers")
	Week.apply(c,"wash breakfast eat_alone")
	check(c.life.flags.has("breakfast") and not Book.book(c.life).days.has(1),"solo meal stays private")
	c.free()

func memory_week() -> void:
	var c = trial()
	check(Week.weekdays(c),"Monday to Saturday")
	c = cold(c)
	act(c,"wake_pair")
	var j = Book.book(c.life)
	for i in 5:
		var k = Book.ORDER[i]
		var page = j.days.get(i+1,{})
		check(page.has(k) and page.has("bed"),"dated page including shared sleep "+k)
	check(j.days.size()==5 and j.days.get(5,{}).get("film")==[1,"both","us"],"actual film and response")
	var before = take(c)
	key(c,KEY_J)
	check(c.diary.day==5 and c.diary.kind=="film","open on latest memory")
	key(c,KEY_TAB)
	check(c.diary.kind=="bed","other memory on same day")
	key(c,KEY_5)
	c.request("log_read")
	key(c,KEY_ESCAPE)
	tick(c,400)
	check(c.phase==c.Phase.FREE and c.diary.scene=="" and c.breakfast.arrival=="","cancel walking to sofa")
	act(c,"log_open")
	act(c,"log_read")
	j = c.diary.j
	check(c.diary.scene=="talk" and j.marks.is_empty(),"no automatic mark")
	c.request("log_heart")
	c.request("log_star")
	check(j.marks=={5:{"film":"heart"}} and Book.level(j)==1,"one mark per moment")
	c.request("log_close")
	act(c,"log_read")
	c.request("log_star")
	check(j.marks=={5:{"film":"heart"}},"rereading does not farm a bond")
	c.request("log_close")
	c.request("log_letter")
	c.request("log_breakfast")
	check(j.plans.is_empty(),"three days alone do not unlock promises")
	c.request("log_close")
	c.request("log_choose")
	check(c.diary.picked and c.diary.day==4 and c.diary.kind=="care","Bubu chooses an unmarked day")
	act(c,"log_read")
	c.request("log_star")
	c.request("log_close")
	check(j.marks.get(4,{}).get("care")=="star" and Book.level(j)==2,"two days")
	c.request("log_letter")
	c.request("log_hug")
	c.request("log_breakfast")
	check(j.plans.get(1,{}).get("goal")=="hug","no second promise")
	c.request("log_close")
	c.request("log_close")
	check(take(c)==before,"no time, coins or stat changes")
	# The coffee table blocks the direct approach from both sides.
	key(c,KEY_TAB)
	c.ask()
	key(c,KEY_E)
	tick(c,600)
	key(c,KEY_TAB)
	check(j.days.get(6,{}).has("hug") and Book.level(j)==2,"same day hug is not tomorrow")
	# Isolate the alternate promise path at a valid weekend home checkpoint.
	c.life.place = "night"
	c.life.flags.off = true
	c.life.flags.bubu_date = true
	c = cold(c)
	check(Book.book(c.life)==j,"marks and promise restored")
	Week.apply(c,"night_bed night_tuck next wake_pair sun_stay")
	check(c.life.day==7 and c.life.place=="home" and Book.level(Book.book(c.life))==2,"sleep is not a promise hug")
	c.ask()
	c.meet()
	tick(c,600)
	j = Book.book(c.life)
	check(Book.level(j)==3 and j.plans.get(1,{}).get("done")==7,"fresh hug completes the promise")
	check(not Book.complete(c.life,"hug") and c.flat.hug_close(c).contains("小搭档"),"no repeat, new nickname outside diary")
	c.free()

func legacy() -> void:
	var c = trial()
	var l = c.life
	l.day = 12
	l.souvenirs = {"last_bento":{"day":1,"dish":"egg","eaten":true},"last_screening":{"day":5,"film":1,"share":"","answer":""},
		"photo":{"day":6,"file":"mall-../mall-d6-m123.png","bubu":true},
		"journal":{"days":{7:{"unknown":[]},12:{"film":[3,"take","us"],"hug":[]},14:{"bed":[]}},"marks":{12:{"film":"heart","hug":"bad"}},"plans":{1:{"goal":"hug","made":8,"done":12},8:false}}}
	var j = Book.collect(l)
	check(j.days.size()==3 and j.days.has(1) and j.days.has(5) and j.days.get(12)=={"hug":[]},"legacy receipts without future or unsafe photos")
	check(j.marks.is_empty() and j.plans.is_empty(),"bad optional data ignored")
	l.souvenirs.last_screening.day = 12
	j = Book.collect(l)
	check(j.days[5].has("film") and j.days[12].has("film") and j==Book.collect(l),"keep last week after receipt changes")
	Book.note(l,6,"mall",["mall-d6-m530.png"])
	c.diary.open(c)
	c.diary.choose(c,6)
	check(c.diary.kind=="mall" and not c.diary.photo and not c.diary.words.is_empty(),"missing local image leaves caption intact")
	l.day = 729
	check(not Book.collect(l).days.has(1) and Book.book(l).days.has(12),"bounded archive")
	c.free()

func run() -> void:
	blank()
	legacy()
	memory_week()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("DIARY ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
