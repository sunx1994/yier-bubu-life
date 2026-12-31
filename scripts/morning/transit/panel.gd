extends RefCounted
const L = preload("res://scripts/transit.gd")
const INK := Color("193f45")
const HONEY := Color("ffbe56")
const MINT := Color("85e0cf")

static func select_trip(c,t) -> void:
	c.draw_rect(c.SCREEN,Color("1229359c"))
	c.paper(Rect2(164,84,952,552),36)
	c.text_at("一起乘车",Vector2(224,139),34,INK,0)
	if c.life.weekend() and c.on_date():
		c.text_at("从 "+L.STOPS[t.origin]+" 出发",Vector2(388,141),17,c.TEAL,0)
	else:
		c.text_at("从   "+L.STOPS[t.origin]+"   出发",Vector2(408,142),20,c.TEAL,0)
	c.cta(Rect2(937,114,135,45),"返回","trip_back","K",true,18)
	c.cta(Rect2(209,188,417,62),"松果巴士     02 路     ·     2 币","trip_bus","B",t.rail,21)
	c.cta(Rect2(654,188,417,62),"城市地铁     1 号线   ·     3 币","trip_rail","M",not t.rail,21)
	c.text_at("选一站下车",Vector2(220,297),21,INK,0)
	c.text_at("一二的钱包   %d 币"%c.life.coins,Vector2(1060,297),19,c.FAINT,2)
	c.draw_line(Vector2(280,362),Vector2(1000,362),Color("decfba"),9,true)
	var accent:Color = c.TEAL if t.rail else Color("e3873e")
	c.draw_line(Vector2(280+t.origin*144,362),Vector2(280+t.target*144,362),accent,9,true)
	for i in 6:
		var x := 280+144*i
		var chosen:bool = t.target==i
		var start:bool = t.origin==i
		var hot:bool = not start and c.hit(Rect2(x-69,326,138,144),"trip_to"+str(i))
		if hot or chosen: c.box(Rect2(x-69,395,138,77),19,Color("fbe6c5"))
		c.draw_circle(Vector2(x,362),25 if chosen else 21,INK if start else accent)
		c.text_at("起" if start else str(i+1),Vector2(x,362),20,c.CREAM)
		c.text_at(L.STOPS[i],Vector2(x,418),21,INK)
		c.text_at(L.NEAR[i],Vector2(x,449),14,c.FAINT)
	c.draw_line(Vector2(213,500),Vector2(1067,500),Color("e6cfb1"),2)
	var ok:bool = t.valid(c.life)
	var quote := "共乘 %d 站   ·   %d 分钟   ·   两只熊共 %d 币"%[abs(t.target-t.origin),t.duration(),t.fare()]
	c.text_at(quote if ok else "零钱不够，换条线路或先回街上吧。",Vector2(220,540),22,INK,0)
	c.text_at("一起走到站点，车费由一二在下车时支付。",Vector2(220,578),17,c.FAINT,0)
	if ok: c.cta(Rect2(772,523,295,70),"去地铁站" if t.rail else "去公交站","trip_go","E",false,22)

static func onboard(c,t,s) -> void:
	var seated:bool = t.phase in ["travel","arrive"]
	var boarding:bool = t.phase in ["approach","ready"]
	if s.frames<2:
		c.draw_rect(c.SCREEN,c.CREAM)
		return
	c.draw_texture_rect(s.get_texture(),c.SCREEN,false)
	var route := "地铁 1 号线" if t.rail else "松果巴士 02"
	c.box(Rect2(26,20,266,53),26,INK,c.CREAM,2,3)
	c.text_at(route,Vector2(110,47),20,MINT if t.rail else HONEY)
	c.text_at(c.life.clock(t.clock_minutes()),Vector2(237,47),20,c.CREAM)
	c.box(Rect2(369,20,542,53),26,INK,c.CREAM,2,3)
	c.text_at(L.STOPS[t.origin],Vector2(448,47),20,c.CREAM)
	c.text_at(L.STOPS[t.target],Vector2(833,47),20,c.CREAM)
	c.draw_line(Vector2(527,47),Vector2(753,47),Color("7d9891"),4)
	c.draw_line(Vector2(527,47),Vector2(527+226*t.progress(),47),MINT,4)
	var count:int = absi(t.target-t.origin)
	for i in count+1:
		c.draw_circle(Vector2(527+i*226./count,47),5,c.CREAM)
	c.draw_circle(Vector2(527+226*t.progress(),47),8,HONEY)
	if seated or boarding: c.cta(Rect2(943,23,128,45),"近景" if t.wide else "远景","trip_view","V",true,17)
	if boarding or seated or t.phase=="board":
		c.cta(Rect2(1086,23,166,45),"回街上" if boarding else "直接到站","trip_back","K",true,17)
	c.paper(Rect2(25,605,978,89),28)
	c.flat.portrait(c,false,Vector2(75,649),28)
	c.flat.portrait(c,true,Vector2(124,649),28)
	var line := ""
	var hint := "两熊车费共 %d 币  ·  下车时结算"%t.fare()
	var action := ""
	match t.phase:
		"approach":
			line = "布布    听到了吗？列车要进站啦。" if t.rail else "布布    一二，看！是那辆黄色的车。"
		"ready":
			line = "一二    车停稳了，咱们上车吧。"
			action = "一起上车"
		"board":
			line = "布布    这边还有两个靠窗的位子。"
		"travel":
			line = "布布    到站了也别松手呀。" if t.hold else ("一二    过了隧道，就能看到河了。" if t.rail else "一二    你看，桥边的花开了！")
			hint = "下一站  "+L.STOPS[t.next_stop()]+"   ·   还有 %d 站"%absi(t.target-t.next_stop()+signi(t.target-t.origin))
			action = "快进到站"
		"arrive":
			line = "布布    "+L.STOPS[t.target]+"到了！带上小包，走吧。"
			action = "一起下车"
		"exit","finish":
			line = "一二    到啦，下一段路我们走过去吧。"
	if seated:
		c.cta(Rect2(675,622,144,50),"松手" if t.hold else "牵手","trip_hand","H",not t.hold,18)
		c.cta(Rect2(835,622,144,50),"合影","trip_snap","C",true,18)
		if t.stamp>0.: hint = "合影已放进双熊相册"
		elif s.speech>0. and s.line!="": hint = s.line
	c.text_at(line,Vector2(177,632),20,c.INK,0)
	c.text_at(hint,Vector2(177,665),17,c.TEAL,0)
	if action!="": c.cta(Rect2(1020,605,234,88),action,"trip_go","E",false,22)
	else:
		c.paper(Rect2(1020,605,234,88),28)
		c.text_at("等车进站" if boarding else "正在上车" if t.phase=="board" else "正在下车",Vector2(1137,649),22,c.INK)
	var fade:float = s.dissolve()
	if fade>0.: c.draw_rect(c.SCREEN,Color(c.CREAM,fade))
	if s.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.92,s.flash*2.1))
