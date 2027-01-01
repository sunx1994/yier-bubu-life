extends RefCounted
const INK := Color("183e52")
const CREAM := Color("fffae9")
const MINT := Color("aaf5da")
const SUB := ["缓坡 · 132 米","林间弯道 · 222 米","三段跳台 · 306 米"]

static func lobby(c,s) -> void:
	c.paper(Rect2(24,459,1232,239),25)
	for i in 4:
		c.cta(Rect2(46+i*192,476,177,41),s.CREW[i]+" · "+s.ROLES[i],"ski_npc"+str(i),"",i!=s.guest,17)
	c.cta(Rect2(830,476,171,41),"自由滑" if not s.race else "三人竞速","ski_race","R",true,17)
	c.cta(Rect2(1018,476,201,41),s.NAMES[s.lead]+"出场","ski_swap","Tab",true,17)
	var msg:String = "找雪友聊聊，或选条雪道直接出发。今日雪票已含在缆车票里。"
	if s.guest>=0 and s.hint!="": msg = s.CREW[s.guest]+"   ·   "+s.hint
	c.text_at(msg,Vector2(55,549),19,INK,0)
	c.text_at(("引导  " if s.guide else "")+("松果  " if s.quest else "")+("板蜡  " if s.wax else ""),Vector2(1180,549),16,c.TEAL,2)
	for i in 3:
		var p := Vector2(46+i*287,576)
		var r := Rect2(p,Vector2(274,99))
		var hot:bool = c.hit(r,"ski_"+str(i))
		var selected:bool = s.course==i or hot
		var col := Color(s.COLOR[i])
		c.box(r,18,col if selected else CREAM,col,2,3)
		var fg := CREAM if selected else col
		c.text_at(str(i+1)+"   "+s.TITLES[i],p+Vector2(137,23),20,fg)
		c.text_at(SUB[i],p+Vector2(137,52),16,fg)
		var ms:int = s.records.best[i*2+s.lead]
		c.text_at(("最佳 %.2f 秒"%(ms*.001) if ms else "等待首赛")+"  ·  %d 冠"%s.records.wins[i],p+Vector2(137,77),15,fg)
	c.cta(Rect2(926,582,291,83),"开始比赛" if s.race else "一起出发","ski_go","E",false,23)

static func draw(c,s,v) -> void:
	c.draw_texture_rect(v.get_texture(),c.SCREEN,false)
	var in_run:bool = s.mode=="ski"
	var name:String = "白杉雪山    /    雪友小屋" if s.mode=="lobby" else s.TITLES[s.course]+"    /    "+("竞速" if s.race else "自由滑")
	c.box(Rect2(24,24,343,50),24,INK,CREAM,1)
	c.text_at(name,Vector2(195,49),21,CREAM)
	c.cta(Rect2(1072,22,181,50),"回山顶" if s.mode=="lobby" else "回小屋","ski_back","K",true,18)
	if s.mode=="lobby":
		lobby(c,s)
		return
	var r = s.riders[s.lead]
	c.cta(Rect2(905,22,151,50),"合影","ski_snap","C",true,18)
	if in_run:
		c.box(Rect2(1051,97,199,122),20,INK)
		c.text_at("%02d   km/h"%roundi(r.speed*3.6),Vector2(1150,126),25,c.GOLD)
		c.text_at("%d / %d 米"%[int(r.d),int(s.DIST[s.course])],Vector2(1150,160),18,CREAM)
		c.text_at("松果 %d   旗门 %d"%[s.collected.size(),r.gates],Vector2(1150,192),16,MINT)
		c.box(Rect2(384,25,282,48),23,INK)
		var place:String = "第 %d 名"%s.place() if s.race else "领滑"
		c.text_at("%s %s   %.2f 秒"%[s.NAMES[s.lead],place,s.clock],Vector2(525,49),18,CREAM)
		if s.countdown>0.:
			c.disk(Vector2(640,247),49,INK,CREAM,3)
			c.text_at(str(ceili(s.countdown)),Vector2(640,244),47,c.GOLD)
		c.box(Rect2(24,638,1232,61),24,INK)
		c.text_at("A / D 转弯    W 加速    S 刹车    Shift 俯冲    空格 跳跃",Vector2(49,668),18,CREAM,0)
		if not s.race: c.cta(Rect2(655,648,173,40),"换人","ski_swap","Tab",true,16)
		c.cta(Rect2(845,648,172,40),"镜头","ski_view","V",true,16)
		c.cta(Rect2(1036,648,194,40),"起跳","ski_jump","",false,17)
	else:
		c.paper(Rect2(39,534,1202,155),24)
		var result:String = "第 %d 名"%s.rank if s.race else "一起冲线"
		c.text_at("%s   ·   %s    %.2f 秒    %s"%[s.NAMES[s.lead],result,r.time,"个人新纪录！" if s.improved else ""],Vector2(74,575),24,INK,0)
		var report:String = "旗门 %d / %d    松果 %d    腾空 %d 次    摔倒 %d 次"%[r.gates,s.gates.size(),s.collected.size(),r.launches,r.falls]
		c.text_at(report,Vector2(74,619),18,c.TEAL,0)
		var line:String = "布布  ·  你看，雪地里留了两排脚印！"
		if s.race: line = "赤豆  ·  下次我可不让你啦！" if s.rank==1 else "赤豆  ·  过旗门后压低重心，再比一场吧！"
		if s.quest: line = "泡泡  ·  谢谢你们！我给小雪人装上松果扣子啦。" if s.collected.size()>=3 else "泡泡  ·  还差 %d 颗，我们再试一次吧。"%(3-s.collected.size())
		c.text_at(line,Vector2(74,658),18,INK,0)
		c.cta(Rect2(929,576,266,68),"再滑一趟","ski_go","E",false,20)
	if s.notice>0.:
		c.box(Rect2(502,99,276,41),19,INK)
		c.text_at(s.shout,Vector2(640,120),17,CREAM)
	if v.flash>0.: c.draw_rect(c.SCREEN,Color(1.,1.,1.,v.flash*3.4))
