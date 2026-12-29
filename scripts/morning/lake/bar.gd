extends RefCounted
const TEAL := Color("184749f5")
const NAMES := ["划船","钓鱼","喂小鸭","合影"]

static func draw(c,s) -> void:
	c.draw_texture_rect(s.get_texture(),c.SCREEN,false)
	c.cta(Rect2(25,22,134,46),"秋千","swing_open","G",true,17)
	c.cta(Rect2(171,22,134,46),"草地","meadow_open","T",true,17)
	c.cta(Rect2(962,22,136,46),"远景" if s.close else "近景","lake_view","V",true,17)
	c.cta(Rect2(1110,22,145,46),"回街上","lake_back","K",true,17)
	c.box(Rect2(349,17,582,56),28,Color("fffaebfa"),c.CREAM,2,4)
	for i in 4:
		var r := Rect2(354+143*i,22,141,46)
		var on:bool = s.mode==s.TYPES[i]
		var hover:bool = c.hit(r,"lake_"+s.TYPES[i])
		if on or hover: c.box(r,22,TEAL if on else Color("ffe7be"))
		c.text_at(str(i+1),r.get_center()-Vector2(43,0),16,c.GOLD if on else c.TEAL,1,true)
		c.text_at(NAMES[i],r.get_center()+Vector2(11,0),20,c.CREAM if on else c.INK)
	c.paper(Rect2(24,605,988,90),27)
	c.flat.portrait(c,false,Vector2(71,650),29)
	c.flat.portrait(c,true,Vector2(124,650),29)
	var title := ""
	var hint := ""
	var main := ""
	var other := ""
	var who := "一二" if s.turn==0 else "布布"
	match s.mode:
		"row":
			title = "一起划了 %d 桨    ·    "%s.strokes+("去灯塔" if s.forward>0 else "回码头")
			hint = "A / D 调方向    ·    S 停船    ·    C 随手拍"
			main = "划桨中" if s.stroke>0. else "再划一桨" if s.strokes else "一起划"
			other = "往回划" if s.forward>0 else "向前划"
			c.cta(Rect2(601,624,117,48),"向左","lake_left","A",true,16)
			c.cta(Rect2(730,624,117,48),"向右","lake_right","D",true,16)
			c.box(Rect2(1081,94,171,38),19,TEAL)
			c.text_at(["左转两格","左转一格","直行","右转一格","右转两格"][s.course+2],Vector2(1166,113),16,c.CREAM)
		"fish":
			var bite:bool = s.cast=="wait" and s.elapsed>=s.BITE
			title = "鱼漂沉了，快提竿！" if bite else who+"在钓鱼    ·    放归 %d 条"%s.caught
			hint = "现在按 E 提竿" if bite else "等鱼漂下沉或进入绿格再按 E"
			main = "放归中" if s.cast=="land" else "快提竿！" if bite else "提竿" if s.cast=="wait" else "抛竿"
			if s.cast=="": other = "换人"
			if s.cast=="wait":
				var x:float = s.BITE/s.ESCAPE*260.
				c.box(Rect2(563,638,260,22),11,Color("dfcbb1"))
				c.box(Rect2(563+x,638,260-x,22),11,Color("39b492"))
				c.disk(Vector2(567+252*s.elapsed/s.ESCAPE,649),10,c.GOLD,c.INK,2)
		"feed":
			title = "小鸭一家    ·    分享了 %d 次豌豆"%s.fed
			hint = who+"拿着豌豆    ·    两只熊轮流喂"
			main = "小鸭游来啦" if s.feeding else who+"来喂"
			if not s.feeding: other = "换人"
		"pose":
			title = ["牵牵手","和小鸭打招呼","看着你笑"][s.pose]
			hint = "拖动取景    ·    V 远近景    ·    照片存入双熊相册"
			main = "拍下来"
			other = "换姿势"
	c.text_at(s.line if s.speech>0. else title,Vector2(169,634),19,c.INK,0)
	c.text_at(hint,Vector2(169,665),16,c.TEAL,0)
	if other!="": c.cta(Rect2(859,624,137,48),other,"lake_pair","H",true,17)
	if s.mode in ["fish","feed"]: c.cta(Rect2(25,162,134,45),"合影","lake_photo","C",true,17)
	c.cta(Rect2(1028,605,225,87),main,"lake_photo" if s.mode=="pose" else "lake_action","E",false,22)
	if s.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.91,s.flash*2.2))
