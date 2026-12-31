extends RefCounted
const INK := Color("164454")
const GOLD := Color("ffcf78")
const TABS := ["shell","castle","splash","picnic"]
const FINDS := ["小海星","粉扇贝","蓝海螺"]

static func draw(c,s,d) -> void:
	var here:String = d.spot()
	var count:int = d.found.count(true)
	var labels := ["拾贝  %d/3"%count,"沙堡  %d/3"%d.level,"踩浪花","去野餐"]
	c.box(Rect2(24,19,205,51),24,INK,c.CREAM,2,3)
	c.text_at("晴海沙滩",Vector2(85,45),20,GOLD)
	c.text_at(c.life.clock(s.t.clock_minutes()),Vector2(181,45),18,c.CREAM)
	for i in 4:
		c.cta(Rect2(309+166*i,20,156,46),labels[i],"rail_"+TABS[i],str(i+1),here!=TABS[i],18)
	c.cta(Rect2(1072,20,182,46),"回栈桥","rail_back","K",true,18)
	var line := "布布    我们去找亮晶晶的小贝壳吧。"
	var hint := "点沙滩或用方向键走动，也可以按 1 – 4 带路"
	var verb := "找下一枚" if count<3 else ("去堆沙堡" if d.level<3 else "去野餐")
	if count==3: line = "一二    三枚都找到了，带去野餐垫上看吧。"
	if here=="shell":
		verb = "捡起来"
		line = "布布    一二，脚边有一枚%s！"%FINDS[d.nearest(d.pos)]
	elif here=="castle":
		line = ["布布    这里的沙子刚刚好。","一二    你拍这边，我拍那边。","布布    塔尖还缺两面小旗子。","一二    晴海小熊堡，落成啦！"][d.level]
		verb = ["装一桶沙","拍出城堡","插上彩旗","去野餐"][d.level]
	elif here=="splash" or d.act=="splash":
		line = "布布    浪来啦，数到三就跳！"
		hint = "白点到金色区按 E，比比浪花谁更高   ·   大浪 %d 次"%d.wins
		if d.jumps>0: line = "一二    这一脚，水花都溅到耳朵上了！" if d.high else "布布    小小一朵！再等一个大浪。"
		verb = "一起跳"
		c.box(Rect2(922,94,308,32),16,INK)
		c.box(Rect2(940,106,272,8),4,Color("61baba"))
		c.box(Rect2(1151,106,61,8),4,GOLD)
		c.draw_circle(Vector2(940+272*(d.crest+2.85)/1.34,110),9,c.CREAM)
	elif here=="picnic":
		line = "布布    第一口，最甜的那块给你。" if d.bites==0 else "一二    西瓜是甜的，海风是咸的。"
		verb = "分西瓜" if d.bites==0 else "再吃一块"
	if d.act=="shell":
		line = "布布    把这枚%s放好，回家一起看。"%FINDS[d.picked]
		hint = "已收进晴海收藏盒   ·   回家按 G 翻看"
	if d.moving:
		line = "布布    慢一点，等等我呀。"
		verb = "一起走"
	elif d.act!="": verb = {"splash":"扑通！","picnic":"好甜呀","shell":"收好啦","castle":"一起堆"}[d.act]
	if s.t.stamped>0.: hint = "合影已存入双熊相册，回家可以摆进相框。"
	elif s.speech>0.: hint = s.line
	c.paper(Rect2(24,604,976,90),28)
	c.flat.portrait(c,false,Vector2(69,649),26)
	c.flat.portrait(c,true,Vector2(113,649),26)
	c.text_at(line,Vector2(158,632),20,c.INK,0)
	c.text_at(hint,Vector2(158,665),16,c.TEAL,0)
	c.cta(Rect2(595,623,120,48),"近景" if d.wide else "远景","rail_view","V",true,17)
	c.cta(Rect2(725,623,120,48),"松手" if d.holding else "牵手","rail_hand","H",not d.holding,17)
	c.cta(Rect2(855,623,120,48),"合影","rail_snap","C",true,17)
	if d.moving or d.act!="":
		c.paper(Rect2(1018,604,236,90),28)
		c.text_at(verb,Vector2(1136,649),22,c.INK)
	else: c.cta(Rect2(1018,604,236,90),verb,"rail_go","E")
	var fade:float = s.dissolve()
	if fade>0.: c.draw_rect(c.SCREEN,Color(c.CREAM,fade))
	if s.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.92,s.flash*2.))
