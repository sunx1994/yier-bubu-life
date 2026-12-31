extends RefCounted
const Till = preload("res://scripts/morning/roastery/ledger.gd")
const Brew = preload("res://scripts/morning/roastery/shift.gd")
const DARK := Color("193f40")
const RED := Color("b2482f")
const MINT := Color("87e0c1")
const PALE := Color("f8e9cb")

static func ticket(c,title:String,x:float,y:float,w:float) -> void:
	c.paper(Rect2(x,y,w,544),27)
	c.box(Rect2(x+11,y+11,w-22,64),18,DARK)
	c.icon("cup",Vector2(x+48,y+44))
	c.text_at(title,Vector2(x+w*.5+11,y+43),24,c.CREAM)
	for i in 22:
		c.draw_line(Vector2(x+20+i*17,y+362),Vector2(x+29+i*17,y+362),Color("dcbf9c"),2.)

static func receipt(c,b,s) -> void:
	var home:bool = s==null
	var pending:bool = not home and s.phase=="close"
	var x := 432. if home else 836.
	var y := 88.
	var t:Dictionary = b.totals()
	ticket(c,"两颗豆子  ·  第 %d 天"%b.day,x,y,416)
	c.text_at("接待 %d 位街坊         采购支出 %d 币"%[b.scores.size(),b.spent],Vector2(x+208,y+105),18,c.TEAL)
	for i in 3:
		var py := y+151+i*41
		var line := ["饮品收入","街坊小费","用掉的原料"][i] as String
		c.text_at(line,Vector2(x+33,py),20,c.INK,0)
		c.text_at(["+ %d"%t.sales,"+ %d"%t.tips,"− %d"%t.used][i],Vector2(x+378,py),21,c.INK,2,true)
	c.box(Rect2(x+21,y+266,374,67),17,PALE)
	c.text_at("今日净赚",Vector2(x+36,y+299),21,c.INK,0)
	c.text_at("%d 币"%t.profit,Vector2(x+373,y+299),26,c.TEAL,2)
	var income:Vector2i = b.payout() if pending else s.paid_now if not home else Vector2i.ZERO
	var summary := "结算后到账" if pending else "本次已到账"
	if home or income==Vector2i.ZERO:
		summary = "当日共到账"
		income.y = floori(t.profit*.5)
		income.x = t.sales+t.tips-income.y
	c.text_at("%s     一二 +%d    布布 +%d"%[summary,income.x,income.y],Vector2(x+208,y+392),19,c.TEAL)
	var note := "库存剩余    咖啡豆 %d    鲜奶 %d    草莓 %d"%b.stock if home else "一二先收回用料成本，再和布布平分利润"
	if b.farm_used and not home: note = "用了 1 份自种草莓，省下 2 币原料费"
	c.text_at(note,Vector2(x+208,y+426),16,c.FAINT)
	if pending:
		c.cta(Rect2(x+23,y+461,155,55),"继续","beans_back","K",true,18)
		c.cta(Rect2(x+189,y+461,205,55),"确认入账","beans_go","E",false,19)
	elif not home and b.paid==3:
		c.cta(Rect2(x+20,y+461,209,55),"全员合影","beans_group","H",false,19)
		c.cta(Rect2(x+238,y+461,158,55),"回街上","beans_back","K",true,18)
	else:
		c.cta(Rect2(x+26,y+461,364,55),"收好账本" if home else "回到街上","beans_back","K",false,19)

static func stock(c,s,b) -> void:
	var x := 836.
	ticket(c,"进货单",x,88,416)
	c.text_at("原料             库存     单价      采购",Vector2(x+200,193),18,c.TEAL)
	for i in 3:
		var y := 250.+i*71
		c.text_at(Till.ITEMS[i],Vector2(x+26,y),19,c.INK,0)
		c.text_at(str(b.stock[i]),Vector2(x+149,y),21,c.TEAL)
		c.text_at("%d 币"%Till.COST[i],Vector2(x+224,y),18,c.INK)
		c.cta(Rect2(x+271,y-24,119,45),"+ %d"%b.basket[i],"beans_"+Brew.NUM[i],str(i+1),true,19)
	var missing:Array = b.need()
	c.text_at("今天还缺   豆 %d    奶 %d    草莓 %d"%missing,Vector2(x+208,480),18,c.TEAL)
	c.cta(Rect2(x+21,511,180,44),"补齐今日","beans_fill","R",true,17)
	c.cta(Rect2(x+212,511,180,44),"清空","beans_reset","V",true,17)
	c.cta(Rect2(x+22,566,370,47),"付款   %d 币"%b.cost(b.basket),"beans_go","E",false,20)
	c.box(Rect2(175,565,610,54),24,DARK)
	var hint := "按 1 / 2 / 3 添一份。没用完的原料下次还能接着用。"
	if b.farm_stock>0: hint = "库存里有 %d 份阳台草莓，做草莓牛乳先用自家种的。"%b.farm_stock
	c.text_at(s.notice if s.timeout>0 else hint,Vector2(480,592),18,c.CREAM)
	c.cta(Rect2(1102,18,150,46),"取消","beans_back","K",true,18)

static func draw(c,s) -> void:
	var b = s.ledger
	var p:String = s.phase
	var t:Dictionary = b.totals()
	if p=="group":
		c.cta(Rect2(1093,18,158,46),"回账单","beans_back","K",true,18)
		c.box(Rect2(270,620,740,65),31,DARK,c.CREAM,2,4)
		c.text_at(s.notice if s.timeout>0. else "两颗豆子  ·  谢谢你们来捧场！",Vector2(560,652),21,c.CREAM)
		if s.t>=1.65: c.cta(Rect2(799,629,190,44),"拍下合影","beans_photo","C",false,18)
		return
	c.box(Rect2(26,16,320,54),26,DARK,c.CREAM,2,4)
	c.icon("cup",Vector2(56,43),.91)
	c.text_at("两颗豆子",Vector2(126,43),20,c.CREAM)
	c.text_at(c.life.clock(),Vector2(213,43),20,c.GOLD)
	c.text_at("第 %d 天"%c.life.day,Vector2(291,43),17,c.CREAM)
	c.box(Rect2(380,16,505,54),26,DARK,c.CREAM,2,4)
	c.text_at("一二  %d     布布  %d      |      出杯  %d / 3      |      收入  %d"%[c.life.coins,c.shift.money,b.scores.size(),t.sales+t.tips],Vector2(632,43),18,c.CREAM)
	if p=="stock":
		stock(c,s,b)
		return
	if p in ["close","receipt"]:
		receipt(c,b,s)
		return
	c.cta(Rect2(926,18,150,46),"拍照","beans_photo","C",true,18)
	if not s.locked():
		var back := "重做" if p in ["pour","art","serve"] else "打烊" if b.scores.size()>b.paid else "离店"
		c.cta(Rect2(1093,18,158,46),back,"beans_back","K",true,18)
	if p in ["ready","order"]:
		c.box(Rect2(32,522,308,49),22,DARK)
		c.text_at("豆 %d     鲜奶 %d     草莓 %d"%b.stock,Vector2(186,546),18,c.CREAM)
		if not s.locked():
			c.cta(Rect2(354,523,139,44),"进货","beans_shop","P",true,17)
			c.cta(Rect2(505,523,164,44),"换班","beans_swap","Tab",true,17)
	var line := ""
	var hint := ""
	var action := ""
	c.paper(Rect2(27,596,1225 if p in ["order","art"] else 978,99),26)
	var i:int = s.guest
	var name:String = Brew.People.NAMES[i] if i>=0 else ""
	match p:
		"ready":
			line = "布布    咱们的小店，今天就开张啦！" if b.scores.is_empty() else "一二    接着迎接下一位街坊吧。"
			hint = s.first()+"调底，"+s.second()+"装饰。每杯用时 15 分钟，先按 P 备好原料吧。"
			if not s.locked(): action = "开门迎客"
		"arrive":
			line = "叮铃！"+name+"来啦。"
			hint = s.preference()+"今天想喝点什么？"
		"order":
			line = name+"    "+Brew.ORDERS[i]
			hint = "想要一朵小花。" if s.wish()==1 else "请给我一颗爱心。"
			hint += "    "+["咖啡豆 + 鲜奶","只需咖啡豆","鲜奶 + 草莓"][i]
			if not s.locked():
				for j in 3:
					c.cta(Rect2(630+j*201,619,191,53),"%s  %d"%[Till.DRINKS[j],Till.PRICE[j]],"beans_"+Brew.NUM[j],str(j+1),true,18)
		"pour":
			line = s.first()+"    "+("倒入草莓果泥" if i==2 else "萃取咖啡")
			hint = "黄点进入绿色时按 E，浓度刚好能多拿 1 币小费。"
			c.box(Rect2(609,626,359,38),19,DARK)
			c.draw_line(Vector2(635,645),Vector2(942,645),c.FAINT,6.)
			c.draw_line(Vector2(741,645),Vector2(836,645),MINT,13.)
			c.disk(Vector2(635+307*s.pointer,645),11,c.GOLD,c.CREAM,2.)
			action = "停在这里"
		"pass":
			line = s.first()+"    接住，轮到你啦。"
			hint = "浓度刚好！小费 +1" if s.precise else s.second()+"    我来帮你调一下。"
		"art":
			line = s.second()+"    "+("给冰美式配块小饼干吧。" if i==1 else "这杯做个什么拉花？")
			hint = name+"想要"+Brew.SHAPES[s.wish()]+"，选对再得 1 币小费。"
			for j in 2: c.cta(Rect2(785+j*228,620,211,52),Brew.SHAPES[j],"beans_"+Brew.NUM[j],str(j+1),true,20)
		"milk","serve":
			line = s.second()+"    "+Till.DRINKS[i]+" · "+Brew.SHAPES[s.style]
			hint = ("冰块和饼干" if i==1 else "鲜奶和拉花")+"都好啦！" if p=="serve" else "稍等一下，马上就好。"
			if p=="serve": action = "递给"+name
		"deliver":
			line = s.second()+"    "+name+"，请慢用。"
			hint = "用掉的原料已经记到账上。"
		"thanks":
			line = name+"    "+Brew.THANKS[i]
			hint = "饮品 +%d 币      小费 +%d 币      打烊后一起分成"%[Till.PRICE[i],b.scores[-1]]
			action = "一起算账" if b.scores.size()==3 or c.life.minutes>Till.LAST else "下一位"
	c.flat.portrait(c,false,Vector2(72,645),26)
	c.flat.portrait(c,true,Vector2(117,645),26)
	c.text_at(line,Vector2(168,626),21,c.INK,0)
	c.text_at(s.notice if s.timeout>0. else hint,Vector2(168,663),17,c.TEAL,0)
	if action!="": c.cta(Rect2(1020,596,232,99),action,"beans_go","E",false,22)
