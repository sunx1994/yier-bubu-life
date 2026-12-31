extends RefCounted
const PINE := Color("214f50")
const JADE := Color("217969")
const MILK := Color("fff4dd")

static func draw(c,t) -> void:
	if t.mode=="camp":
		preload("res://scripts/morning/camp/panel.gd").draw(c,t)
		if t.asking: _confirm(c,t)
		return
	var drive:bool = t.mode=="drive"
	var location:String = {"shop":"松果车行","pay":"确认购车","ready":"我们的车","board":"准备出发","lake":"风车湖","finish":"松果镇"}.get(t.mode,t.zone())
	c.box(Rect2(26,23,493,55),28,PINE,MILK,2,4)
	c.icon("heart",Vector2(59,51),.85)
	c.text_at(location,Vector2(155,51),21,c.CREAM)
	if drive:
		var status := "已入位" if t.parked() else ("倒回 %d 米"%ceili(-t.remaining()) if t.remaining()<-1.18 else "还剩 %d 米"%maxi(0,roundi(t.remaining())))
		c.text_at("开往"+("星松营地" if t.camp else ("松果镇" if t.homeward else "风车湖"))+"     "+status,Vector2(371,51),19,c.GOLD)
		c.box(Rect2(47,83,454,8),4,PINE)
		c.box(Rect2(47,83,clampf(454.*t.distance/t.length_m(),8.,454.),8),4,c.GOLD)
	elif t.own:
		c.text_at("%s  ·  %s    %02d:%02d"%[t.COLORS[t.color_id],t.NAMES[t.kind],int(c.life.minutes/60.),c.life.minutes%60],Vector2(369,51),18,c.GOLD)
	else:
		c.text_at("一二  %d 币      布布  %d 币"%[c.life.coins,c.shift.money],Vector2(364,51),19,c.GOLD)
	if t.mode=="shop": c.house_button(Rect2(829,27,130,43),"motor_pick","布布挑","B")
	if t.mode=="lake" and t.clock>=1.25: c.house_button(Rect2(829,27,130,43),"motor_photo","合影","C")
	if t.mode!="board":
		var lens := ("跟车" if t.close else "车头") if drive else ("全景" if t.close else "近景")
		if not drive or t.remaining()>29.: c.house_button(Rect2(973,27,131,43),"motor_view",lens,"V")
	var back := "重选" if t.mode=="pay" else "回街上"
	c.house_button(Rect2(1117,27,137,43),"motor_back",back,"K")
	if drive: _wheel(c,t)
	elif t.mode!="board" and (t.mode=="ready" or not t.own or t.clock>=1.12): _counter(c,t)
	if t.asking: _confirm(c,t)

static func _confirm(c,t) -> void:
	var drive:bool = t.mode=="drive"
	c.buttons.clear()
	c.dim()
	c.paper(Rect2(377,238,526,244))
	c.text_at("现在回松果镇吗？",Vector2(640,289),25)
	var time:bool = t.homeward or t.mode=="lake" or (drive and t.distance>1.)
	c.text_at("收好装备，开车回镇上要 45 分钟。" if t.camp else "车会停回镇上"+("，用时 30 分钟。" if time else "，不额外计时。"),Vector2(640,343),19,JADE)
	c.cta(Rect2(414,390,214,52),"继续玩","motor_back","K",true,20)
	c.cta(Rect2(652,390,214,52),"回街上","motor_go","E",false,20)

static func _counter(c,t) -> void:
	c.paper(Rect2(52,570,1176,128),26)
	c.flat.portrait(c,true,Vector2(110,631),34)
	c.text_at("布布",Vector2(110,677),16,JADE)
	var line:String = t.NOTES[t.kind]
	var hint:String = t.COLORS[t.color_id]+"     ·     %d 币"%t.COST[t.kind]
	match t.mode:
		"shop":
			for i in 3:
				c.cta(Rect2(158+196*i,632,183,44),t.NAMES[i]+"  "+str(t.COST[i]),"motor_"+t.PICKS[i],str(i+1),i!=t.kind,17)
			c.cta(Rect2(746,632,194,44),"换个颜色","motor_paint","R",true,18)
			c.draw_circle(Vector2(922,603),9,Color(t.PAINT[t.color_id]))
			c.cta(Rect2(955,632,239,44),"去结账","motor_go","E",false,20)
		"pay":
			line = "就这辆"+t.COLORS[t.color_id]+"的「"+t.NAMES[t.kind]+"」啦？咱们家先买一辆。"
			var due:Vector2i = t.bill()
			hint = "一二付 %d 币    布布付 %d 币"%[due.x,due.y]
			c.cta(Rect2(158,632,267,44),"一二付款","motor_solo","1",t.split,19)
			c.cta(Rect2(445,632,267,44),"一起平摊","motor_half","2",not t.split,19)
			c.cta(Rect2(902,632,292,44),"确认购买  %d 币"%t.COST[t.kind],"motor_go","E",false,19)
		"ready","lake":
			var lake:bool = t.mode=="lake"
			line = "沿湖再开一小段，今晚住在星空下吧？" if lake else "路过向日葵花田，再过蓝溪桥，就到风车湖啦。"
			hint = "布布开车    一二指路" if t.brown else "一二开车    布布指路"
			c.cta(Rect2(158,632,321,44),"换一二开" if t.brown else "换布布开","motor_swap","⇥",true,19)
			if lake: c.cta(Rect2(505,632,352,44),"去星松营地","motor_camp","T",false,19)
			else: c.text_at("单程约 30 分钟",Vector2(697,655),18,JADE)
			c.cta(Rect2(889,632,305,44),"开车回镇上" if lake else "出发去风车湖","motor_go","E",false,19)
		"finish":
			line = "车停好啦。下回换条路，把窗边的位置留给你。"
			hint = "往返 60 分钟"
			c.text_at("车钥匙收好啦，回家后记得存档。",Vector2(162,654),18,JADE,0)
			c.cta(Rect2(914,632,280,44),"回到街上","motor_go","E",false,19)
	c.text_at(t.note if t.ttl>0. else line,Vector2(160,604),20,c.INK,0)
	c.text_at(hint,Vector2(1185,604),18,JADE,2)

static func _wheel(c,t) -> void:
	c.paper(Rect2(28,582,1224,117),26)
	var dir := "R" if t.speed<-.02 else "D"
	c.text_at("%s    %02d km/h"%[dir,roundi(absf(t.speed)*3.6)],Vector2(138,616),23,PINE)
	c.text_at("布布驾驶" if t.brown else "一二驾驶",Vector2(138,660),19,JADE)
	c.text_at(t.guide(),Vector2(255,611),19,c.INK,0)
	var keys := ["left","right","gas","reverse","stop"]
	for i in keys.size():
		var r := Rect2(251+i*117,637,109,41)
		var hot:bool = c.hit(r,"pedal_"+keys[i])
		var held:bool = keys[i] in c.motor_hold.values()
		c.box(r,17,c.GOLD if held else (Color("ffe3ae") if hot else Color("f5e4cb")),PINE,1.5)
		c.text_at(["A  左","D  右","W  油门","S  倒车","空格  刹车"][i],r.get_center(),17)
	c.cta(Rect2(865,617,171,49),"接手" if t.auto else "领航","motor_auto","G",not t.auto,18)
	c.cta(Rect2(1049,617,176,49),"停车","motor_go","E",not t.parked(),19)
