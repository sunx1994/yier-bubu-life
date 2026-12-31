extends RefCounted
const PINE := Color("214f50")
const JADE := Color("207869")
const PALE := Color("fff4dd")
const STEPS := ["待播种","待浇水","生长中","可采摘"]

static func draw(c,g) -> void:
	var cooking:bool = g.kitchen!=""
	c.box(Rect2(26,23,318,58),29,PINE,PALE,2,4)
	c.icon("heart",Vector2(59,52),.91)
	c.text_at("阳台小农场" if not cooking else "番茄蔬菜汤",Vector2(147,52),23,c.CREAM)
	c.text_at("第 %d 天"%g.day,Vector2(269,52),18,c.GOLD)
	c.house_button(Rect2(829,27,130,43),"farm_photo","合影","C")
	c.house_button(Rect2(973,27,131,43),"farm_lens","远景" if c.farm_view and c.farm_view.close else "近景","V")
	c.house_button(Rect2(1117,27,137,43),"farm_back","菜园" if cooking else "回屋","K")
	var busy:bool = g.action!=""
	if not cooking:
		for i in 3:
			var x := 640.+(i-1)*243.
			var id:String = "farm_"+g.ROWS[i]
			if c.farm_view:
				var at:Vector2 = c.farm_view.camera.unproject_position(Vector3((i-1)*1.43,1.13,.86))
				c.hit(Rect2(at-Vector2(103,65),Vector2(206,137)),id)
			var r := Rect2(x-114,511,228,46)
			var hot:bool = c.hit(r,id)
			var sel:bool = i==g.selected
			c.box(r,23,Color("ffce78") if sel else PINE,Color.WHITE if hot else PALE,2,3)
			c.text_at("%d   %s  ·  %s"%[i+1,g.CROPS[i],STEPS[g.level(i)]],r.get_center(),18,c.INK if sel else PALE)
	c.paper(Rect2(61,576,1158,122),26)
	c.flat.portrait(c,true,Vector2(111,634),33)
	c.text_at("布布",Vector2(111,678),16,JADE)
	c.text_at(g.line,Vector2(164,608),20,c.INK,0)
	c.text_at("菜篮    番茄 ×%d    胡萝卜 ×%d    草莓 ×%d"%g.basket,Vector2(1184,608),17,JADE,2)
	var verb:String = g.LABEL[g.level(g.selected)]
	if cooking:
		verb = {"cut":"下锅搅一搅","hot":"一起喝汤","served":"回到菜园"}[g.kitchen]
		c.text_at("小番茄 ×1   ＋   胡萝卜 ×1      ·      两碗热汤，饱腹各 +14",Vector2(167,656),20,JADE,0)
	else:
		c.cta(Rect2(163,633,245,44),"一起做饭","farm_cook","F",true,19)
		c.cta(Rect2(426,633,244,44),"送草莓到小店","farm_send","N",true,19)
		c.text_at("店里有 %d 份草莓"%g.stock,Vector2(791,655),17,JADE)
	if busy:
		var u:float = clampf(g.t/g.TIMES[g.action],0.,1.)
		c.box(Rect2(916,648,268,14),7,Color("ead4b9"))
		c.box(Rect2(916,648,maxf(14.,268*u),14),7,JADE)
	else:
		c.cta(Rect2(915,633,272,44),verb,"farm_go","E",not cooking and g.level(g.selected)==2,20)
