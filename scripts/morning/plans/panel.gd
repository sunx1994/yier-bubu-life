extends RefCounted
const Book = preload("res://scripts/morning/plans/book.gd")
const Art = preload("res://scripts/morning/plans/postcard.gd")
const PINE := Color("1a5352")
const JADE := Color("257c6d")
const PALE := Color("deefe3")
const RULE := Color("e5d3b7")
const COCOA := Color("82624d")
const RED := Color("b94e37")

static func free_spot(c,r:Rect2) -> Rect2:
	# The transformed house markers and shop doors already have screen rects.
	for y in [r.position.y,235,295,359,421,164,472]:
		r.position.y = y
		if not c.buttons.any(func(b): return b.rect.intersects(r.grow(4))): return r
	return Rect2()

static func tab(c) -> void:
	var l = c.life
	if l.place=="office":
		if l.flags.has("independent"): progress(c)
		else: c.house_button(Rect2(1100,151,154,44),"plan_open","提前下班" if c.can_clock_out() else "自由日程","Q")
	elif l.place=="street":
		var next := Book.remaining(l)
		var r := free_spot(c,Rect2(21,235,178,44))
		if r.has_area(): c.house_button(r,"plan_open",Book.TITLE[next[0]] if next else "自由日程","Q")
	elif l.place=="home" and not l.flags.has("agenda") and not l.flags.has("plan_later"):
		var k := Book.suggest(l)
		var r := free_spot(c,Rect2(22,300,179,56))
		if not r.has_area(): return
		c.box(r,22,Color("fcf1da") if c.hit(r,"plan_open") else c.CREAM,c.INK,2,4)
		c.flat.portrait(c,true,r.position+Vector2(26,28),19)
		c.text_at("布布约你",r.position+Vector2(52,17),16,JADE,0)
		c.text_at({"park":"放风筝吗？","shop":"一起开店？","trip":"去看海吗？"}[k],r.position+Vector2(52,38),16,c.INK,0)
		c.box(Rect2(r.position+Vector2(141,13),Vector2(30,30)),10,c.GOLD)
		c.text_at("Q",r.position+Vector2(156,28),16,c.INK,1,true)
	else:
		var r := free_spot(c,Rect2(22,313,146,45))
		if r.has_area(): c.house_button(r,"plan_open","今天小记" if l.place=="night" else "自由日程","Q")

static func post(c) -> void:
	# A non-interactive postcard beside the phone leaves contacts, calendar
	# and previous conversations in charge of their own buttons and badges.
	var l = c.life
	var lines := []
	var k := ""
	var todo := Book.remaining(l)
	if l.place=="office" and l.flags.has("independent"):
		k = l.flags.independent
		if k=="garden": lines = ["我去看看窗台的薄荷。","给你留两片最嫩的叶子。"]
		elif k=="delivery": lines = ["拿铁还烫着，马上到！" if c.shift.order=="deliver" else "我正往松果咖啡走。","你忙你的，记得吃午饭。"]
	elif todo and l.place in ["home","street"]:
		k = todo[0]
		lines = ["下一站，"+Book.TITLE[k]+"。","不着急，我跟你一起走。"]
	elif l.place in ["office","night"]:
		k = Book.recent(l,true)
		if k!="" and Book.done(l,k):
			lines = [Book.RECALL[k],"下班一起走吗？" if c.can_clock_out() else "今天也辛苦啦，一二。"]
	if lines.is_empty(): return
	c.paper(Rect2(922,172,316,355),20)
	Art.draw(c,Rect2(940,190,280,152),"delivery" if k=="early" else k,c.elapsed)
	c.flat.portrait(c,true,Vector2(966,380),22)
	c.text_at("布布的便签",Vector2(1003,380),19,JADE,0)
	for i in 2: c.text_at(lines[i],Vector2(1080,432+i*35),17,c.INK)

static func progress(c) -> void:
	var r := Rect2(928,152,324,84)
	var s = c.shift
	var plant:bool = c.life.flags.get("independent")=="garden"
	var back:bool = s.order=="deliver"
	var caption := "照顾窗台的小薄荷" if plant else ("给公司送咖啡" if back else "去松果咖啡取餐")
	var frac := clampf((s.feet.x-s.GATE.x)/(s.CAFE.x-s.GATE.x),0.,1.)
	if plant: frac = clampf((s.now(c)-480.)/90.,0.,1.)
	if back: frac = 1.-frac
	var hot:bool = c.plan_available() and c.hit(r,"plan_open")
	c.box(r,19,Color("276863") if hot else Color("143e40f5"),Color("f8d8aa"),2,4)
	c.flat.portrait(c,true,r.position+Vector2(39,42),25)
	c.text_at("布布  ·  "+caption,r.position+Vector2(78,19),16,c.CREAM,0)
	if c.plan_available(): c.text_at("Q",r.position+Vector2(296,23),15,c.GOLD,1,true)
	c.box(Rect2(1007,211,213,6),3,Color("678681"))
	c.box(Rect2(1007,211,6+207*frac,6),3,c.GOLD)
	var at := Vector2(1010+207*frac,203)
	if plant: c.icon("heart",at,.62)
	else:
		c.image_at("morning/walk%d"%int(s.stride),at+Vector2(0,8),28,.936,true)
		if back: c.DayView.latte(c,at+Vector2(9,0),.4)

static func _cover(c,k:String,lines:Array) -> void:
	Art.draw(c,Rect2(203,176,350,190),k,c.planner_time)
	for x in [227,529]:
		c.local_frame(Vector2(x,179),-.32 if x==227 else .32)
		c.draw_rect(Rect2(-25,-7,50,14),Color("ffcf79ce"))
		c.local_frame()
	c.flat.portrait(c,true,Vector2(233,419),28)
	c.text_at("布布",Vector2(273,407),18,JADE,0)
	c.text_at(lines[0],Vector2(273,437),16,COCOA,0)
	c.text_at(lines[1],Vector2(378,480),21,c.INK)
	for i in 23: c.draw_line(Vector2(207+i*15,515),Vector2(214+i*15,515),RULE,2.)
	if c.agenda_page=="history":
		c.cta(Rect2(210,547,335,49),"收好手帐" if c.life.place=="night" else "回到日程","plan_close" if c.life.place=="night" else "plan_back","",true,19)
	else: c.cta(Rect2(210,547,335,49),"翻翻我们的生活小记","plan_history","",true,18)

static func _routes(c,edit:bool) -> void:
	var l = c.life
	var morning:bool = l.place=="home"
	var list:Array = Book.STOPS if edit else c.plan_stops
	var title := "今天想去哪儿？" if edit else "接下来，慢慢走"
	c.text_at(title,Vector2(643,140),23,PINE,0)
	c.text_at("按选择顺序出发，再点可取消" if edit else "随时可以改主意",Vector2(643,172),16,COCOA,0)
	for i in list.size():
		var k:String = list[i]
		var checked := Book.done(l,k)
		var p:int = c.plan_stops.find(k)
		var r := Rect2(640,197+i*86,426,75)
		var hot:bool = edit and not checked and c.hit(r,"plan_"+k)
		c.box(r,17,PALE if p>=0 else Color("f9efdd"),c.GOLD if hot else (JADE if p>=0 else RULE),2)
		var center := r.position+Vector2(35,37)
		c.disk(center,18,JADE if p>=0 else c.CREAM,JADE if p>=0 else RULE,1.6)
		c.text_at(str(p+1) if p>=0 else ("好" if checked else "+"),center,18,c.CREAM if p>=0 else COCOA)
		c.text_at(Book.TITLE[k],r.position+Vector2(70,24),20,c.INK,0)
		c.text_at("今天已完成" if checked else Book.hint(l,k),r.position+Vector2(70,51),15,COCOA,0)
		if p<0 and not checked: c.text_at(str(i+1),r.position+Vector2(397,27),15,COCOA,1,true)
	if list.is_empty():
		c.flat.portrait(c,true,Vector2(819,293),49)
		c.flat.portrait(c,false,Vector2(887,293),49)
		c.icon("heart",Vector2(854,232),.94)
		c.text_at("现在，剩下的时间都是我们的。",Vector2(853,392),21,JADE)
	var workday:bool = morning and not l.weekend()
	var hint := "一起出门后，按 Q 打开日程。" if morning else "回到街上按 Q，接着去下一站。"
	if workday: hint = "请假当天无工资。各忙各的，布布会自己安排。"
	if not edit and c.plan_stops and c.plan_stops[0]=="trip": hint = "去松果广场换乘，海风号最晚 16:30 发车。"
	if c.planner_note!="": hint = c.planner_note
	c.text_at(hint,Vector2(850,484),16,RED if c.planner_note!="" else COCOA)
	if edit:
		if morning:
			c.cta(Rect2(640,517,143,46),"照常过","plan_clear","",true,17)
			if workday: c.cta(Rect2(795,517,271,46),"各忙各的  ·  正常上班","plan_separate","",true,17)
		c.cta(Rect2(640,578 if morning else 545,426,49),"请假，一起出门" if workday else "就这样安排","plan_save","E",false,20)
	else:
		c.cta(Rect2(640,544,151,53),"换个安排","plan_edit","",true,18)
		c.cta(Rect2(802,544,264,53),"出发，去第一站" if c.plan_stops else "一起回家","plan_go" if c.plan_stops else "plan_home","E",false,19)

static func _office(c) -> void:
	var s = c.shift
	var active:bool = c.life.flags.has("independent")
	var confirm:bool = c.agenda_page=="confirm"
	c.text_at("提前收工？" if confirm else "各忙各的，也惦记你",Vector2(644,152),23,PINE,0)
	for i in 2:
		var p := Vector2(676,232+i*102)
		c.box(Rect2(p-Vector2(36,43),Vector2(423,86)),16,PALE if i==1 else Color("faebd4"))
		c.flat.portrait(c,i==1,p+Vector2(9,0),27)
		var line:String = c.DayView.bubu_state(c) if i else "一二在办公室  ·  工作 %d / 3"%c.life.work
		if i and (c.life.flags.get("independent")=="garden" or Book.done(c.life,"garden")):
			line = "布布给薄荷浇好水了" if Book.done(c.life,"garden") else "布布准备给小薄荷浇水"
		c.text_at(line,p+Vector2(55,-12),19,PINE,0)
		c.text_at("钱包    %d 币"%[s.money if i else c.life.coins],p+Vector2(56,16),16,COCOA,0)
	var msg := "按 Tab 可以随时接手布布的行动。"
	if s.order in ["pickup","deliver"]: msg = "等咖啡送到公司，再一起下班吧。"
	elif confirm or c.can_clock_out(): msg = "提前离开不结工资，已经赚到的配送费保留。"
	elif c.life.work==0: msg = "做好第一件工作后，就能申请提前下班。"
	c.text_at(msg,Vector2(853,424),17,RED if confirm else COCOA)
	if confirm:
		c.cta(Rect2(640,524,172,54),"再想想","plan_back","",true,18)
		c.cta(Rect2(826,524,239,54),"确定，无薪早退","plan_leave","",false,19)
	else:
		if active: c.cta(Rect2(641,469,422,50),"让布布等我操作","plan_manual","",true,18)
		elif s.order=="none" and not c.rain_waiting() and not Book.done(c.life,"garden") and c.life.minutes<s.end(c.life):
			c.cta(Rect2(641,469,422,50),"让布布自己安排","plan_auto","",true,18)
		var early:bool = c.can_clock_out()
		c.cta(Rect2(641,542,422,50),"一起提前下班" if early else "继续今天的安排","plan_early" if early else "plan_close","",false,19)

static func _history(c) -> void:
	var rows := Book.past(c.life)
	c.text_at("最近的小事",Vector2(641,148),24,PINE,0)
	if rows.size()>4:
		if c.page_offset>0: c.cta(Rect2(821,128,92,38),"更新","plan_newer","",true,16)
		if c.page_offset+4<rows.size(): c.cta(Rect2(927,128,92,38),"更早","plan_older","",true,16)
	else: c.text_at("近两周",Vector2(1050,148),16,COCOA,2)
	if not rows: c.text_at("等我们一起做完第一件事。",Vector2(850,332),20,COCOA)
	for i in mini(4,rows.size()-c.page_offset):
		var row:Dictionary = rows[rows.size()-1-i-c.page_offset]
		var p := Vector2(655,204+83*i)
		c.draw_circle(p,6,JADE,true,-1,true)
		c.text_at("第 %d 天    %s     ·     "%[row.day,c.life.clock(row.time)]+Book.TITLE[row.kind],p+Vector2(21,0),16,JADE,0)
		c.text_at(Book.NOTES[row.kind],p+Vector2(21,32),19,c.INK,0)
	if c.life.place=="night" and Book.done(c.life,"garden") and not c.life.flags.has("mint_tea"):
		c.cta(Rect2(643,543,417,51),"一起喝薄荷茶   ·   10 分钟","plan_tea","",false,19)
	else: c.text_at(c.planner_note if c.planner_note!="" else "每天的第一件小事，也会写进双熊日记。",Vector2(850,573),17,COCOA)

static func draw(c) -> void:
	var l = c.life
	var page:String = c.agenda_page
	c.draw_rect(c.SCREEN,Color("13252d87"))
	c.box(Rect2(159,71,967,588),34,PINE,Color("193f3b"),3,9)
	c.paper(Rect2(168,78,427,567),26)
	c.paper(Rect2(595,78,522,567),26,Color("fffaf0"))
	for i in 7:
		var p := Vector2(595,151+69*i)
		for sign_x in [-1,1]: c.draw_circle(p+Vector2(14*sign_x,0),6,COCOA,true,-1,true)
		c.box(Rect2(p-Vector2(18,4),Vector2(36,8)),4,Color("edb664"),COCOA,1)
	c.text_at("今天，由我们自己安排",Vector2(204,119),24,PINE,0)
	c.text_at("第 %d 天   %s    %s"%[l.day,l.weekday(),l.clock()],Vector2(205,147),16,COCOA,0)
	c.icon("coin",Vector2(471,143),.72)
	c.text_at("%d 币"%l.coins,Vector2(492,143),16,c.INK,0)
	var k:String = Book.suggest(l)
	var lines := Book.invite(l,k)
	if page in ["office","confirm"]:
		k = "garden" if l.flags.get("independent")=="garden" or Book.done(l,"garden") else "delivery"
		lines = ["小薄荷今天也精神得很。" if k=="garden" else "我在楼下，忙完了就叫我。","想早点一起回家吗？" if c.can_clock_out() else "一二，记得按时吃饭哦。"]
	elif page=="history" or page=="route":
		var last := Book.recent(l,true)
		if page=="route" and c.plan_stops:
			k = c.plan_stops[0]
			lines = ["你带路，我跟着你。","走吧，去"+Book.TITLE[k]+"！"]
		elif last!="":
			k = "delivery" if last=="early" else last
			lines = [Book.RECALL[last],"这一天，想和你一起记住。"]
	_cover(c,k,lines)
	if page=="history": _history(c)
	elif page in ["office","confirm"]: _office(c)
	else: _routes(c,page=="choose")
	var r := Rect2(1052,94,44,44)
	c.disk(r.get_center(),19,c.GOLD if c.hit(r,"plan_close") else c.CREAM,COCOA,1.6)
	c.icon("close",r.get_center(),.8)
