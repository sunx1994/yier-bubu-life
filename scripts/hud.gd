extends "res://scripts/world.gd"

const PhoneView = preload("res://scripts/phone_view.gd")
var phone := PhoneView.new()

const LABEL := {
	"wake":"起床", "snooze":"再睡一会", "wash":"去洗漱", "breakfast":"吃早餐", "out":"出门上班",
	"cafe":"进咖啡店", "enter":"进大楼", "lift":"乘电梯", "director":"去见老板", "meeting":"开会",
	"assist":"帮同事", "team":"找同事", "bonus":"补做任务", "raise":"申请加薪", "coffee":"喝咖啡", "bread":"吃面包", "work":"工作中",
	"rest":"歇一会", "chat":"聊聊天", "lunch":"吃午饭", "leave":"走出公司",
	"return":"回家", "dinner":"吃晚饭", "play":"玩游戏", "sleep":"睡觉", "next":"新的一天",
	"park":"公园里", "snack":"买饭团", "soap":"买香皂", "plant":"摆绿植", "scarf":"戴围巾", "lamp":"摆台灯",
	"sofa":"添靠垫", "shelf":"放书架", "kitchen":"添调味组", "lease":"签租约", "cook":"吃煎蛋面", "visit":"请朋友来",
	"stove":"煎鸡蛋", "fridge":"开冰箱", "prep":"备菜", "relax":"窝沙发", "read":"读书", "bath":"泡个澡",
	"event":"今日小事", "greet":"打招呼", "date_meet":"碰面", "date_wait":"等候"
}

func header() -> void:
	paper(Rect2(26,22,250,64),30)
	icon("moon" if life.minutes>=1080 else "sun",Vector2(65,54),1.02)
	var time_text := acting.work_clock(life.minutes,duration-timer) if animation=="work" else life.clock()
	if animation=="train": time_text=city.clock(self)
	if animation=="lift": time_text = Lobby.clock(self)
	text_at(time_text,Vector2(136,54),30,INK,1,true)
	stroke([Vector2(187,41),Vector2(187,67)],Color("d9c4ae"),2)
	text_at(life.weekday(),Vector2(230,42),17,TEAL if life.weekend() else INK)
	text_at("第 %d 天" % life.day,Vector2(230,64),14,FAINT)
	paper(Rect2(962,27,107,53),26)
	icon("coin",Vector2(986,54),.84)
	text_at(str(life.coins),Vector2(1032,53),mini(22,96 / str(life.coins).length()),INK,1,true)
	phone.hud(self)
	for i in 2:
		var r := Rect2(1140+i*62,27,53,53)
		var hot := hit(r,"mute" if i==0 else "pause")
		paper(r,26,Color("ffedc0") if hot else CREAM)
		icon(("mute" if life.muted else "sound") if i==0 else "pause",r.get_center(),1.09)

func bear_portrait(center: Vector2, radius: float) -> void:
	disk(center,radius,Color("f6d79d"),Color("ab805e"),2.6)
	var portrait := Rect2(center-Vector2(37,37)*radius/36,Vector2(74,70)*radius/36)
	var face_uv := Rect2(12,-31,296,280) if life.hat else Rect2(32,0,256,242)
	var inner := face_uv.intersection(Rect2(0,0,320,320))
	var factor := portrait.size/face_uv.size
	draw_texture_rect_region(tex("bear/front"),Rect2(portrait.position+(inner.position-face_uv.position)*factor,inner.size*factor),inner)
	clothes("bear/front",portrait,face_uv)

func footer() -> void:
	paper(Rect2(26,603,987,92),29)
	bear_portrait(Vector2(82,648),36)
	for i in 5:
		var x := 142.0+i*174
		if i>0: draw_line(Vector2(x-15,624),Vector2(x-15,674),Color("dfcbb5"),1.5,true)
		var amount := clampf(displayed[i],0,100)
		var c: Color = Color("e85844") if amount < 20 else PALETTE[i]
		icon(["food","energy","clean","social","heart"][i],Vector2(x+12,633),0.90)
		text_at(life.NAMES[i],Vector2(x+34,632),20,INK,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(str(roundi(amount)),Vector2(x+141,633),20,INK if amount>=20 else c,HORIZONTAL_ALIGNMENT_RIGHT,true)
		var r := Rect2(x-1,655,144,18)
		box(r,9,Color("e4d7c5"),Color("947761"),2)
		var w := (r.size.x-5)*amount/100
		if w>1:
			box(Rect2(x+1.5,657.5,w,13),7,c)
			if w>9: box(Rect2(x+5,659,w-8,3.5),2,Color("fff9d56b"))
	var id := suggested()
	var caption := flat.caption(id,life)
	if caption.is_empty(): caption = LABEL.get(id,"")
	if life.place=="street" and id in store.Catalog.DOORS: caption="进"+store.Catalog.TITLES[store.Catalog.DOORS[id]]
	if life.place=="store": caption=store.caption(self,id)
	if id=="mall": caption="进商场"
	if life.place=="mall": caption=mall.caption(self,id)
	if life.place=="office": caption = hq.caption(self,id)
	if life.place=="lobby": caption = "排队上楼" if life.queue_minutes() else "乘梯上楼"
	if id.begins_with("gate"): caption="进地铁站"
	if id in City.HIGHLIGHTS: caption=City.HIGHLIGHTS[id][1]
	if id=="continue_route": caption="停止导航"
	if id == "guide": caption = "往家走" if life.flags.has("off") else "去公司"
	if id == "work": caption = life.work_name()
	if id == "date_meet": caption = "和"+DateMeet.name_of(life)+"碰面"
	if id == "date_wait": caption = "等候"+DateMeet.name_of(life)
	if life.place=="mall" and life.panel!="":
		paper(Rect2(1032,604,222,89),28)
		text_at(mall.panel_tip(self),Vector2(1143,648),19)
	elif life.panel=="outing":
		paper(Rect2(1032,604,222,89),28)
		text_at("约朋友",Vector2(1143,648),20)
	elif life.panel in ["atlas","metro"]:
		paper(Rect2(1032,604,222,89),28)
		text_at("选择目的地",Vector2(1143,648),20)
	elif life.panel == "boss":
		paper(Rect2(1032,604,222,89),28)
		text_at("选择处理方式",Vector2(1143,648),20)
	elif life.panel == "jobs":
		paper(Rect2(1032,604,222,89),28)
		text_at("选择岗位",Vector2(1143,648),20)
	elif timer > 0:
		var r := Rect2(1032,604,222,89)
		paper(r,28)
		var task: String = life.work_name() if animation=="work" else LABEL.get(animation,"稍等一下")
		if animation=="cook" and Flat.ingredient(life)=="plate": task=flat.caption(animation,life)
		if life.place=="store": task=store.TASK.get(animation,"稍等一下")
		if animation=="table": task=store.crowd.dining.status()
		if animation=="demo": task="店员试音" if store.kind=="record" else "装框中"
		if animation=="pay" and store.kind=="restaurant": task="正在下单"
		if animation=="pay" and store.crowd.is_coffee(store,self): task="制作拿铁" if timer>1.35 else "接过咖啡"
		if life.place=="mall": task=mall.task(self)
		if animation=="train": task="乘坐地铁"
		if animation in City.HIGHLIGHTS: task=City.HIGHLIGHTS[animation][1]
		text_at(task,Vector2(1143,636),21)
		box(Rect2(1058,662,170,9),5,Color("e4d7c5"))
		box(Rect2(1058,662,170*(1-timer/maxf(duration,0.01)),9),5,TEAL)
	else:
		cta(Rect2(1032,604,222,88),caption,id,"E",false,26)
	if note_time>0 and note!="" and timer<=0 and life.place not in ["home","night","bed","office","lobby"]: strip(note)

func dim() -> void:
	buttons.clear()
	draw_rect(SCREEN,Color("11253996"))

func clip(id: String, index: int, r: Rect2) -> void:
	var t := tex("clips/%s%02d" % [id,index])
	draw_texture_rect_region(t,r,Rect2(0,0,t.get_width(),t.get_width()*r.size.y/r.size.x))

func wash_cut() -> void:
	dim()
	paper(Rect2(216,111,848,474),26)
	clip("wash",clampi(2+int((duration-timer)*10),2,19),Rect2(236,131,808,352))
	icon("clean",Vector2(526,525),1.0)
	text_at("刷牙、洗脸",Vector2(640,523),23)
	box(Rect2(365,551,550,9),5,Color("e4d7c5"))
	box(Rect2(365,551,550*(1-timer/duration),9),5,PALETTE[2])

func boss() -> void:
	# Keep the conversation on the actual floor, with the manager and the bear in view.
	buttons.clear()
	paper(Rect2(153,226,672,328),30)
	disk(Vector2(218,289),39,Color("edcc95"),INK,2)
	draw_texture_rect_region(tex("hq/people/6"),Rect2(178,246,80,80),Rect2(64,56,112,111))
	text_at("老板的临时任务",Vector2(277,270),25,INK,HORIZONTAL_ALIGNMENT_LEFT)
	text_at("“%s”" % Life.SHIFTS[life.job_index()].request,Vector2(277,313),19,INK,HORIZONTAL_ALIGNMENT_LEFT)
	stroke([Vector2(186,349),Vector2(790,349)],Color("e4d2bd"),1.3)
	cta(Rect2(187,373,288,72),"回工位做","bonus","1",false,23)
	cta(Rect2(501,373,288,72),"找"+Life.TEAMS[life.partner_dept()],"team","2",true,22)
	text_at("40 分钟   奖金 +20   精力 −15",Vector2(331,487),18)
	text_at("15 分钟   社交 +18   精力 −3",Vector2(645,487),18)

func career_menu() -> void:
	dim()
	paper(Rect2(196,62,888,590),32)
	text_at("人才市场", Vector2(242,112),30,INK,HORIZONTAL_ALIGNMENT_LEFT)
	var tomorrow := life.work > 0 or life.flags.has("off")
	var timing := "明天生效" if tomorrow else "今天生效"
	text_at("转职%s，保留职级和加薪" % timing,Vector2(412,116),18,FAINT,HORIZONTAL_ALIGNMENT_LEFT)
	cta(Rect2(948,91,92,40),"返回","cancel","",true,17)
	for col in [["公司与岗位",243],["日薪",605],["精力消耗",716],["最早下班",824]]:
		text_at(col[0],Vector2(col[1],176),16,FAINT,HORIZONTAL_ALIGNMENT_LEFT if col[1]==243 else HORIZONTAL_ALIGNMENT_CENTER)
	for i in 3:
		var y := 201+118*i
		var current := i==life.job_index()
		var selected := i==life.next_job()
		var shift: Dictionary = Life.SHIFTS[i]
		var mark: Color = CAREER_COLORS[i]
		box(Rect2(226,y,828,106),19,Color("e8f5ed") if selected else Color("fffcf6"),TEAL if selected else Color("e5d2bc"),2)
		box(Rect2(242,y+21,6,64),3,mark)
		text_at(Life.JOB_NAME[i],Vector2(264,y+33),22,INK,HORIZONTAL_ALIGNMENT_LEFT)
		box(Rect2(418,y+16,60,32),16,mark)
		text_at(shift.role,Vector2(448,y+32),16,Color.WHITE)
		text_at(" · ".join(shift.tasks),Vector2(264,y+72),16,FAINT,HORIZONTAL_ALIGNMENT_LEFT)
		icon("coin",Vector2(577,y+52),0.79)
		text_at(str(life.offer(i)),Vector2(616,y+52),22,INK,HORIZONTAL_ALIGNMENT_CENTER,true)
		text_at("−%d" % (3*shift.energy),Vector2(716,y+52),20)
		text_at(life.finish_time(i),Vector2(824,y+52),20,INK,HORIZONTAL_ALIGNMENT_CENTER,true)
		if selected:
			text_at("在职" if current else "明日入职",Vector2(964,y+52),19,TEAL)
		else:
			cta(Rect2(894,y+27,140,49),"继续留任" if current else "转到这里","join%d" % i,"",current,18)
	text_at("日薪已含职级和加薪。精力按三项工作合计，临时任务另算。",Vector2(640,590),17,FAINT)

func report() -> void:
	dim()
	paper(Rect2(367,95,546,529),36)
	bear_frame("bear/front",Vector2(640,212),118,0.94)
	text_at("第 %d 天结束啦  ·  %s" % [life.day, life.rank_name()],Vector2(640,249),26)
	var job_line := ("周末休息  ·  松果商场集章 %d / 3"%mall.stamps(life)) if life.weekend() else life.job_name()
	if life.flags.has("pair_leave"): job_line = "今天请假  ·  不计工资"
	if life.flags.has("pair_early"): job_line = "提前下班  ·  不计工资"
	if life.next_job() != life.job_index(): job_line += "   ·   明天去"+Life.JOB_NAME[life.next_job()]
	text_at(job_line, Vector2(640,282),18,FAINT)
	var net: int = life.coins-life.morning_coins
	for i in 4:
		var y := 314+i*48
		icon(["clock","pc","coin","heart"][i],Vector2(445,y),0.88)
		var labels:=["上班打卡","今日工资","今日结余","小熊心情"]
		if life.weekend(): labels=["休息日","集章奖励","今日结余","小熊心情"]
		text_at(labels[i],Vector2(479,y),20,INK,0)
		var value: String = ["迟到了" if life.flags.has("late") else "准时",
			"+%d" % life.total_pay(), "%+d" % net, "美滋滋" if life.needs[4] >= 60 else "想放个假"][i]
		if life.weekend() and i==0: value=life.weekday()
		if life.weekend() and i==1: value="+%d"%(Mall.BONUS if life.flags.has("mall_bonus") else 0)
		text_at(value,Vector2(838,y),21,TEAL,2)
	cta(Rect2(447,516,386,69),"新的一天","next","E")

func pause_menu() -> void:
	dim()
	paper(Rect2(352,88,576,548),32)
	if confirming:
		text_at("重新开始游戏？",Vector2(640,250),30)
		text_at("这会清除小熊目前的天数、金币和进度。",Vector2(640,322),20)
		cta(Rect2(405,470,221,70),"取消","back","",true)
		cta(Rect2(654,470,221,70),"重新开始","reset")
	else:
		text_at("熊熊的模拟人生",Vector2(640,150),32)
		if life.place in ["office","lobby"]:
			text_at("9 点后到楼下要多排 12 分钟，迟到扣 10 金币。",Vector2(640,214),19)
			text_at("点同事或按 C 看同事录，聊兴趣、约午饭。",Vector2(640,262),19)
			text_at("同事求助可以跳过，开会和见老板属于当日任务。",Vector2(640,310),19)
			text_at("三项工作完成后，点电梯下楼。",Vector2(640,358),19)
		elif life.place=="mall":
			text_at("点店招走到门口，WASD 或方向键可以改道。",Vector2(640,214),19)
			text_at("坐扶梯换层，或在观光电梯里选楼层。",Vector2(640,262),19)
			text_at("二楼抓娃娃，三楼拍照。按 M 看导览和集章进度。",Vector2(640,310),18)
			text_at("一楼南门通往松果广场。",Vector2(640,358),19)
		elif life.place=="store":
			text_at("点地面或用方向键走，点商品可自动走近。",Vector2(640,214),19)
			text_at("书店可坐下翻页，买回家的书晚上还能读。",Vector2(640,262),19)
			text_at("影院先买票、检票，再走到座位观看。",Vector2(640,310),19)
			text_at("点出口回到来时的街道或商场楼层。",Vector2(640,358),19)
		elif life.place in ["home","night","bed"]:
			text_at("点地板走动，点家具自动走近并互动。",Vector2(640,214),19)
			text_at("WASD 或方向键可以随时改道，E 做右下角的事。",Vector2(640,262),19)
			text_at("做饭时依次用冰箱、砧板、灶台和餐桌。",Vector2(640,310),19)
			text_at("早上洗漱后从玄关出门，晚上点床结束一天。",Vector2(640,358),19)
		else:
			text_at("周末不打卡，松果商场集齐三枚章可以领奖。" if life.weekend() else "09:00 前到公司，完成三项工作后下班。",Vector2(640,214),19)
			text_at("M 开地图，B 租还电动车，每次骑行 2 金币。",Vector2(640,262),19)
			text_at("点乘地铁去最近的站，单程 3 金币。",Vector2(640,310),19)
			text_at("周末或下班按 C 约朋友，再按 C 道别。",Vector2(640,358),19)
		cta(Rect2(402,410,210,64),"重新开始","confirm","",true)
		cta(Rect2(636,410,242,64),"继续游戏","pause","E")
		cta(Rect2(402,492,476,68),"保存并退出","quit")

func draw_ui() -> void:
	header()
	if life.place in ["bed","home","night"]: flat.header(self)
	footer()
	if timer > 0:
		buttons.clear()
		if animation == "wash": wash_cut()
	elif life.place=="mall" and life.panel!="":
		mall.menu(self)
	elif life.panel in store.PANELS:
		store.menu(self)
	elif life.panel=="metro":
		city.metro_menu(self)
	elif life.panel=="atlas":
		city.atlas(self)
	elif life.panel=="outing":
		city.outing_menu(self)
	elif life.panel == "boss":
		boss()
	elif life.place=="office" and life.panel in Life.Colleagues.PANELS:
		hq.social_menu(self)
	elif life.panel == "jobs":
		career_menu()
	elif life.place == "report":
		report()
	if paused: pause_menu()
