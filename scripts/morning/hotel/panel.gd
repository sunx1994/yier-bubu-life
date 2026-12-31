extends RefCounted
const SEA := Color("15404e")
const HONEY := Color("ffd183")

static func draw(c,t,s) -> void:
	var r = t.stay
	var l = c.life
	var choosing:bool = r.mode in ["desk","preview"]
	var deck:bool = r.mode in ["sunset","morning"]
	var price:int = r.RATE[r.room]
	var title:String = "听海旅店" if choosing else r.ROOM[r.room]
	c.box(Rect2(24,20,386,50),25,SEA,c.CREAM,2,3)
	c.text_at(title,Vector2(130,45),20,HONEY)
	c.text_at(l.weekday()+"   "+l.clock(),Vector2(313,45),20,c.CREAM)
	var line := ""
	var tip := ""
	var go := ""
	var back := ""
	match r.mode:
		"desk","preview":
			for i in 2:
				c.cta(Rect2(437+i*230,20,220,46),r.ROOM[i]+"  %d 币"%r.RATE[i],"rail_"+("a" if i==0 else "b"),str(i+1),i!=r.room,17)
			var visit:bool = r.mode=="desk"
			line = "布布    一二，今晚想听着海浪睡着。" if visit else ("一二    窗帘拉开，床头就是大海。" if r.room==0 else "布布    被子上有小星星，像昨晚的天空！")
			tip = "一二有 %d 币   ·   双人一晚，入住后返程票延至明天"%l.coins
			back = "回栈桥" if visit else "回前台"
			go = "先看房间" if visit else "入住  %d 币"%price
			if not visit and l.coins<price:
				tip = "还差 %d 币，可以换房或回栈桥。预览免费。"%(price-l.coins)
				go = ""
		"room":
			line = "布布    放好行李了。陪我去阳台看看吧！"
			tip = "已付 %d 币   ·   返程票已延期，F2 存档，F3 继续"%price
			go = "去看日落"
		"sunset":
			line = "布布    太阳快掉进海里啦。" if r.elapsed<6. else "一二    看，它给海面铺了一条金色的路。"
			if r.hold: line = "布布    再靠近一点，海风有点凉。"
			tip = "等一会儿，看看天色的变化。"
			go = "回房休息"
		"night":
			line = "一二    闹钟定好了。晚安，布布。"
			tip = "明早继续去沙滩，或者坐车回松果广场。" if l.day%7 in [5,6] else l.weekday(l.day+1)+" 06:30 早班车，回家后照常洗漱上班。"
			go = "一起入睡"
		"sleep":
			line = "布布    被子分你一半……" if r.elapsed<3. else "晚安，听海旅店"
			tip = "海浪声渐渐远了。"
		"dawn":
			line = "布布    早安呀，天亮了，海也醒啦。"
			tip = "一起去阳台吹吹风，再退房吧。"
			go = "看晨光"
		"morning":
			line = "一二    海风把昨天的小脚印都吹走了。"
			tip = "退房后可以下沙滩，回城后继续约会。" if l.weekend() else "栈桥按 K 乘早班车，07:30 到家。"
			go = "退房去海港"
	if back!="": c.cta(Rect2(1067,20,187,46),back,"rail_back","K",true,18)
	elif r.mode!="sleep":
		c.cta(Rect2(946,20,145,46),"存档","rail_save","F2",true,17)
		c.cta(Rect2(1101,20,153,46),"合影","rail_snap","C",true,17)
	if t.stamped>0.: tip = "合影已存入双熊相册。"
	elif s.speech>0. and s.line!="": tip = s.line
	var sleeping:bool = r.mode=="sleep"
	if sleeping:
		c.box(Rect2(399,626,482,51),26,Color("102538c9"))
		c.text_at(line,Vector2(640,651),21,c.CREAM)
	else:
		c.paper(Rect2(24,604,976,90),28)
		c.flat.portrait(c,false,Vector2(69,649),26)
		c.flat.portrait(c,true,Vector2(113,649),26)
		c.text_at(line,Vector2(158,631),20,c.INK,0)
		c.text_at(tip,Vector2(158,665),16,c.TEAL,0)
		if deck:
			c.cta(Rect2(654,623,157,48),"松开" if r.hold else "依偎","rail_hand","H",not r.hold,18)
			c.cta(Rect2(822,623,157,48),"转过来" if r.seaward else "看海","rail_view","V",true,18)
		if go!="": c.cta(Rect2(1018,604,236,90),go,"rail_go","E",false,21)
		else:
			c.paper(Rect2(1018,604,236,90),28)
			c.text_at("余额不足",Vector2(1136,649),22,c.INK)
	if sleeping:
		c.draw_rect(c.SCREEN,Color("17223a",.28*smoothstep(1.,3.,r.elapsed)+.72*smoothstep(6.71,r.REST,r.elapsed)))
	var fade := 1.-smoothstep(0.,.38,r.elapsed)
	if fade>0.: c.draw_rect(c.SCREEN,Color(Color("17223a") if r.mode=="dawn" else c.CREAM,fade))
	if s.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.92,s.flash*2.))
