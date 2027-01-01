extends RefCounted
const Record = preload("res://scripts/morning/party/keepsake.gd")
const Guests = preload("res://scripts/morning/neighbors/book.gd")
const GREEN := Color("204949")

static func invite(c,p) -> void:
	c.dim()
	c.paper(Rect2(131,61,1018,598),34)
	c.text_at("街坊来家里做客",Vector2(640,119),34)
	var intro:String = "布布想给"+Guests.NAMES[p.birthday]+"过生日，蛋糕已经做好啦！" if p.birthday>=0 else "布布  ·  想叫谁来家里坐坐？咱们一起准备。"
	c.text_at(intro,Vector2(640,172),21,c.TEAL)
	for i in 3:
		var x := 187+i*310
		var r := Rect2(x,207,285,155)
		var selected:bool = p.invited(i)
		var hover:bool = c.hit(r,"party_pick"+str(i))
		c.box(r,21,Color("d8efe1" if selected else "f8ead5"),c.TEAL if selected or hover else Color("e8cfac"),2,3)
		c.text_at(Guests.NAMES[i]+"  ·  "+Guests.JOBS[i],Vector2(x+142,245),22)
		var count:int = Record.last(c.life,i).get("visits",0)
		var note := "今天过生日" if i==p.birthday else ("来家里做过 %d 次客"%count if count else "还没来过家里")
		c.text_at(note,Vector2(x+142,286),18,Color("c35447") if i==p.birthday else c.INK)
		c.text_at("%d    "%(i+1)+("已选中" if selected else "点此邀请"),Vector2(x+142,329),18,c.TEAL)
		c.cta(Rect2(x,414,285,57),Record.MENU[i]+("   %d 币"%Record.PRICE[i] if i else "   免费"),"party_dish"+str(i),"",i!=p.menu,20)
	c.text_at("M   换菜单",Vector2(640,392),16,c.TEAL)
	var bill := "一二有 %d 币   ·   开饭时支付 %d 币   ·   聚餐 45 分钟"%[c.life.coins,Record.PRICE[p.menu]]
	c.text_at(p.hint if p.hint!="" else bill,Vector2(640,520),19,c.INK)
	c.cta(Rect2(264,563,292,57),"下次再约","party_back","K",true,20)
	c.cta(Rect2(586,563,424,57),"邀请 %d 位街坊"%p.group.size(),"party_go","E",false,21)

static func feast(c,p,s) -> void:
	c.draw_texture_rect(s.get_texture(),c.SCREEN,false)
	c.box(Rect2(28,23,336,52),24,GREEN,c.CREAM,1)
	c.text_at(p.title()+"   ·   "+Record.MENU[p.menu],Vector2(196,49),20,c.CREAM)
	c.cta(Rect2(839,26,163,46),"全景" if s.near_view else "近景","party_view","V",true,18)
	c.cta(Rect2(1017,26,226,46),"回客厅" if p.stage in ["dinner","farewell"] else "取消聚会","party_back","K",true,18)
	c.paper(Rect2(28,601,1224,94),25)
	var titles := {"welcome":"送件礼物","gift":"送给"+Guests.NAMES[p.recipient],"offer":"一起许愿" if p.celebrating() else "举杯庆祝","toast":"开饭","candles":"吹蜡烛","dinner":"送客","farewell":"回客厅"}
	c.text_at(p.words(),Vector2(63,645),19,c.INK,0)
	if p.stage=="gift":
		c.paper(Rect2(240,515,800,65),24)
		for j in 3:
			c.cta(Rect2(253+j*202,524,193,43),Record.GIFTS[j],"party_pick"+str(j),str(j+1),j!=p.gift,17)
		if not p.celebrating() and p.group.size()>1:
			c.cta(Rect2(868,524,155,43),"换人","party_next","Tab",true,17)
		else: c.text_at(Guests.NAMES[p.recipient]+"收礼",Vector2(944,547),18,c.TEAL)
	elif p.stage=="dinner":
		c.cta(Rect2(663,618,174,55),"聊聊天","party_talk","T",true,18)
		c.cta(Rect2(849,618,151,55),"合影","party_photo","C",true,18)
	elif p.stage in ["toast","candles"]:
		c.text_at("开饭  ·  %d 币  /  45 分钟"%Record.PRICE[p.menu],Vector2(837,646),18,c.TEAL)
	c.cta(Rect2(1014,618,210,55),titles[p.stage],"party_go","E",false,20)
	if s.flash>0.: c.draw_rect(c.SCREEN,Color(1.,1.,1.,s.flash*2.7))
	c.draw_activity_pause()
