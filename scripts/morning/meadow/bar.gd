extends RefCounted
const TEAL := Color("184749f5")
const TYPE := ["放风筝","接飞盘","去野餐"]

static func draw(c,s) -> void:
	c.draw_texture_rect(s.get_texture(),c.SCREEN,false)
	c.cta(Rect2(29,22,165,46),"荡秋千","swing_open","G",true,18)
	c.cta(Rect2(207,22,150,46),"去划船","lake_open","L",true,18)
	c.cta(Rect2(942,22,138,46),"远景" if s.close else "近景","meadow_view","V",true,18)
	c.cta(Rect2(1094,22,157,46),"回街上","meadow_back","K",true,18)
	c.box(Rect2(389,17,502,56),28,Color("fffaebfa"),c.CREAM,2,4)
	for i in 3:
		var r := Rect2(395+164*i,22,162,46)
		var on:bool = s.photo_kind==s.TYPES[i]
		var hover:bool = c.hit(r,"meadow_"+s.TYPES[i])
		if on or hover: c.box(r,22,TEAL if on else Color("ffe7be"))
		c.text_at(str(i+1),r.get_center()-Vector2(48,0),16,c.GOLD if on else c.TEAL,1,true)
		c.text_at(TYPE[i],r.get_center()+Vector2(11,0),20,c.CREAM if on else c.INK)
	c.paper(Rect2(24,605,988,90),27)
	c.flat.portrait(c,false,Vector2(71,650),29)
	c.flat.portrait(c,true,Vector2(124,650),29)
	var title := ""
	var hint := ""
	var main := ""
	var other := ""
	match s.photo_kind:
		"kite":
			title = "今天的风，刚好适合放风筝。"
			hint = ("一二" if s.holder==0 else "布布")+"握着线轴    ·    放线 %d / 3"%s.reel
			main = ["一起跑","放长线","再飞高些","往回收"][s.reel]
			other = "递线轴"
			c.cta(Rect2(574,624,130,48),"收线","meadow_reel","S",true,17)
			c.box(Rect2(1092,92,159,39),19,TEAL)
			c.text_at("风力",Vector2(1130,111),16,c.CREAM)
			for j in 7:
				c.box(Rect2(1160+j*11,118-j*1.5,7,6+j*1.5),3,c.GOLD if j<s.wind*7. else Color("547373"))
		"disc":
			title = "一二拿着飞盘" if s.thrower==0 else "布布拿着飞盘"
			hint = "连着接了 %d 次    ·    最佳 %d 次    ·    进绿格按 E 接住"%[s.rally,s.best]
			main = "捡回来" if s.dropped else ("接稳啦" if s.caught else "接住！") if s.flying else "扔飞盘"
			c.box(Rect2(568,638,239,22),11,Color("dfcbb1"))
			c.box(Rect2(568+239*s.CATCH_FROM,638,239*(1.-s.CATCH_FROM),22),11,Color("39b492"))
			c.disk(Vector2(571+232*minf(s.progress,1.),649),10,c.GOLD,c.INK,2)
		"picnic":
			title = "布布带了一篮草莓。" if s.shared==0 else "一起分享了 %d 颗草莓。"%s.shared
			hint = "把草莓递给对方    ·    H 碰杯    ·    C 合影"
			main = "碰杯中" if s.meal=="cups" else "分享中" if s.meal!="" else "喂一二" if s.giver==1 else "喂布布"
			other = "碰杯"
	c.text_at(s.line if s.speech>0. else title,Vector2(169,634),19,c.INK,0)
	c.text_at(hint,Vector2(169,665),16,c.TEAL,0)
	if other!="": c.cta(Rect2(716,624,140,48),other,"meadow_pair","H",true,17)
	c.cta(Rect2(868,624,128,48),"合影","meadow_photo","C",true,17)
	c.cta(Rect2(1028,605,225,87),main,"meadow_action","E",false,22)
	if s.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.91,s.flash*2.2))
