extends RefCounted
const Deed = preload("res://scripts/morning/villa/deed.gd")
const DARK := Color("193f43f5")

static func draw(c,p,v) -> void:
	c.draw_texture_rect(v.get_texture(),c.SCREEN,false)
	if v.fade>0.: c.draw_rect(c.SCREEN,Color(1.,.944,.814,v.fade*2.75))
	var name:String = Deed.NAMES[p.pick]
	var tour:bool = p.mode=="tour"
	var dialog:bool = p.mode in ["confirm","bank"]
	var live:bool = p.mode=="live"
	c.box(Rect2(25,23,325,51),23,DARK,c.CREAM,1)
	c.text_at(name+"    ·    "+("看房" if tour or dialog else ("我的家" if live else "搬家"))+"    "+c.life.clock(),Vector2(187,48),20,c.CREAM)
	if not dialog and not p.stairs:
		c.cta(Rect2(835,25,158,46),"全景" if p.near else "近景","villa_view","V",true,18)
		c.cta(Rect2(1008,25,244,46),"回起居室" if live else ("下次再搬" if p.data.signed else "结束看房"),"villa_back","K",true,18)
	if p.stairs:
		c.paper(Rect2(395,610,490,61),24)
		c.text_at("布布  ·  走吧，去楼上读书！" if p.stairs==1 else "一二  ·  慢一点，楼下的可可还热着。",Vector2(640,641),19,c.INK)
		c.draw_activity_pause()
		return
	if live or tour:
		if p.room!=0:
			c.cta(Rect2(1047,454,183,48),"一起上楼" if p.room==1 else "一起下楼","villa_stairs","G",true,18)
		for j in 3:
			c.cta(Rect2(26,172+j*61,161,46),Deed.ROOMS[j],"villa_"+["yard","hall","loft"][j],str(j+1),p.room!=j,17)
		c.box(Rect2(382,26,279,45),22,DARK)
		c.text_at("WASD  双熊同行   ·   1–3  换区域",Vector2(522,49),16,c.CREAM)
	if dialog:
		c.dim()
		c.paper(Rect2(304,143,672,421),32)
		var bill:Vector2i = p.due(c)
		var bank:bool = p.mode=="bank"
		c.text_at("新家存钱罐" if bank else "签下我们的新家",Vector2(640,202),30)
		c.text_at("%s    ·    %d 币    /    已存 %d 币"%[name,Deed.COST[p.pick],p.data.fund],Vector2(640,258),22,c.TEAL)
		c.box(Rect2(386,295,508,16),8,Color("ebd6b8"))
		var w:float = 508.*minf(1.,float(p.data.fund)/Deed.COST[p.pick])
		if w>0: c.box(Rect2(386,295,w,16),8,c.TEAL)
		c.text_at("一二有 %d 币    ·    布布有 %d 币"%[c.life.coins,c.shift.money] if bank else "还需一二付 %d 币    ·    布布付 %d 币"%[bill.x,bill.y],Vector2(640,353),21)
		var tip := "每次从一二的钱包存入至多 20 币，可以全部取回。" if bank else "签约扣款后不退，可稍后搬入。家具和收藏一起带走。"
		if not bank and p.data.fund>Deed.COST[p.pick]: tip = "多存的 %d 币退回一二，签约后不可反悔。"%(p.data.fund-Deed.COST[p.pick])
		c.text_at(p.hint if p.hint!="" else tip,Vector2(640,410),18,c.TEAL)
		c.cta(Rect2(340,463,174,55),"返回","villa_back","K",true,18)
		if bank: c.cta(Rect2(530,463,186,55),"全部取回","villa_refund","R",true,18)
		c.cta(Rect2(730,463,209,55),"存入房款" if bank else "确认购买","villa_go","E",false,19)
	else:
		c.paper(Rect2(25,601,1230,95),26)
		var line:String
		var action:String
		if tour:
			line = ["布布  ·  喜欢这棵桃树！我们在院子里种花吧。","布布  ·  壁炉旁边，刚好能放下两杯可可。","布布  ·  阁楼留给我们读书，窗外还有风景。"][p.room]
			if p.room==0 and p.pick==1: line = "布布  ·  这边有松林，窗台也能种花。"
			c.text_at("%d 币   ·   已存 %d   ·   一二 %d   /   布布 %d"%[Deed.COST[p.pick],p.data.fund,c.life.coins,c.shift.money],Vector2(60,664),17,c.TEAL,0)
			c.cta(Rect2(648,618,172,55),"换一套","villa_next","Tab",true,17)
			c.cta(Rect2(834,618,172,55),"存钱罐","villa_bank","B",true,18)
			action = "买下这套"
		elif live:
			line = ["布布  ·  今天的花圃交给我们吧。","布布  ·  坐一会儿，我给你煮杯可可。","布布  ·  我翻书，你来讲故事，好吗？"][p.room]
			action = Deed.TASKS[p.room]
			if p.data[Deed.DATES[p.room]]==c.life.day: action = "今日已完成"
			c.text_at("第 %d 天搬入   ·   花圃 %d / 3   ·   %s %d 分钟"%[p.data.moved,p.data.flowers,Deed.TASKS[p.room],Deed.TIMES[p.room]],Vector2(60,664),17,c.TEAL,0)
			c.cta(Rect2(835,618,171,55),"合影","villa_photo","C",true,18)
		elif p.mode=="pack":
			line = "布布  ·  钥匙拿到啦！家具、玩偶、合影，一样都不能少。"
			action = "打包行李"
		elif p.mode=="boxes":
			line = "一二  ·  相框装进箱子了，咱们一人一箱。搬家要 60 分钟，入住后停付旧房租。"
			action = "搬进新家"
		else:
			line = "布布  ·  搬家车到啦！慢一点，小心我们的相框。"
		c.text_at(p.hint if p.hint!="" else line,Vector2(60,629 if tour or live else 648),19,c.INK,0)
		if action!="": c.cta(Rect2(1020,618,211,55),action,"villa_go","E",false,19)
	if v.flash>0.: c.draw_rect(c.SCREEN,Color(1.,1.,1.,v.flash*3.5))
	c.draw_activity_pause()
