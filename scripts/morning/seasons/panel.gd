extends RefCounted
const Dates = preload("res://scripts/morning/seasons/calendar.gd")
const DEEP := Color("193f48f7")

static func emblem(c,p:Vector2,i:int) -> void:
	var ink := Color(Dates.COLORS[i])
	for j in 6:
		var v := Vector2.from_angle(j*PI/3.)
		match i:
			0: c.draw_circle(p+v*15,12,Color("ff829a"),true,-1,true)
			1: c.draw_line(p+v*21,p+v*31,Color("eea127"),5,true)
			2:
				c.draw_line(p,p+v*23,Color("ce4c19"),5,true)
				c.draw_circle(p+v*17,8,Color("ef811f"),true,-1,true)
			3:
				c.draw_line(p,p+v*31,ink,4,true)
				for s in [-1.,1.]: c.draw_line(p+v*16,p+v*16+v.rotated(.8*s)*12,ink,3,true)
	if i<2: c.draw_circle(p,9 if i==0 else 16,Color("ffbd33"),true,-1,true)
	if i==2: c.draw_line(p,p+Vector2(-11,31),ink,4,true)

static func book(c,ready:bool) -> void:
	var d:int = c.life.day
	var current := Dates.season(d)
	var marks := Dates.stamps(c.life)
	c.dim()
	c.paper(Rect2(116,79,1048,562),32)
	c.text_at("松果镇的春夏秋冬",Vector2(640,138),34)
	c.text_at("第 %d 年    ·    %s季第 %d 天    ·    %s    ·    %s"%[1+(d-1)/28,Dates.NAMES[current],1+(d-1)%7,c.life.weekday(),["晴天","多云","小雨","下雪"][Dates.sky(c.life)]],Vector2(640,188),20,c.TEAL)
	for i in 4:
		var x := 283+i*238
		var col := Color(Dates.COLORS[i])
		c.box(Rect2(x-108,227,216,235),23,Color(["ffe4df","d7f3e7","ffe6bc","dfedff"][i]),col if current==i else Color.TRANSPARENT,3)
		emblem(c,Vector2(x,278),i)
		c.text_at(Dates.NAMES[i]+"  ·  "+Dates.FESTS[i],Vector2(x,341),23,col)
		c.text_at(Dates.GAMES[i],Vector2(x,377),18)
		if marks[i]:
			c.box(Rect2(x-83,404,166,35),17,col)
			c.text_at("第 %d 天  已盖章"%marks[i],Vector2(x,421),15,c.CREAM)
		else:
			c.text_at("今日过节" if i==current and Dates.festive(d) else "周六、周日盖章",Vector2(x,422),16,col)
	var desc := "和布布一起出门，在街上停稳后按 F8 参加活动。"
	if ready:
		desc = "今天已完成，重玩不重复计时。" if c.life.flags.has("season_done") else "今天首次完成用时 15 分钟。周末有烟花，还能收集节日印章。"
	if marks.count(0)==0: desc = "四季印章已集齐！  "+desc
	c.text_at(desc,Vector2(640,502),19)
	c.cta(Rect2(331,546,233,58),"合上日历","season_back","Esc",true,19)
	if ready: c.cta(Rect2(588,546,357,58),"去湖畔 · "+Dates.GAMES[current],"season_go","E",false,20)
	else: c.text_at("每季 7 天    ·    每年 28 天",Vector2(773,575),19,c.TEAL)

static func outing(c,s) -> void:
	c.draw_texture_rect(s.get_texture(),c.SCREEN,false)
	var i:int = s.season
	c.box(Rect2(28,22,318,54),27,DEEP,c.CREAM,1)
	c.text_at("松果镇   ·   "+(Dates.FESTS[i] if s.field.festival else Dates.NAMES[i]+"日湖畔")+"     %d / 3"%s.stage,Vector2(187,49),21,c.CREAM)
	c.cta(Rect2(829,26,133,45),"远景" if s.close else "近景","season_view","V",true,17)
	c.cta(Rect2(973,26,132,45),"合影","season_photo","C",true,17)
	c.cta(Rect2(1116,26,139,45),"回街上","season_back","K",true,17)
	c.paper(Rect2(30,599,1220,96),28)
	c.flat.portrait(c,true,Vector2(89,646),32)
	var hint:String = ["一人选一朵，最后一朵我们一起挑。","看萤火虫停在哪里，点亮那盏灯吧。","苹果要掉啦！选个方向把篮子挪过去。","滚雪球，再给它戴条围巾。"][i]
	if s.stage==3: hint = ["花开的时候，记得来找我。","留一盏灯，照亮我们回家的路。","今天的苹果格外甜。","雪熊的围巾和我们很配。"][i]
	c.text_at("布布   ·   "+Dates.GAMES[i],Vector2(148,629),19,c.TEAL,0)
	c.text_at(s.line if s.speech>0. else hint,Vector2(148,663),18,c.INK,0)
	if s.stage==3:
		c.cta(Rect2(766,618,209,54),"再玩一次","season_again","R",true,19)
		c.cta(Rect2(991,618,226,54),"看日历","season_book","E",false,19)
	elif i==3 and s.stage<2:
		c.cta(Rect2(868,618,338,54),"一起滚雪球" if s.stage==0 else "托起小脑袋","season_pick1","E",false,20)
	else:
		var labels:Array = [["珊瑚红","奶油黄","丁香紫"],["左灯","中灯","右灯"],["往左","中间","往右"],["红围巾","绿围巾","橙围巾"]][i]
		for j in 3:
			var active:bool = (i==2 and j==s.choice) or (i==1 and j==s.target)
			c.cta(Rect2(698+j*178,619,165,52),labels[j],"season_pick"+str(j),str(j+1),not active,18)
	if s.flash>0.: c.draw_rect(c.SCREEN,Color(1,1,1,s.flash*2.7))
