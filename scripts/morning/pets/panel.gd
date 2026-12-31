extends RefCounted
const PINE := Color("214f50")
const JADE := Color("207869")

static func draw(c,p) -> void:
	var preview:bool = p.data.is_empty()
	var sleeping:bool = p.action=="sleep"
	c.box(Rect2(26,23,316,62),31,PINE,Color("fff4dd"),2,4)
	c.icon("heart",Vector2(58,54),.91)
	c.text_at(p.nickname(),Vector2(82,54),23,c.CREAM,0)
	var detail:String = p.title()
	if not preview: detail += "  ·  第 %d 天"%(c.life.day-p.data.since+1)
	else: detail += "  ·  等你带回家"
	c.text_at(detail,Vector2(148,54),17,c.CREAM,0)
	if not preview:
		c.house_button(Rect2(829,27,130,43),"pet_photo","合影","C")
	c.house_button(Rect2(973,27,131,43),"pet_lens","远景" if c.pet_view and c.pet_view.close else "近景","V")
	c.house_button(Rect2(1117,27,137,43),"pet_back","回家" if preview else "离开","K")
	c.paper(Rect2(84,576,1112,123),26)
	c.flat.portrait(c,true,Vector2(128,633),33)
	c.text_at("布布",Vector2(129,677),16,JADE)
	c.text_at(p.line,Vector2(190,605),21,c.INK,0)
	if preview:
		c.text_at("只能领养一只，想好再带回家哦",Vector2(1163,605),17,JADE,2)
		c.cta(Rect2(186,632,212,46),"小橘猫","pet_cat","1",p.kind!="cat",20)
		c.cta(Rect2(413,632,212,46),"小奶狗","pet_dog","2",p.kind!="dog",20)
		c.cta(Rect2(640,632,212,46),"换个名字","pet_name","R",true,20)
		c.cta(Rect2(867,632,300,46),"领养"+p.nickname(),"pet_adopt","E",false,20)
	else:
		var bond := "一起照顾了 %d 天    亲密 %d"%[p.data.days,p.data.bond]
		c.text_at(bond,Vector2(1163,605),17,JADE,2)
		if p.bonus!="" and p.t<1.86:
			var at := Vector2(640,175-26*p.t)
			c.box(Rect2(at-Vector2(67,20),Vector2(134,40)),20,c.CREAM,c.INK,2)
			c.icon("heart",at-Vector2(42,0),.72)
			c.text_at(p.bonus,at+Vector2(15,0),18,c.INK)
		if sleeping:
			c.text_at("轻一点，别吵醒"+p.nickname()+"……",Vector2(192,655),19,JADE,0)
			c.cta(Rect2(867,632,300,46),"轻轻叫醒","pet_sleep","S",true,20)
		else:
			var full:bool = p.fed(c.life.day)
			c.cta(Rect2(186,632,230,46),"吃饱啦" if full else "开饭啦","pet_eat","F",full,20)
			c.cta(Rect2(434,632,230,46),"摸摸头","pet_pet","E",not full,20)
			c.cta(Rect2(682,632,230,46),"一起传球","pet_play","P",true,20)
			c.cta(Rect2(930,632,236,46),"哄它睡觉","pet_sleep","S",true,20)
