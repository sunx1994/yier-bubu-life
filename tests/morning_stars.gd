extends "res://tests/morning_grocery.gd"
## Detached, temporary saves. Set up a star with a dated diary entry, then
## use the regular invitation, meal and movie commands to complete the visits.
const Book = preload("res://scripts/morning/diary/journal.gd")
const Stars = Book.Stars

func marked(l,d:int,k:String,data:=[],sign:="star") -> Dictionary:
	Book.note(l,d,k,data)
	var j := Book.book(l)
	if not j.marks.has(d): j.marks[d] = {}
	j.marks[d][k] = sign
	return j

func start_day(k:String,day:=2,data:=[],mark:="star"):
	var c = trial()
	c.life.day = day
	marked(c.life,maxi(day-7,1),k,data,mark)
	act(c,"wake_pair")
	return c

func breakfasts() -> void:
	var c = start_day("breakfast",2,[],"heart")
	c.request("log_post")
	check(c.diary.scene=="" and Stars.offer(c.life).is_empty(),"a heart is not a request")
	c.free()
	c = start_day("breakfast")
	var before = take(c)
	c.request("log_post")
	check(c.diary.scene=="invitation" and c.diary.prints[0].day==1,"breakfast invitation after wake")
	key(c,KEY_P)
	key(c,KEY_F2)
	key(c,KEY_ESCAPE)
	check(take(c)==before and c.phone.page=="" and c.breakfast.checkpoint.is_empty(),"cancel consumes no action")
	c.request("log_post")
	c.request("log_no")
	check(c.diary.post_kind(c.life)=="" and c.life.minutes==455,"declined without changing the clock")
	for id in ["wash","breakfast","share_meal"]: act(c,id)
	check(Book.book(c.life).links.is_empty(),"normal breakfast after decline")
	c.free()
	for both in [true,false]:
		c = start_day("breakfast")
		act(c,"wash")
		c.request("log_post")
		c.request("log_yes")
		check(c.phase==c.Phase.MEAL and Book.book(c.life).links.is_empty(),"ordinary choice before eating")
		act(c,"share_meal" if both else "eat_alone")
		check(c.life.flags.has("breakfast") and Book.book(c.life).links.has(2)==both,"only a completed shared breakfast")
		if both:
			before = take(c)
			act(c,"log_post")
			c.request("log_then")
			c.request("log_now")
			check(c.diary.scene=="postcard" and c.diary.j.links[2].reply=="then" and take(c)==before,"one answer without extra benefits")
			c.request("log_close")
			key(c,KEY_F2)
			c.life.souvenirs.journal.links.clear()
			key(c,KEY_F3)
			act(c,"log_open")
			key(c,KEY_1)
			c.request("log_link")
			check(c.diary.scene=="postcard" and c.diary.j.links[2].reply=="then","restore and open from original page")
			c.request("log_close")
			check(c.diary.scene=="pages" and c.diary.day==1,"keep page on close")
		c.free()

func hug() -> void:
	var c = start_day("hug")
	c.request("log_post")
	c.request("log_yes")
	check(c.phase==c.Phase.ASK,"hug still requires consent")
	key(c,KEY_ESCAPE)
	check(Book.book(c.life).links.is_empty(),"cancelled hug")
	c.ask()
	key(c,KEY_E)
	tick(c,600)
	check(Book.book(c.life).links.has(2),"completed hug")
	c.free()

func film() -> void:
	var c = gate(12)
	var l = c.life
	var j := marked(l,5,"film",[1,"both","us"])
	Stars.suggest(l,j,false)
	check(c.friday.scene=="invite" and c.friday.lines(c)[1].contains("月亮的海湾"),"Friday remembers specific title")
	c.request("fri_later")
	act(c,"fri_ask")
	c.request("fri_early")
	tick(c,1200)
	check(c.at_screen() and l.coins==150 and j.links.is_empty(),"existing invitation and free trip")
	act(c,"cash")
	act(c,"pick0")
	act(c,"verify")
	act(c,"seat")
	act(c,"fri_begin")
	tick(c,300)
	check(c.friday.scene=="credits" and l.coins==138,"different movie, original ticket once")
	c.request("fri_home")
	tick(c,1500)
	j = Book.book(l)
	check(l.place=="night" and j.links.has(12) and j.days[12].film[0]==0 and j.days[5].film[0]==1,"real second movie kept alongside the first")
	act(c,"log_post")
	c.request("log_now")
	c.request("log_close")
	c = cold(c)
	j = Book.book(c.life)
	check(j.links.get(12,{}).get("reply")=="now" and c.film_at_home(),"reply survives disk restore without replacing Friday conversation")
	c.free()

func rules() -> void:
	var c = trial()
	var l = c.life
	l.day = 13
	var j := marked(l,6,"gift",["薄荷猫","布布","一二"])
	Stars.suggest(l,j,false)
	check(Stars.previous(l,"gift")[0]=="薄荷猫","Saturday invitation names real toy")
	Stars.accept(l,"gift")
	check(not Stars.finish(l,j,"return"),"empty handed return")
	Book.note(l,13,"gift",["蜂蜜小熊","一二","布布"])
	check(Stars.finish(l,j,"return") and not Stars.finish(l,j,"return"),"one postcard per star")
	l.day = 20
	Stars.suggest(l,j,false)
	check(Stars.offer(l).is_empty(),"spent star stays archived")
	marked(l,13,"mall",["mall-original-d13-m600.png"])
	Stars.suggest(l,j,false)
	check(Stars.offer(l).get("kind")=="mall","different event is eligible")
	l.day = 21
	l.flags.clear()
	marked(l,14,"cafe",["coffee",true,""])
	Stars.suggest(l,j,false)
	check(Stars.previous(l,"cafe")==["coffee",true,""],"missing photo keeps real order")
	j.links[14] = {"origin":21,"kind":"cafe","reply":"now"}
	j.links[20] = {"origin":13,"kind":"mall","reply":"other"}
	j.links["fake"] = null
	check(Book.collect(l).links.keys()==[13],"discard malformed links")
	c.free()
	c = trial()
	l = c.life
	l.day = 3
	j = marked(l,2,"breakfast")
	j.plans[1] = {"goal":"hug","made":2,"done":0}
	act(c,"wake_pair")
	check(Stars.offer(l).is_empty() and Book.pending(Book.book(l),3).goal=="hug","existing promise takes priority")
	c.free()

func run() -> void:
	breakfasts()
	hug()
	rules()
	film()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("STARS ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
