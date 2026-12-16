extends "res://scripts/world.gd"

const LABEL := {
	"wake":"起床", "snooze":"再睡一会", "wash":"去洗漱", "breakfast":"吃早餐", "out":"出门上班",
	"cafe":"进咖啡店", "enter":"坐下开工", "coffee":"喝咖啡", "bread":"吃面包", "work":"工作中",
	"rest":"歇一会", "chat":"聊聊天", "lunch":"吃午饭", "leave":"走出公司",
	"return":"回家", "dinner":"吃晚饭", "play":"玩游戏", "sleep":"睡觉", "next":"新的一天",
	"park":"公园里", "snack":"买饭团", "soap":"买香皂", "plant":"摆绿植", "scarf":"戴围巾", "lamp":"摆台灯",
	"event":"今日小事", "greet":"打招呼"
}

func header() -> void:
	paper(Rect2(26,22,250,64),30)
	icon("moon" if life.minutes>=1080 else "sun",Vector2(65,54),1.02)
	var time_text := acting.work_clock(life.minutes,duration-timer) if animation=="work" else life.clock()
	text_at(time_text,Vector2(136,54),30,INK,1,true)
	stroke([Vector2(187,41),Vector2(187,67)],Color("d9c4ae"),2)
	text_at("第 %d 天" % life.day,Vector2(230,53),18)
	paper(Rect2(971,25,139,57),28)
	icon("coin",Vector2(1005,54),1)
	text_at(str(life.coins),Vector2(1059,53),25,INK,1,true)
	for i in 2:
		var r := Rect2(1124+i*73,25,57,57)
		var hot := hit(r,"mute" if i==0 else "pause")
		paper(r,28,Color("ffedc0") if hot else CREAM)
		icon(("mute" if life.muted else "sound") if i==0 else "pause",r.get_center(),1.09)

func footer() -> void:
	paper(Rect2(26,603,987,92),29)
	disk(Vector2(82,648),36,Color("f6d79d"),Color("ab805e"),2.6)
	var portrait := Rect2(45,611,74,70)
	var face_uv := Rect2(12,-31,296,280) if life.hat else Rect2(32,0,256,242)
	var inner := face_uv.intersection(Rect2(0,0,320,320))
	var factor := portrait.size/face_uv.size
	draw_texture_rect_region(tex("bear/front"),Rect2(portrait.position+(inner.position-face_uv.position)*factor,inner.size*factor),inner)
	clothes("bear/front",portrait,face_uv)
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
	var id: String = life.primary()
	var caption: String = LABEL.get(id,"")
	if id == "guide": caption = "往家走" if life.flags.has("off") else "去公司"
	if id == "work": caption = life.work_name()
	if life.panel == "cafe":
		paper(Rect2(1032,604,222,89),28)
		text_at("选好了再离开",Vector2(1143,648),20)
	elif life.panel == "mart":
		paper(Rect2(1032,604,222,89),28)
		text_at("挑一件带回家",Vector2(1143,648),20)
	elif life.panel == "snackbar":
		paper(Rect2(1032,604,222,89),28)
		text_at("现做现卖",Vector2(1143,648),20)
	elif life.panel == "cloth":
		paper(Rect2(1032,604,222,89),28)
		text_at("可以换上身",Vector2(1143,648),20)
	elif timer > 0:
		var r := Rect2(1032,604,222,89)
		paper(r,28)
		var task: String = life.work_name() if animation=="work" else LABEL.get(animation,"稍等一下")
		text_at(task,Vector2(1143,636),21)
		box(Rect2(1058,662,170,9),5,Color("e4d7c5"))
		box(Rect2(1058,662,170*(1-timer/maxf(duration,0.01)),9),5,TEAL)
	else:
		cta(Rect2(1032,604,222,88),caption,id,"E",false,26)
	if note_time>0 and note!="" and timer<=0: strip(note)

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
	dim()
	paper(Rect2(288,54,704,608),32)
	var n := mini(int(elapsed*11)%18,7)
	if dressed():
		# The original two-shot has baked-in pyjamas. Show the manager and the
		# player's own reaction side by side, even after loading a saved choice.
		acting.load_work_frames()
		var frame := 14+int(elapsed*9)%10
		var crop := Rect2(204,0,690,612)
		var slot := Rect2(312,79,324,288)
		if not acting.frames.is_empty():
			draw_texture_rect_region(acting.frames[frame],slot,crop)
			clothes("close/%02d"%frame,slot,crop)
		else:
			paint_bear("sit",Vector2(474,364),282)
		draw_texture_rect_region(tex("clips/boss%02d"%n),Rect2(644,79,324,288),Rect2(450,0,444,395))
	else:
		clip("boss",n,Rect2(312,79,656,288))
	text_at("老板的临时任务",Vector2(640,408),27)
	text_at("“周报里还差一张图，下班前能补上吗？”",Vector2(640,453),20,FAINT)
	cta(Rect2(332,502,294,74),"自己加把劲","bonus")
	cta(Rect2(654,502,294,74),"找同事帮忙","team","",true)
	text_at("奖金 +20    精力 −15",Vector2(479,615),18)
	text_at("社交 +18    精力 −3",Vector2(801,615),18)

func shop_menu() -> void:
	if note_time>0 and note!="": strip(note)

func mart_menu() -> void:
	if note_time>0 and note!="": strip(note)

func report() -> void:
	dim()
	paper(Rect2(367,95,546,529),36)
	bear_frame("bear/front",Vector2(640,212),118,0.94)
	text_at("第 %d 天结束啦  ·  %s" % [life.day, life.rank_name()],Vector2(640,249),26)
	var net: int = life.coins-life.morning_coins
	for i in 4:
		var y := 314+i*48
		icon(["clock","pc","coin","heart"][i],Vector2(445,y),0.88)
		text_at(["上班打卡","今日工资","今日结余","小熊心情"][i],Vector2(479,y),20,INK,0)
		var value: String = ["迟到了" if life.flags.has("late") else "准时",
			"+%d" % life.total_pay(), "%+d" % net, "美滋滋" if life.needs[4] >= 60 else "想放个假"][i]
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
		text_at("打工熊的一天",Vector2(640,150),32)
		text_at("09:00 前到公司，完成三项工作后下班。",Vector2(640,214),19)
		text_at("往西走有服装店、小吃店和花店。",Vector2(640,262),19)
		text_at("路口有红绿灯，红灯时汽车会停下。",Vector2(640,310),19)
		text_at("靠近路人可以打招呼，天气按天数变化。",Vector2(640,358),19)
		cta(Rect2(402,410,210,64),"重新开始","confirm","",true)
		cta(Rect2(636,410,242,64),"继续游戏","pause","E")
		cta(Rect2(402,492,476,68),"保存并退出","quit")

func draw_ui() -> void:
	header()
	footer()
	if timer > 0:
		buttons.clear()
		if animation == "wash": wash_cut()
	elif life.panel == "cafe":
		shop_menu()
	elif life.panel == "mart":
		mart_menu()
	elif life.panel == "boss":
		boss()
	elif life.place == "report":
		report()
	if paused: pause_menu()
