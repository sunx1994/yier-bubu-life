extends RefCounted
const S = preload("res://scripts/morning/dreams/studio.gd")
const DARK := Color("183e40f5")
const RUST := Color("ae4c32")

static func button(c,x:int,y:int,w:int,title:String,id:String,key:String,light:=true) -> void:
	c.cta(Rect2(x,y,w,45),title,"dream_"+id,key,light,17)

static func draw(c,s,v) -> void:
	c.draw_texture_rect(v.get_texture(),c.SCREEN,false)
	var l = c.life
	var n:int = s.who
	var d:Dictionary = s.data
	var job:int = s.role()
	var desk:bool = s.mode=="desk"
	c.box(Rect2(24,25,634,47),22,DARK,c.CREAM,1)
	c.text_at("梦想工坊     "+l.clock()+"     |     一二  %d 币     布布  %d 币     |     第 %d 天"%[l.coins,c.shift.money,l.day],Vector2(341,48),19,c.CREAM)
	button(c,1052,25,203,"回起居室" if desk else "回工作台","back","K")
	for i in 2:
		var x := 31+i*986
		var r := Rect2(x,164,232,96)
		var picked:bool = n==i or s.mode in ["found","shop","ledger"]
		c.box(r,21,Color("fff9eafb") if picked else Color("fff8e7e5"),c.GOLD if picked else c.INK,3,4)
		c.flat.portrait(c,i==1,Vector2(x+34,196),23)
		c.text_at(S.BEARS[i]+"  ·  "+S.ROLE[d.roles[i]],Vector2(x+65,190),18,c.INK,0)
		c.text_at(S.SKILL[d.roles[i]]+"  Lv.%d      %d / 12"%([s.level(i),s.points(i)]),Vector2(x+118,225),16,c.TEAL)
		for j in 12: c.box(Rect2(x+22+j*16,240,13,7),3,c.TEAL if j<s.points(i) else Color("ddc9ac"))
	c.paper(Rect2(23,542,1234,155),26)
	var a := ""
	var b := ""
	var y := 623
	match s.mode:
		"desk":
			a = S.BEARS[n]+"   ·   "+["我想办一场大家都能来的市集。","想把我们去过的地方画下来。","想写一本睡前读给你听的书。"][job]
			b = "累计稿费 %d 币    ·    今日练习%s    /    委托%s"%[d.earned[n],"已完成" if d.practice[n]==l.day else "可用","已交稿" if d.order[n]==l.day else "可接"]
			var source:String = s.review_source(c)
			if source!="" and s.points(n)<12:
				button(c,32+n*986,279,228,source+"复盘 10 分","review","H")
			button(c,64,y,200,"换"+S.BEARS[1-n],"swap","Tab")
			button(c,281,y,197,"选职业","role","R")
			button(c,496,y,206,"练技能","practice","P")
			button(c,720,y,212,"自由接稿","order","F",false)
			button(c,950,y,262,"双熊印社" if d.founded else "一起创业","shop","B")
		"role":
			a = "帮"+S.BEARS[n]+"选一个方向，之前练过的技能都会保留。"
			b = "同步调整一二的正职，已结算的工资保持不变。" if not n else "布布在家独立接稿，出门后照样可以送咖啡。"
			for j in 3:
				var info:String = "日薪 %d"%l.offer(j) if not n else S.WORK[j]
				button(c,67+j*390,y,361,S.ROLE[j]+"   ·   "+info,["one","two","three"][j],str(j+1),job!=j)
		"practice","order","shop":
			if s.mode=="practice":
				a = "自由创作    /    "+S.WORK[job]+"     ·     选个主题，换一句题词看看。"
				b = "20 分钟，精力 −3     ·     "+S.SKILL[job]+"熟练度 +1    ·    每 3 点升一级"
			elif s.mode=="order":
				a = S.Neighbors.NAMES[s.client()]+"想要一份"+S.WORK[job]+"     ·     主题「"+S.THEME[s.wants()]+"」  题词「"+S.COPY[s.slogan()]+"」"
				b = ("进阶委托  Lv.2    ·    60 分钟，精力 −8" if s.offer else "普通委托    ·    40 分钟，精力 −6")+"    ·    预计稿费 %d 币"%s.payment()
				button(c,834,y,176,"普通单" if s.offer else "进阶单","option","G")
			else:
				a = "双熊印社    /    今天大家喜欢「"+S.THEME[s.trend()]+"」     ·     "+("游客爱寄信" if s.day%2 else "读者来淘书")
				b = "60 分钟    ·    印刷费 %d 币    ·    单价 %d 币    ·    预计卖出 %d 份，净收益 %+d 币"%[S.COST[s.premium],S.PRICE[s.premium],s.units(),s.units()*S.PRICE[s.premium]-S.COST[s.premium]]
			for j in 3: button(c,64+j*182,y,164,S.THEME[j],["one","two","three"][j],str(j+1),s.theme!=j)
			if s.mode=="shop": button(c,610,y,302,"改印"+S.PRINT[1-s.premium],"option","G")
			else: button(c,610,y,208,"题词 · "+S.COPY[s.copy],"copy","T")
			button(c,1027,y,179,{"shop":"印刷出摊","practice":"完成练习","order":"交稿"}[s.mode],"go","E",false)
		"found":
			a = "布布   ·   一二，我们把画印成明信片，一起摆个摊吧！"
			b = "任一在用技能达到 2 级。一二出资 24 币，筹备 30 分钟，另备印刷费。"
			button(c,481,y,318,"出资开办双熊印社","go","E",false)
		"ledger":
			a = "双熊印社   ·   第 %d 天开张     /     出摊 %d 天     /     口碑 %d 级"%[d.founded,d.runs,d.repute]
			b = "累计经营利润 %d 币，扣除开办费后 %+d 币。今天已经收摊，明天再来吧。"%[d.profit,d.profit-S.FEE]
			button(c,488,y,304,"回工作台","back","K")
		"result":
			a = s.receipt
			b = s.detail
			button(c,494,y,292,"收好作品","go","E",false)
	c.text_at(a,Vector2(640,570),22,c.INK)
	c.text_at(s.hint if s.hint!="" else b,Vector2(640,601),18,RUST if s.hint!="" else c.TEAL)
	c.draw_activity_pause()
