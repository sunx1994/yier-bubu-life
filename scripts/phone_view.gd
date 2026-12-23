extends RefCounted
## Transient navigation only. The invitation in Life is shared by both apps.
const Phone = preload("res://scripts/phone.gd")
const REPLY_TEXT := {"accept":"好呀", "decline":"这周不行", "later":"稍后决定"}
const PAPER := Color("fffaf0")
const RULE := Color("e5d2b9")
const MUTED := Color("866753")
const GREEN := Color("217568")
const CORAL := Color("e85846")
const MINT := Color("d5efe3")
var page := ""
var history: Array[String] = []
var notice_time := 0.0

func available(c) -> bool:
	if c.paused or c.timer > 0 or c.pending != "" or c.life.panel != "": return false
	match c.life.place:
		"mall": return c.mall.waiting == "" and c.mall.plans.idea == "" and not c.mall.plans.crossing
		"store": return not c.store.waiting and c.room_action != "cash"
		"bed","home","night","street","office": return true
	return false

func notify() -> void:
	notice_time = 4.5

func has_event(l) -> bool:
	return l.phone.get("status") == "accepted" and l.phone.day in [l.day,l.day+1]

func key(c,k:Key) -> void:
	if k == KEY_P: command(c,"phone_close")
	elif k == KEY_ESCAPE: command(c,"phone_back")
	elif page == "home":
		if k == KEY_1: command(c,"phone_chat")
		elif k == KEY_2: command(c,"phone_calendar")
	elif page == "chat" and k >= KEY_1 and k <= KEY_3:
		command(c,["phone_accept","phone_decline","phone_later"][k-KEY_1])
	elif k in [KEY_ENTER,KEY_KP_ENTER] and has_event(c.life):
		command(c,"phone_event" if page == "calendar" else "phone_calendar")

func navigate(target:String) -> void:
	# The two links chat -> calendar -> chat must not build an endless back stack.
	if target in history:
		while page != target: page = history.pop_back()
	else:
		history.append(page)
		page = target

func command(c,id:String) -> void:
	var l = c.life
	if page == "":
		if id != "phone" or not available(c): return
		page = "home"
		notice_time = 0
	elif id == "phone_close" or (id == "phone_back" and history.is_empty()):
		page = ""
		history.clear()
	elif id == "phone_back":
		page = history.pop_back()
	elif (id == "phone_chat" and page == "home") or (id == "phone_event" and page == "calendar" and has_event(l)):
		navigate("chat")
		if Phone.unread(l):
			Phone.read_message(l)
			c.save()
	elif id == "phone_calendar" and (page == "home" or (page == "chat" and has_event(l))):
		navigate("calendar")
	elif page == "chat" and id in ["phone_accept","phone_decline","phone_later"]:
		if not Phone.reply(l,id.trim_prefix("phone_")): return
		c.save()
	else:
		return
	# The next input can arrive before the new page has drawn its hit targets.
	c.buttons.clear()
	c.play_cue("tap")
	c.queue_redraw()

func sender(l) -> String:
	return Phone.Colleagues.PEOPLE[l.phone.contact][0]

func badge(c,p:Vector2) -> void:
	c.disk(p,11,CORAL,Color.WHITE,2)
	c.text_at("1",p,15,Color.WHITE,1,true)

func hud(c) -> void:
	var r := Rect2(1078,27,53,53)
	var enabled := available(c)
	var hot:bool = enabled and c.hit(r,"phone")
	c.paper(r,26,Color("ffedc0") if hot else c.CREAM)
	var rim:Color = c.INK if enabled else Color("bba58d")
	c.box(Rect2(1093,37,23,33),6,Color("8cd9bb") if enabled else RULE,rim,2)
	c.box(Rect2(1100,40,9,2),1,rim)
	c.draw_circle(Vector2(1104.5,65),1.7,rim,true,-1,true)
	c.icon("heart",Vector2(1104,53),.49,rim)
	if Phone.unread(c.life):
		badge(c,Vector2(1125,30))
		if notice_time > 0 and page == "" and enabled:
			var card := Rect2(945,97,309,73)
			var hover:bool = c.hit(card,"phone")
			c.paper(card,22,Color("ffedc0") if hover else c.CREAM)
			c.hq.portrait(c,c.life.phone.contact,Vector2(984,133),26)
			c.text_at(sender(c.life),Vector2(1025,119),18,c.INK,0)
			c.text_at("周六一起看电影吗？",Vector2(1025,146),17,MUTED,0)
			keycap(c,Vector2(1223,133),"P")
			return
	if hot:
		c.box(Rect2(1043,94,123,38),18,Color("203b4d"))
		c.text_at("手机   P",Vector2(1104,113),17,c.CREAM)

func keycap(c,p:Vector2,label:String) -> void:
	c.box(Rect2(p-Vector2(15,15),Vector2(30,30)),9,c.CREAM,Color("cba987"),2)
	c.text_at(label,p,17,c.INK,1,true)

func draw(c) -> void:
	c.dim()
	# A honey-coloured silicone case, with the ears behind the screen.
	var shell := Color("e8a458")
	for x in [442,838]:
		c.disk(Vector2(x,59),42,shell,c.INK,3)
		c.disk(Vector2(x,59),27,Color("c67c47"),c.INK,2)
	for y in [169,234]: c.box(Rect2(382,y,14,50),6,shell,c.INK,3)
	c.box(Rect2(884,203,14,78),6,shell,c.INK,3)
	c.box(Rect2(389,38,502,657),53,Color("c78047"),c.INK,3,12)
	c.box(Rect2(389,34,502,654),52,shell,c.INK,3)
	c.box(Rect2(394,39,492,644),47,Color.TRANSPARENT,Color("ffda97"),3)
	c.box(Rect2(404,49,472,623),39,c.CREAM,c.INK,2)
	c.box(Rect2(609,70,62,8),4,c.INK)
	c.draw_circle(Vector2(684,74),4,c.INK,true,-1,true)
	c.text_at(c.life.clock(),Vector2(468,77),18,c.INK,1,true)
	c.text_at(c.life.weekday(),Vector2(812,77),17,MUTED)
	if page != "home": nav_button(c,Vector2(451,128),"phone_back","left")
	nav_button(c,Vector2(829,128),"phone_close","close")
	var title := "小熊手机"
	if page == "calendar": title = "日历"
	if page == "chat": title = "聊天" if c.life.phone.is_empty() else sender(c.life)
	c.text_at(title,Vector2(640,127),26)
	c.draw_line(Vector2(432,166),Vector2(848,166),RULE,1.5,true)
	match page:
		"home": home(c)
		"chat": chat(c)
		"calendar": calendar(c)
	c.text_at("P  收起手机" if page == "home" else "Esc  返回      P  收起手机",Vector2(640,622),16,MUTED)
	c.box(Rect2(582,651,116,6),3,Color("a67c5b"))

func nav_button(c,p:Vector2,id:String,symbol:String) -> void:
	var hot:bool = c.hit(Rect2(p-Vector2(25,25),Vector2(50,50)),id)
	c.disk(p,21,Color("ffdda1") if hot else Color("f6e6cc"),Color("c69c74"),1.5)
	c.icon(symbol,p,.91)

func calendar_icon(c,p:Vector2) -> void:
	c.box(Rect2(p-Vector2(19,17),Vector2(38,36)),7,Color("fffcf3"),c.INK,2)
	c.box(Rect2(p-Vector2(19,17),Vector2(38,14)),5,Color("f88967"),c.INK,2)
	for x in [-9,9]: c.stroke([p+Vector2(x,-20),p+Vector2(x,-13)],c.INK,3)
	c.text_at(str(c.life.day),p+Vector2(0,7),16 if c.life.day<100 else 12,c.INK,1,true)

func home(c) -> void:
	var l = c.life
	var night:bool = l.minutes >= 1080
	var sky := Color("385471") if night else Color("c7eadf")
	var ink:Color = c.CREAM if night else c.INK
	c.box(Rect2(430,186,420,158),25,sky)
	c.icon("moon" if night else "sun",Vector2(475,231),1.15)
	c.text_at("晚上好" if night else ("早上好" if l.minutes<720 else "下午好"),Vector2(512,231),28,ink,0)
	c.text_at("第 %d 周   ·   第 %d 天"%[(l.day-1)/7+1,l.day],Vector2(459,288),19,ink,0)
	c.shadow(Vector2(754,325),128,29)
	c.bear_frame("bear/sip" if night else "bear/sit",Vector2(754,326),153)
	var description := "还没有新消息"
	if not l.phone.is_empty():
		description = sender(l) + "  ·  " + ("周六一起看电影吗？" if l.phone.reply=="" else REPLY_TEXT[l.phone.reply])
	var plan := "看看今天和明天的安排"
	if has_event(l):
		plan = "%s %s  ·  %s"%[l.weekday(l.phone.day),l.clock(l.phone.minute),l.phone.activity]
	for i in 2:
		var r := Rect2(430,365+115*i,420,99)
		var hot:bool = c.hit(r,["phone_chat","phone_calendar"][i])
		c.box(r,22,Color("ffefcd") if hot else PAPER,Color("cd9660") if hot else RULE,2,2)
		var y := r.get_center().y
		var p := Vector2(483,y)
		c.box(Rect2(p-Vector2(32,32),Vector2(64,64)),20,[MINT,Color("ffe5cb")][i])
		if i == 0:
			c.icon("social",p,1.39)
			if Phone.unread(l): badge(c,p+Vector2(26,-26))
		else: calendar_icon(c,p)
		c.text_at(["聊天","日历"][i],Vector2(536,y-15),22,c.INK,0)
		c.text_at([description,plan][i],Vector2(536,y+17),17,MUTED,0)
		keycap(c,Vector2(813,y),str(i+1))

func chat(c) -> void:
	var l = c.life
	var msg:Dictionary = l.phone
	if msg.is_empty():
		c.bear_frame("bear/sleep",Vector2(640,389),178)
		c.text_at("还没有消息",Vector2(640,425),24)
		c.text_at("朋友发来的消息会出现在这里",Vector2(640,468),18,MUTED)
		return
	c.text_at("%s   %s"%[l.weekday(msg.sent_day),l.clock(msg.sent_minute)],Vector2(640,197),17,MUTED)
	c.hq.portrait(c,msg.contact,Vector2(459,249),29)
	c.box(Rect2(502,222,348,129),20,Color("fffdf8"),RULE,2,2)
	c.polygon([Vector2(493,243),Vector2(507,244),Vector2(507,260)],Color("fffdf8"))
	# Keep the two sentences around the film title intact at the smaller window size.
	var lines := str(msg.text).replace("？","？\n").replace("。","。\n").strip_edges().split("\n")
	for i in lines.size():
		c.text_at(lines[i],Vector2(520,252+34*i),20,c.INK,0)
	if Phone.can_reply(l):
		var later:bool = msg.reply == "later"
		var busy := Phone.conflict(l)
		var hint := "想怎么回复？"
		if later: hint = "已留待回复，%s %s 前都可以决定"%[l.weekday(msg.day),l.clock(msg.minute)]
		if busy: hint = "今天已有出行或电影安排，暂时不能答应"
		c.text_at(hint,Vector2(640,402),18,MUTED if busy else GREEN)
		var yes := Rect2(430,439,188,61)
		if busy:
			c.box(yes,22,Color("ecdfcf"))
			c.text_at("好呀",yes.get_center(),20,Color("a9917d"))
		else: c.cta(yes,REPLY_TEXT.accept,"phone_accept","1")
		c.cta(Rect2(636,439,214,61),REPLY_TEXT.decline,"phone_decline","2",true,21)
		if not later: c.cta(Rect2(430,521,420,58),REPLY_TEXT.later,"phone_later","3",true,20)
		else: c.text_at("可以先收起手机，等想好了再回来。",Vector2(640,552),17,MUTED)
		return
	if msg.status == "pending":
		c.icon("clock",Vector2(640,441),1.35)
		c.text_at("约定时间已过",Vector2(640,502),21,MUTED)
		return
	c.text_at("%s   %s"%[l.weekday(msg.reply_day),l.clock(msg.reply_minute)],Vector2(640,384),17,MUTED)
	c.bear_portrait(Vector2(821,439),29)
	var width := 96 if msg.reply == "accept" else 136
	c.box(Rect2(778-width,410,width,59),18,MINT,Color("94c6af"),2,2)
	c.polygon([Vector2(787,430),Vector2(771,431),Vector2(771,446)],MINT)
	c.text_at(REPLY_TEXT[msg.reply],Vector2(778-width/2,439),21)
	if msg.get("left", false) and not msg.get("met", false):
		c.text_at("对方已经先回去了，周一办公室见",Vector2(640,543),19,MUTED)
	elif has_event(l):
		c.cta(Rect2(471,513,338,60),"已记入日历   ·   查看","phone_calendar","",false,20)
	else:
		c.text_at("这次没有约成" if msg.status=="declined" else "这条约定已过期",Vector2(640,543),19,MUTED)

func calendar(c) -> void:
	var l = c.life
	var msg:Dictionary = l.phone
	var week:int = (l.day-1)/7+1
	c.text_at("第 %d 周"%week,Vector2(435,199),22,c.INK,0)
	c.text_at("第 %d 天"%l.day,Vector2(845,199),17,MUTED,2)
	for i in 7:
		var day := (week-1)*7+1+i
		var x := 460+i*60
		c.text_at(l.weekday(day),Vector2(x,242),16,GREEN if i>=5 else MUTED)
		if day == l.day: c.disk(Vector2(x,280),20,GREEN,GREEN,1)
		c.text_at(str(day),Vector2(x,280),19,Color.WHITE if day==l.day else c.INK,1,true)
		if has_event(l) and day == msg.day: c.draw_circle(Vector2(x,310),4,CORAL,true,-1,true)
	for offset in 2:
		var day:int = l.day+offset
		var y := 343+139*offset
		c.text_at("%s  ·  %s"%[["今天","明天"][offset],l.weekday(day)],Vector2(435,y),19,c.INK,0)
		var r := Rect2(430,y+23,420,84)
		if not has_event(l) or msg.day != day:
			c.box(r,19,Color("f5ead8"))
			c.text_at("暂无安排",r.get_center(),18,MUTED)
			continue
		var hot:bool = c.hit(r,"phone_event")
		c.box(r,19,Color("c2ead4") if hot else MINT,Color("82bba3"),2,2)
		c.hq.portrait(c,msg.contact,Vector2(477,y+65),28)
		c.text_at(l.clock(msg.minute),Vector2(526,y+48),22,GREEN,0,true)
		c.text_at(sender(l)+"  ·  "+msg.activity,Vector2(607,y+48),19,c.INK,0)
		c.text_at(msg.place,Vector2(526,y+81),18,GREEN,0)
		c.icon("right",Vector2(816,y+64),.86,GREEN)
