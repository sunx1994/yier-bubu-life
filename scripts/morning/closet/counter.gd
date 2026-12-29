extends "res://scripts/morning/closet/panel.gd"
## The original rack markers and checkout remain usable while Bubu suggests a fitting.
const ROSE := Color("a94653")
const PINK := Color("ffe4dc")

static func invitation(c,brief:bool,phrase:String) -> void:
	if brief or phrase=="":
		c.chip(Vector2(616,316),"style_open","双熊试衣  I","heart",false,false)
		return
	c.box(Rect2(343,294,578,96),25,PAPER,EDGE,2,5)
	c.flat.portrait(c,true,Vector2(390,342),31)
	c.text_at(phrase,Vector2(577,321),19,c.INK)
	c.text_at("布布想和你一起试穿",Vector2(537,363),16,TEA)
	c.cta(Rect2(638,343,99,31),"先逛逛","style_later","",true,15)
	c.cta(Rect2(752,317,150,46),"一起试穿","style_open","I",false,18)

static func label(c,s,n:int,x:float) -> void:
	var r := Rect2(x,210,209,209)
	var chosen:bool = s.picks[s.who]==n
	var hot:bool = c.hit(r,"style_pick_"+str(n))
	c.box(r,22,PAPER,GREEN if chosen else GOLD if hot else EDGE,3 if chosen else 1,4)
	c.box(Rect2(x+9,219,191,124),17,BLUSH[n])
	var src := Rect2(Looks.cell(s.who,s.tab,n)*Vector2i(300,216),Vector2i(300,216))
	c.draw_texture_rect_region(c.tex("morning/closet/catalogue"),Rect2(x+21,221,167,120),src)
	c.text_at(Looks.LABELS[s.tab][n],Vector2(x+104,363),21,GREEN if chosen else c.INK)
	var cost:int = s.price(n)
	var price := "已入柜" if cost==0 else ("补齐 %d 币"%cost if s.tab==0 and cost<18 else "%d 币"%cost)
	c.text_at(price,Vector2(x+104,394),18,ROSE if cost else TEA)
	if chosen:
		c.disk(Vector2(x+181,237),14,GREEN,PAPER,2)
		c.draw_polyline(PackedVector2Array([Vector2(x+175,237),Vector2(x+180,242),Vector2(x+188,232)]),PAPER,2.6,true)

static func choose(c,s) -> void:
	for i in 2:
		var r := Rect2(807+224*i,85,210,55)
		var hot:bool = c.hit(r,"style_who_"+str(i))
		var on:bool = s.who==i
		c.box(r,28,GREEN if on else Color("ffdea2") if hot else PAPER,GREEN if on else EDGE,2)
		c.flat.portrait(c,i==1,r.get_center()-Vector2(58,0),22)
		c.text_at("给"+Looks.NAMES[i]+"试穿",r.get_center()+Vector2(24,0),19,PAPER if on else c.INK)
	for i in 5:
		var r := Rect2(806+87*i,151,86,42)
		var hot:bool = c.hit(r,"style_tab_"+str(i))
		if i==s.tab or hot: c.box(r.grow(-2),18,Color("ffda90") if i==s.tab else PINK)
		c.text_at(Looks.TABS[i],r.get_center(),18,c.INK)
	label(c,s,4,807)
	label(c,s,5,1032)
	var owner:String = Looks.NAMES[s.who]
	var giver:String = Looks.NAMES[1-s.who]
	var cost:int = s.price(s.picks[s.who])
	c.box(Rect2(808,442,432,82),17,PINK if s.coupon() else Color("f5e5cf"))
	c.text_at(s.title()+"  ·  "+("已入柜" if not cost else "试穿中"),Vector2(1024,465),21,c.INK)
	var tip := "整套只收缺少的单品费用" if s.tab==0 else "试穿免费，确认后放进"+owner+"的衣柜"
	if s.coupon(): tip = "布布有一张赠帽券，可送一二一顶帽子"
	if s.first_hat and s.who==0 and s.tab!=4: tip = "点「帽子」，布布可以送你一顶"
	if cost==0: tip = "这件已经有啦，试试别的款式吧"
	c.text_at(tip,Vector2(1024,500),17,TEA)
	c.text_at("Tab 换人  ·  拖动转身  ·  Esc 离开",Vector2(1024,553),16,c.FAINT)
	if cost:
		c.cta(Rect2(808,582,431,52),giver+"送给"+owner+"   ·   "+("用赠帽券" if s.coupon() else "%d 币"%cost),"style_gift","",false,21)
		c.cta(Rect2(808,650,431,44),owner+"自己买   ·   %d 币"%cost,"style_self","",true,19)
	else:
		c.cta(Rect2(808,600,431,56),"换"+giver+"试试","style_who_"+str(1-s.who),"",false,21)

static func receipt(c,s) -> void:
	var q:Dictionary = s.bill
	var payer:String = Looks.NAMES[q.payer]
	var owner:String = Looks.NAMES[q.bear]
	var before:bool = s.phase=="bill"
	var giving:bool = s.phase=="present"
	var title := "送一份礼物" if q.gift else "确认购买"
	if not before: title = ("送给"+owner+"的礼物" if q.gift else "正在打包") if giving else "已收进"+owner+"的衣柜"
	c.box(Rect2(809,93,432,408),24,PAPER,EDGE,2,5)
	c.text_at(title,Vector2(1025,139),27,GREEN)
	c.box(Rect2(836,175,378,145),21,BLUSH[q.index])
	var src := Rect2(Looks.cell(q.bear,q.tab,q.index)*Vector2i(300,216),Vector2i(300,216))
	c.draw_texture_rect_region(c.tex("morning/closet/catalogue"),Rect2(926,176,198,143),src)
	c.text_at(q.title,Vector2(1025,351),24,c.INK)
	var names := PackedStringArray()
	for t in q.parts: names.append(Looks.TABS[t])
	c.text_at("  ·  ".join(names),Vector2(1025,389),18,TEA)
	c.draw_line(Vector2(843,416),Vector2(1207,416),EDGE,1.5)
	var payline := "布布的赠帽券  ·  0 币" if q.free else payer+"付 %d 币"%q.cost
	c.text_at(payline,Vector2(1025,455),23,ROSE)
	if before:
		var gap:int = q.cost-s.balance(c)
		var msg := payer+"送给"+owner+"，收下吗？" if q.gift else "确认购买后，直接穿上这件。"
		if gap>0: msg = "%s还差 %d 币，先看看别的吧。"%[payer,gap]
		c.text_at(s.notice if s.notice!="" else msg,Vector2(1025,549),19,ROSE if gap>0 else c.INK)
		c.cta(Rect2(810,601,158,63),"再想想","style_back","",true,20)
		if gap<=0: c.cta(Rect2(984,601,256,63),"收下礼物" if q.gift else "确认付款","style_pay","E",false,21)
		else: c.cta(Rect2(984,601,256,63),"回去试穿","style_back","",true,20)
	elif giving:
		for i in 5:
			var t:float = s.elapsed*3.7-i*1.2
			c.icon("heart",Vector2(945+40*i,580+9*sin(t)),.7+.1*sin(t))
		c.text_at(("一二说，耳朵好软呀，谢谢布布！" if q.bear==0 and q.index==4 and q.tab==4 else "谢谢你，今天就穿它！") if q.gift else "收好啦！",Vector2(1025,635),19,TEA)
	else:
		c.text_at("回家打开衣柜，就能再穿上啦。",Vector2(1025,545),19,TEA)
		c.cta(Rect2(809,582,432,52),"给"+Looks.NAMES[1-s.who]+"挑一件","style_other","",false,21)
		c.cta(Rect2(809,650,432,44),"继续逛逛","style_more","",true,19)

static func render(c,s,v) -> void:
	c.buttons.clear()
	c.draw_rect(c.SCREEN,Color("fff3de"))
	preview(c,s,v)
	if s.phase!="browse":
		c.buttons.clear()
		c.draw_rect(Rect2(0,635,778,85),GREEN)
		c.text_at("新衣服，要一起穿出去呀。" if s.phase!="bill" else "试穿不花钱，确认前可以再想想。",Vector2(389,674),21,PAPER)
		if s.phase=="present":
			var t:float = s.elapsed
			for i in 3:
				var k := smoothstep(.8+i*.26,2.78+i*.25,t)
				if k>0 and k<1: c.icon("heart",Vector2(389+(i-1)*58*k,365-211*k),sin(PI*k)*1.2)
	c.draw_rect(Rect2(775,0,6,720),Color("a57750"))
	c.disk(Vector2(831,43),22,GREEN)
	hanger(c,Vector2(831,43))
	c.text_at("双熊试衣间",Vector2(862,43),23,c.INK,0)
	c.text_at("一二 %d   布布 %d"%[c.life.coins,c.shift.money],Vector2(1083,44),17,GREEN)
	if s.phase in ["browse","receipt"]: chip(c,Rect2(1173,23,80,38),"cancel","返回")
	if s.phase=="browse": choose(c,s)
	else: receipt(c,s)
