extends RefCounted
const P = preload("res://scripts/morning/worldtrip/pass.gd")
const DARK := Color("184552")
const SEA := Color("85ced7")
const ROSE := Color("cb5144")
const POS := [Vector2(233,240),Vector2(361,458),Vector2(685,397),Vector2(977,224)]

static func landmark(c,i:int,p:Vector2,t:float) -> void:
	c.local_frame(p)
	c.shadow(Vector2(0,29),190,47,.29)
	match i:
		0:
			for j in 2:
				var u := Vector2(j*52-27,0)
				c.polygon([u+Vector2(-49,30),u+Vector2(0,-53+j*15),u+Vector2(47,30)],Color("487f9c") if j==0 else Color("669bb7"))
				c.polygon([u+Vector2(-26,-10),u+Vector2(0,-53+j*15),u+Vector2(26,-10),u+Vector2(9,-16),u+Vector2(1,-7),u+Vector2(-7,-18)],Color.WHITE)
			c.stroke([Vector2(-13,-53),Vector2(82,-18)],DARK,3)
			c.box(Rect2(27,-29,34,32),8,ROSE,c.CREAM,2,3)
			c.box(Rect2(32,-23,24,12),3,c.CREAM)
		1:
			c.box(Rect2(-65,6,130,31),14,Color("aa6846"))
			c.box(Rect2(-65,0,130,22),11,Color("5cbcbc"),Color("eb9e58"),5)
			for j in 3:
				var a := Vector2((j-1)*24,-10)
				c.stroke([a,a+Vector2(-5,-10),a+Vector2(3,-22),a+Vector2(0,-34-4*sin(t*2+j))],Color.WHITE,5)
			c.disk(Vector2(34,2),12,c.GOLD,ROSE)
		2:
			for j in 3:
				c.box(Rect2(-57+j*11,-13-j*15,116-j*22,24),5,c.CREAM,DARK,2)
				for k in 7-j*2: c.draw_circle(Vector2(-43+j*12+k*14,-6-j*15),4,DARK)
			c.box(Rect2(-25,-63,19,23),4,ROSE)
			c.polygon([Vector2(-75,0),Vector2(82,-12),Vector2(52,28),Vector2(-61,28)],DARK)
			c.stroke([Vector2(-61,18),Vector2(56,18)],c.GOLD,5)
		3:
			c.box(Rect2(-55,-6,64,41),4,c.CREAM)
			c.polygon([Vector2(-61,-4),Vector2(-21,-36),Vector2(15,-4)],ROSE)
			c.box(Rect2(-34,7,16,28),6,c.TEAL)
			c.box(Rect2(8,-33,42,68),5,Color("ffd689"))
			c.disk(Vector2(29,-32),20,ROSE)
			for j in 4:
				var dir := Vector2.RIGHT.rotated(t*.62+j*PI/2.)
				c.stroke([Vector2(29,-32),Vector2(29,-32)+dir*49],DARK,9)
				c.stroke([Vector2(29,-32)+dir*12,Vector2(29,-32)+dir*49],c.CREAM,6)
			c.disk(Vector2(29,-32),7,c.GOLD)
	c.local_frame()

static func map_page(c,s) -> void:
	c.draw_rect(c.SCREEN,DARK)
	c.paper(Rect2(33,88,1214,472),28)
	c.box(Rect2(47,101,1186,445),19,SEA)
	for j in 8:
		for k in 16:
			var p := Vector2(81+k*74+8*sin(s.age+j),136+54*j)
			c.stroke([p,p+Vector2(8,3),p+Vector2(15,0)],Color("b5e6e7"),2)
	for i in 4:
		var p:Vector2 = POS[i]
		for j in 2:
			for k in 9:
				var d := Vector2(cos(k*.7)*70,sin(k*.7)*28-25)
				c.draw_circle(p+d,71-j*9,Color("ffdb98") if j==0 else Color("add69a") if i else Color("ccebf2"))
	for i in 3:
		var a:Vector2 = POS[i]+Vector2(0,14)
		var b:Vector2 = POS[i+1]+Vector2(0,14)
		c.draw_dashed_line(a,b,DARK,3.,9.)
		c.disk(a.lerp(b,fmod(s.age*.19,1.)),6,c.CREAM,DARK)
	for i in 4:
		var p:Vector2 = POS[i]
		landmark(c,i,p,s.age)
		var r := Rect2(p+Vector2(-111,41),Vector2(222,44))
		var on:bool = c.hit(r,"world_"+str(i)) or s.index==i
		c.hit(Rect2(p-Vector2(84,78),Vector2(168,115)),"world_"+str(i))
		c.box(r,20,c.GOLD if on else c.CREAM,DARK,2,4)
		c.text_at(str(i+1)+"   "+P.CITY[i]+" · "+P.SITE[i],r.get_center(),17,DARK)
		if s.data.stamps[i]:
			c.disk(p+Vector2(78,-36),26,c.CREAM,ROSE,3)
			c.text_at("到访",p+Vector2(78,-36),16,ROSE)
	c.text_at("世界这么大    /    双熊旅行手册",Vector2(236,49),24,c.CREAM)
	c.text_at("旅行印章    %d / 4"%s.count(),Vector2(551,48),20,c.GOLD)
	c.cta(Rect2(1015,23,223,46),"回家里" if s.home else "回街上","world_back","K",true,18)
	c.paper(Rect2(33,575,1214,120),25)
	var k:int = s.index
	c.flat.portrait(c,true,Vector2(99,634),37)
	var info:String = P.CITY[k]+"   ·   "+P.TRAVEL[k]+"      "+P.VERBS[k]
	var line:String = "双人往返 %d 币   ·   %d 分钟     /     一二有 %d 币    %s"%[P.FARE[k],P.MINUTES[k],c.life.coins,c.life.clock()]
	if s.paid(): line = "今日已购票，重返不再扣钱或计时。"
	if s.home:
		line = "周末或请假后一起出门，在街上按 F12 出发。"
		if s.data.stamps[k]: line = "第 %d 天    ·    "%s.data.stamps[k]+(s.letter() if k==3 else P.CHOICE[k][s.data.picks[k]])
	else: c.cta(Rect2(963,605,239,55),"重返这里" if s.paid() else "买票出发","world_go","E",false,19)
	c.text_at(info,Vector2(162,615),22,DARK,0)
	c.text_at(s.hint if s.hint!="" else line,Vector2(162,655),19,ROSE if s.hint!="" else c.TEAL,0)

static func scene(c,s,v) -> void:
	c.draw_texture_rect(v.get_texture(),c.SCREEN,false)
	var i:int = s.index
	c.box(Rect2(27,24,400,48),23,DARK,c.CREAM,1)
	c.text_at(P.CITY[i]+"    ·    "+P.SITE[i]+"     |     "+c.life.clock(),Vector2(227,48),20,c.CREAM)
	c.cta(Rect2(1048,23,202,46),"旅行地图","world_back","K",true,18)
	if s.mode=="travel":
		c.box(Rect2(374,606,532,73),26,DARK)
		c.text_at(["沿着雪松林，坐缆车上山","雪落下来，温泉正暖","星潮号，离港启航","飞越海峡，抵达蓝钟国"][i],Vector2(640,635),21,c.CREAM)
		c.box(Rect2(421,658,438*s.age/P.SPAN[i],6),3,c.GOLD)
		return
	var words:String = P.INTRO[i]
	c.cta(Rect2(855,23,170,45),"近景" if s.wide else "全景","world_view","V",true,17)
	c.paper(Rect2(25,601,1230,95),25)
	if not s.complete:
		for j in 2: c.cta(Rect2(650+j*185,622,168,46),P.CHOICE[i][j],"world_"+str(j),str(j+1),j!=s.choice,17)
		if i==2: words = "布布  ·  "+P.CHOICE[2][s.dolphin()]+"有水花！快去看看，是海豚吗？"
		c.cta(Rect2(1023,621,200,49),P.VERBS[i],"world_go","E",false,18)
	else:
		words = ["布布  ·  再远也能看见我们的旗子啦！","布布  ·  再泡一小会儿，就一小会儿。","一二  ·  它跳起来啦！快拍下来！",s.letter()][i]
		c.cta(Rect2(820,621,180,48),"再看一次","world_go","E",true,17)
		c.cta(Rect2(1023,621,200,48),"一起合影","world_snap","C",false,18)
	c.text_at(s.hint if s.hint!="" else words,Vector2(58,631),19,c.INK,0)
	c.text_at(("印章 %d / 4    ·    "%s.count() if s.complete else "Tab 换选项    ·    ")+("V 切换镜头" if i==1 and s.complete else "A / D 左右走动"),Vector2(58,666),16,c.TEAL,0)
	if v.flash>0.: c.draw_rect(c.SCREEN,Color(1.,1.,1.,v.flash*3.4))
