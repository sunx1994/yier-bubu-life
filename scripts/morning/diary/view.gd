extends "res://scripts/morning/friday/view.gd"
const Log = preload("res://scripts/morning/diary/journal.gd")
const PINE := Color("235951")
const PINK := Color("b34e57")
const LINEN := Color("fffaeb")
const STITCH := Color("edc88c")

func bookmark(c) -> void:
	var rect := Rect2(182,535,184,46)
	var hot:bool = c.hit(rect,"log_open")
	c.box(rect,23,Color("266961") if hot else PINE,STITCH,2,4)
	c.icon("book",Vector2(209,558),.87)
	c.text_at("双熊日记",Vector2(273,558),19,LINEN)
	c.box(Rect2(326,545,25,26),7,Color("fff0c9"))
	c.text_at("J",Vector2(339,558),16,c.INK,1,true)
	var mode:String = c.diary.post_kind(c.life)
	if mode!="":
		var r := Rect2(900,535,213,46)
		var hover:bool = c.hit(r,"log_post")
		c.box(r,23,Color("ffdf8c") if hover else Color("ffefbc"),c.INK,2,5)
		stamp(c,Vector2(928,558+1.7*sin(c.elapsed*3.)),"star",.59)
		c.text_at("星星回信" if mode=="card" else "布布的星星邀约",Vector2(1026,558),19,c.INK)

func header(c) -> void:
	if c.breakfast.arrival=="diary":
		banner(c,"一起","去沙发翻日记  ·  Esc 取消","book")
	elif c.note_time>0 and c.note.begins_with("布布：") and (c.note.contains("小搭档") or c.note.contains("餐桌") or c.note.contains("松果商场") or c.note.contains("今天听你")) and c.phase==c.Phase.FREE:
		banner(c,"布布",c.note.trim_prefix("布布："),"heart")
	else: super.header(c)

func hug_close(c) -> String:
	if not c.evening.bedtime_hug and Log.level(Log.book(c.life))>=3: return "小搭档，再抱一会儿。"
	return super.hug_close(c)

func reading(c,s) -> void:
	var t:float = s.age if s.scene=="talk" else 4.
	var k := smoothstep(0.,1.1,t)
	var z := 1.+2.26*k
	var offset := (Vector2(640,284)-COUCH_CENTER)*k+COUCH_CENTER*(1.-z)
	c.lens = Transform2D(0.,Vector2.ONE*z,0.,offset.clamp(Vector2(1280,720)*(1.-z),Vector2.ZERO))
	c.local_frame()
	var night := night_light(c.life)
	backdrop(c,night)
	decorate(c,night,false)
	kitchen(c,night)
	guest(c)
	if t<1.14: sofa_pose(c,t)
	else:
		var f := 9.*smoothstep(1.14,2.18,t)
		if s.scene=="signed": f += 9.*smoothstep(0.,1.06,s.age)
		var h := FRAME*440./360.
		c.shadow(COUCH_CENTER+Vector2(0,49),212,43,.52)
		c.local_frame(COUCH_CENTER+Vector2(0,sin(c.elapsed*2.3)*.9),.036)
		c.draw_texture_rect(c.tex("morning/diary/read%02d"%roundi(f)),Rect2(-FRAME,-h*.5,FRAME*2.,h),false,WARM if night else Color.WHITE)
		c.lens = Transform2D.IDENTITY
		c.local_frame()
		if s.scene=="signed":
			var p := Vector2(640,337-188*smoothstep(0.,1.21,s.age))
			stamp(c,p,s.mark(),smoothstep(0.,.34,s.age)*(1.+.08*sin(c.elapsed*4.)))
	c.lens = Transform2D.IDENTITY
	c.local_frame()

func stamp(c,p:Vector2,sign:String,k:=1.) -> void:
	if k<=.01: return
	var edge := PINK if sign=="heart" else Color("c67a27")
	c.disk(p,30*k,LINEN,edge,2.4*k)
	c.draw_arc(p,25*k,0,TAU,48,edge,1.15*k,true)
	if sign=="heart": c.icon("heart",p,1.21*k,edge)
	else:
		var points := []
		for i in 10: points.append(p+Vector2.UP.rotated(i*TAU/10.)*(18. if i%2==0 else 9.)*k)
		c.polygon(points,c.GOLD)
		c.stroke(points+[points[0]],edge,1.8*k)

func snapshot(c,s,with_mark:=true) -> void:
	var panel := Rect2(159,226,424,238.5)
	var p := panel.get_center()
	c.box(panel.grow(11),5,Color.WHITE,Color("e0c095"),1,7)
	var base:Color = {"rain":Color("b0d6d8"),"care":Color("f2be97"),"bed":Color("687994"),"soup":Color("f1d4a9"),"hug":Color("ffc2b2")}.get(s.kind,Color("f7deba"))
	c.draw_rect(panel,base)
	for i in 8:
		for row in 4:
			c.draw_circle(panel.position+Vector2(19+51*i+14*(row%2),29+57*row),3,Color(1.,1.,1.,.35))
	if s.photo:
		c.draw_texture_rect(s.photo,panel,false)
	elif s.kind=="film":
		Log.Films.poster(c,s.data[0],p,424.)
	elif s.kind in ["breakfast","dinner","cafe"]:
		c.image_at("morning/breakfast/bubu4",p+Vector2(-89,80),185)
		c.image_at("morning/breakfast/yier4",p+Vector2(89,80),185)
		c.box(Rect2(p+Vector2(-78,40),Vector2(156,54)),26,Color("fff2d4"),Color("ce9366"),2,7)
		for side in [-1,1]:
			var plate := p+Vector2(34*side,68)
			if s.kind=="dinner": supper(c,plate,1.,1.55)
			elif s.kind=="breakfast": simple_meal(c,plate,1.,1.55)
			else: c.icon("cup",plate,1.2)
		c.icon("heart",p-Vector2(0,61),1.1)
	elif s.kind=="gift":
		c.mall.machine._plush(c,Log.Toys.TOYS.find(s.data[0]),p,-.12)
		c.icon("heart",p+Vector2(69,-61),1.1)
	else:
		var path := ""
		match s.kind:
			"nest": path = "diary/read09"
			"bento": path = "lunch/"+s.data[0]
			"rain": path = "rain/lean"
			"soup": path = "grocery/"+Log.Basket.pot(s.data)
			"care": path = "comfort/rest10" if s.data[2] else "comfort/quiet05"
			"hug": path = "hug13"
			"bed": path = "night/bed24"
		if path!="":
			var pic:Texture2D = c.tex("morning/"+path)
			var wh := pic.get_size()
			wh *= minf(397./wh.x,223./wh.y)
			c.shadow(p+Vector2(0,86),wh.x*.86,31,.34)
			c.draw_texture_rect(pic,Rect2(p-wh*.5,wh),false)
		else:
			portrait(c,true,p-Vector2(64,0),63)
			portrait(c,false,p+Vector2(64,0),63)
			c.icon("heart",p-Vector2(0,56),1.15)
			if s.kind in ["mall","river"]: c.text_at("原照片不在相册里了",p+Vector2(0,90),17)
	for side in [-1,1]:
		c.local_frame(p+Vector2(181*side,-118),side*.39)
		c.box(Rect2(-42,-12,84,24),2,Color("ffcc75df"))
		for a in 6: c.draw_circle(Vector2(-32+13*a,0),2,Color("fff7dc"))
		c.local_frame()
	if with_mark and s.mark()!="": stamp(c,p+Vector2(192,105),s.mark())

func journal_cover(c) -> void:
	c.draw_rect(c.SCREEN,Color("241b20a8"))
	c.box(Rect2(87,91,1106,530),31,PINE,Color("422d26"),3,17)
	c.box(Rect2(97,100,1086,508),24,Color("397465"),STITCH,2)
	for x in [109,641]:
		c.box(Rect2(x,119,530,476),16,Color("d9b080"),Color("a37553"),2)
		c.box(Rect2(x,114,530,476),16,Color("f2ddbb"),Color("cfa471"),1)
		c.box(Rect2(x,107,530,476),16,LINEN)
	for i in 9:
		var y := 146+i*50
		for side in [-1,1]: c.draw_circle(Vector2(640+side*15,y),6,Color("795c43"))
		c.box(Rect2(621,y-4,38,9),4,Color("b87334"))
		c.box(Rect2(621,y-5,38,7),3,STITCH,Color("b98a56"),1)
	c.polygon([Vector2(1030,574),Vector2(1063,574),Vector2(1063,631),Vector2(1046,619),Vector2(1030,631)],Color("db7064"))

func spread(c,s) -> void:
	journal_cover(c)
	c.text_at("我们一起生活的这一周",Vector2(640,50),33,LINEN)
	c.icon("book",Vector2(440,50),1.27)
	c.icon("heart",Vector2(841,50),1.)
	c.text_at("第 %d 周"%((s.week()-1)/7+1),Vector2(202,49),22,LINEN)
	for i in [-1,1]:
		var target:int = s.week()+7*i
		if target<maxi(1,Log.monday(c.life.day)-7*(Log.ARCHIVE-1)) or target>c.life.day: continue
		var p := Vector2(202+i*77,49)
		var hot:bool = c.hit(Rect2(p-Vector2(23,23),Vector2(46,46)),"log_prev" if i<0 else "log_next")
		c.disk(p,20,c.GOLD if hot else c.CREAM,c.INK,2)
		c.icon("left" if i<0 else "right",p,.82)
	c.cta(Rect2(1020,24,164,46),"合上日记","log_close","",true,19)
	for i in 7:
		var d:int = s.week()+i
		var r := Rect2(140+67*i,132,60,58)
		var selected:bool = d==s.day
		var has:bool = s.j.days.has(d)
		var hot:bool = d<=c.life.day and c.hit(r,"log_day"+str(i))
		c.box(r,14,PINE if selected else (Color("ffe3b2") if hot else Color("f6e9d2")))
		var center := r.get_center()
		var ink:Color = LINEN if selected else (PINE if has else Color("ad9275"))
		c.text_at(s.WEEK[i],center-Vector2(0,7),18,ink)
		if s.j.marks.has(d): stamp(c,center+Vector2(0,14),"star" if "star" in s.j.marks[d].values() else "heart",.31)
		elif has: c.draw_circle(center+Vector2(0,14),3.7,c.GOLD if selected else c.TEAL)
		else: c.text_at("·",center+Vector2(0,14),15,ink)
	if s.kind!="":
		snapshot(c,s)
		c.text_at("第 %d 天   ·   %d / %d"%[s.day,s.kinds.find(s.kind)+1,s.kinds.size()],Vector2(267,529),20,c.FAINT)
		if s.kinds.size()>1: c.cta(Rect2(375,503,211,45),"当天另一件事","log_other","",true,18)
		c.text_at(s.words[0],Vector2(903,168),31,PINE)
		c.stroke([Vector2(717,199),Vector2(1094,199)],STITCH,2.)
		for i in 2:
			var y := 251+115*i
			portrait(c,i==1,Vector2(730,y),25)
			c.text_at("一二" if i==0 else "布布",Vector2(772,y),21,PINK if i==0 else PINE,0)
			c.text_at(s.words[1+i],Vector2(709,y+51),21,c.INK,0)
			c.stroke([Vector2(703,y+76),Vector2(1106,y+76)],Color("eadbc2"),1.5)
		var hint := "布布挑了这页，想和你一起读。" if s.picked else "到沙发上，把这一页读给彼此听。"
		if s.mark()!="": hint = "贴了爱心  ·  我喜欢这一刻。" if s.mark()=="heart" else "画了星星  ·  下次还想一起。"
		c.text_at(hint,Vector2(901,472),18,PINK)
		if s.link_day:
			c.cta(Rect2(690,505,205,50),"星星回信","log_link","",false,20)
			c.cta(Rect2(912,505,198,50),"一起重温","log_read","E",true,19)
		else: c.cta(Rect2(763,505,278,50),"一起重温" if s.mark()!="" else "一起读这页","log_read","E",false,21)
	else:
		c.draw_texture_rect(c.tex("morning/diary/read18"),Rect2(170,241,408,249),false)
		c.text_at("这一页还空着",Vector2(909,277),29,PINE)
		c.text_at("一起吃顿饭，或是抱一抱。",Vector2(909,342),22)
		c.text_at("做过的小事，会留在那天的日记里。",Vector2(909,387),21)
	var level := Log.level(s.j)
	c.text_at("写了 %d 天   ·   %s"%[s.count_week(),Log.STAGES[level]],Vector2(312,666),22,LINEN)
	if level>0 and s.j.days.size()>1: c.cta(Rect2(613,638,229,49),"让布布挑一页","log_choose","",true,19)
	c.cta(Rect2(866,638,289,49),"布布写给你的信","log_letter","",false,20)
	if s.turn>0: c.draw_rect(Rect2(658,108,501,472),Color(1,.97,.86,.54*s.turn/.28))


func letter(c,s) -> void:
	c.draw_rect(c.SCREEN,Color("211520b0"))
	c.local_frame(Vector2(640,343),-.042)
	c.box(Rect2(-408,-261,816,522),23,PINE,STITCH,3,12)
	c.local_frame()
	c.paper(Rect2(238,73,804,542),19,LINEN)
	for i in 9: c.stroke([Vector2(314,203+43*i),Vector2(968,203+43*i)],Color("eadac2"),1.4)
	c.box(Rect2(545,56,193,33),3,Color("edaf75df"))
	portrait(c,true,Vector2(945,143),39)
	c.icon("heart",Vector2(984,115),.78)
	var level := Log.level(s.j)
	var made:Dictionary = s.j.plans.get(s.week(),{})
	var pending := Log.pending(s.j,c.life.day)
	var count:int = s.count_week()
	c.text_at("给一二" if level<2 else "给我的小搭档，一二",Vector2(312,148),32,PINE,0)
	var names := []
	var marked := []
	var shared := {}
	for i in 7:
		var d:int = s.week()+i
		for k in Log.ORDER:
			if not s.j.days.get(d,{}).has(k): continue
			var title:String = s.story(k,s.j.days[d][k])[0]
			if title not in names: names.append(title)
			if s.j.marks.get(d,{}).has(k):
				shared[k] = s.j.days[d][k]
				if title not in marked: marked.append(title)
	var picks := marked.duplicate()
	for title in names:
		if title not in picks: picks.append(title)
	var lines := ["一页空白也好。我们可以慢慢写。","想好第一件小事了吗？"]
	if count>0:
		lines = ["这周，我们把 %d 天的小事写进了日记。"%count,"我还记得那一页，%s。"%picks[0]]
		if count==7: lines[0] = "从周一到周日，每一天都有我们俩。"
		if picks.size()>1: lines[1] = "翻到%s，又想起%s。"%[picks[0],picks[1]]
		if shared.has("film") and shared.film[1]=="both" and shared.has("cafe") and shared.cafe[1]:
			lines[1] = "爆米花一人一颗，蛋糕一人一半。你那半甜吗？"
		elif shared.has("rain") and shared.has("care"):
			lines[1] = "下雨时你偏过来的伞，累的时候你借我的肩膀，我都记得。"
		elif shared.has("soup") and shared.has("bento"):
			lines[1] = "我装的便当，还有咱俩煮的%s。"%Log.Basket.recipe(shared.soup)
	lines.append(["你来选一页，我们在沙发上一起读吧。","下次，让我来挑一页给你读。","我想叫你小搭档。我们很合拍，对吧？","小搭档，和你约好的事，我会一直记得。"][level])
	if not made.is_empty():
		if made.done: lines.append("第 %d 天，我们真的做到了。"%made.done)
		else: lines.append("把这件事写在下一页，好不好？")
	elif not pending.is_empty(): lines.append("等你有空，我们就"+Log.WISH[pending.goal]+"吧。")
	elif s.can_plan(c.life): lines.append("明天早上，我们做点什么呢？")
	elif count<3: lines.append("小事多了，就能一起约好下一件事啦。")
	elif s.week()<Log.monday(c.life.day): lines.append("有空就回来看看这几页吧。")
	else: lines.append("把喜欢的两天贴上记号，好不好？")
	for i in lines.size(): c.text_at(lines[i],Vector2(317,225+i*43),22,c.INK,0)
	c.text_at("布布",Vector2(905,404),23,PINK)
	c.icon("heart",Vector2(951,405),.76)
	var goal := ""
	if not made.is_empty(): goal = ("已兑现   ·   " if made.done else "约好了   ·   ")+Log.WISH[made.goal]
	elif not pending.is_empty(): goal = "上次约好   ·   "+Log.WISH[pending.goal]
	elif s.can_plan(c.life): goal = "给明天留个小约定"
	elif s.week()<Log.monday(c.life.day): goal = "这封信，留在我们一起度过的那一周"
	else: goal = "这一周写满 3 天，和布布一起标记两个不同的日子"
	c.box(Rect2(302,455,675,62),15,Color("f9e2bd"))
	c.text_at(goal,Vector2(640,485),21,PINE)
	c.text_at("第 %d 周    ·    %s"%[(s.week()-1)/7+1,Log.STAGES[level]],Vector2(640,556),20,PINK)
	if s.can_plan(c.life):
		c.cta(Rect2(221,635,264,53),Log.WISH.breakfast,"log_breakfast","",false,20)
		c.cta(Rect2(508,635,264,53),Log.WISH.hug,"log_hug","",false,20)
		c.cta(Rect2(795,635,264,53),"再想一想","log_close","",true,20)
	else: c.cta(Rect2(491,635,298,53),"回到日记","log_close","",false,20)

func diary_controls(c,s) -> void:
	if s.scene=="postcard":
		postcard(c,s)
		return
	if s.scene=="invitation":
		star_invite(c,s)
		return
	if s.scene=="pages":
		spread(c,s)
		return
	if s.scene in ["letter","promise"]:
		letter(c,s)
		return
	c.box(Rect2(408,20,464,48),23,PINE,STITCH,2)
	c.text_at(s.WEEK[(s.day-1)%7]+"    ·    "+s.words[0],Vector2(640,44),21,LINEN)
	var signed:bool = s.scene=="signed"
	var brown:bool = s.age>=2.48 if not signed else s.age>=1.6
	var text:String = s.words[3] if brown else s.words[1]
	if signed:
		if brown:
			text = "下次轮到我来挑一页啦。"
			if Log.level(s.j)>=2: text = "小搭档，以后也一起写吧。我给你留了封信。"
		else: text = "给这一刻贴颗心吧。" if s.mark()=="heart" else "画颗星星，下次还要一起。"
	c.paper(Rect2(155,531,970,148),25)
	portrait(c,brown,Vector2(225,573),28)
	c.text_at("布布" if brown else "一二",Vector2(286,573),21,PINE)
	c.text_at(text,Vector2(677,573),23)
	if brown and s.mark()=="":
		c.cta(Rect2(221,609,264,48),"贴颗爱心","log_heart","",false,20)
		c.cta(Rect2(508,609,264,48),"画颗星星","log_star","",true,20)
		c.cta(Rect2(795,609,264,48),"先不贴","log_close","",true,20)
	else: c.cta(Rect2(503,609,274,48),"回到日记","log_close","",true,19)

# The two prints reuse the exact illustration or album image on each diary page.
func star_print(c,page:Dictionary,at:Vector2,tilt:float,scale:float) -> void:
	var original:Transform2D = c.lens
	c.lens = original*Transform2D(tilt,Vector2.ONE*scale,0.,at)
	c.local_frame()
	c.box(Rect2(-232,-144,464,330),11,Color("fffef6"),Color("d9b580"),2,9)
	c.lens = c.lens.translated_local(-Vector2(371,345.25))
	c.local_frame()
	snapshot(c,page,false)
	c.lens = c.lens.translated_local(Vector2(371,345.25))
	c.local_frame()
	c.text_at("第 %d 天"%page.day,Vector2(-167,156),19,PINK)
	c.text_at(Log.Stars.caption(page.kind,page.data),Vector2(43,156),21,PINE)
	c.lens = original
	c.local_frame()

func star_hint(c,page:Dictionary,t:float) -> void:
	var k := smoothstep(.18,.85,t)
	if k==0.: return
	var pos := Vector2(249,223-320*(1.-k))
	star_print(c,page,pos,-.092,.68)
	stamp(c,pos+Vector2(141,-101),"star",.96)
	c.box(Rect2(pos+Vector2(-115,150),Vector2(230,43)),21,PINE,STITCH,2,5)
	c.text_at("还记得那颗星星吗？",pos+Vector2(0,171),19,LINEN)

func star_invite(c,s) -> void:
	c.draw_rect(c.SCREEN,Color("142633a8"))
	c.paper(Rect2(113,129,1054,453),31,LINEN)
	var page:Dictionary = s.prints[0]
	star_print(c,page,Vector2(381,332+32*(1.-smoothstep(0.,.42,s.age))),-.07,.91)
	stamp(c,Vector2(568,195),"star",1.1)
	portrait(c,true,Vector2(876,222),49)
	c.text_at("布布翻到了那颗星星",Vector2(879,308),28,PINE)
	c.text_at(Log.Stars.invite(page.kind,page.data),Vector2(879,376),21,c.INK)
	c.cta(Rect2(667,458,201,54),"好呀","log_yes","",false,21)
	c.cta(Rect2(887,458,201,54),"今天不了","log_no","",true,20)

func postcard(c,s) -> void:
	var link:Dictionary = s.j.links[s.link_day]
	var a:Dictionary = s.prints[0]
	var b:Dictionary = s.prints[1]
	var signed:bool = link.reply!=""
	var t:float = 1. if signed else smoothstep(0.,.55,s.age)
	c.draw_rect(c.SCREEN,Color("142537d5"))
	c.box(Rect2(84,38,1112,637),32,PINE,Color("e1be87"),3,10)
	c.paper(Rect2(96,50,1088,613),26,LINEN)
	for i in 11:
		c.disk(Vector2(96,93+51*i),7,Color("274f48"),Color("dbc29b"),1.)
		c.disk(Vector2(1184,93+51*i),7,Color("274f48"),Color("dbc29b"),1.)
	for i in 29: c.draw_line(Vector2(159+33*i,123),Vector2(178+33*i,123),STITCH,2.)
	c.text_at("星 星 回 信",Vector2(640,91),31,PINE)
	c.text_at("那天画下的星星",Vector2(341,93),18,c.FAINT)
	c.text_at("隔了 %d 天，又在一起"%(b.day-a.day),Vector2(937,93),18,c.FAINT)
	star_print(c,a,Vector2(369-60*(1.-t),290),-.044-.1*(1.-t),.94)
	star_print(c,b,Vector2(911+60*(1.-t),290),.044+.1*(1.-t),.94)
	var trail := []
	for i in 21:
		var u := float(i)/20.
		trail.append(Vector2(571+138*u,316-37*sin(u*PI)))
	c.stroke(trail,Color("dc963a"),3.5)
	stamp(c,Vector2(640,279),"star",1.24*t)
	c.box(Rect2(153,493,974,73),28,Color("faeacb"))
	portrait(c,true,Vector2(204,529),27)
	c.text_at("布布",Vector2(259,529),19,PINE)
	var line := "这两页放在一起，你想把爱心贴在哪一页？"
	if signed:
		line = Log.Stars.reply(link.kind,a.data,b.data,link.reply)
		stamp(c,Vector2(552 if link.reply=="then" else 1094,429),"heart",smoothstep(0.,.35,s.age))
	c.text_at(line,Vector2(687,529),22,c.INK)
	if signed:
		c.text_at("一二把爱心贴在了第 %d 天"%(a.day if link.reply=="then" else b.day),Vector2(475,608),21,PINK)
		c.cta(Rect2(703,583,245,49),"收好回信","log_close","",false,20)
	elif t>=1.:
		c.cta(Rect2(207,584,270,49),"第 %d 天  ·  那时"%a.day,"log_then","",false,21)
		c.cta(Rect2(505,584,270,49),"第 %d 天  ·  后来"%b.day,"log_now","",false,21)
		c.cta(Rect2(803,584,270,49),"等会儿再写","log_close","",true,20)
