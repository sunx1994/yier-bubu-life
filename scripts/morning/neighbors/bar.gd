extends RefCounted
const Book = preload("res://scripts/morning/neighbors/book.gd")
const INK := Color("17474bfa")
const TINT := [Color("297965"),Color("3d6790"),Color("a04e34")]

static func draw(c,s) -> void:
	c.draw_texture_rect(s.get_texture(),c.SCREEN,false)
	if s.journal:
		_journal(c,s)
		return
	var i:int = s.selected
	var step:int = s.book.step
	c.cta(Rect2(24,22,135,44),"手账","neighbors_book","J",true,17)
	c.cta(Rect2(172,22,137,44),"近看" if i<0 else "全景","neighbors_view","V",true,17)
	c.cta(Rect2(969,22,129,44),"拍照","neighbors_photo","C",true,17)
	c.cta(Rect2(1110,22,145,44),"回街上","neighbors_back","K",true,17)
	var count := 4 if step==4 else 3
	var start := 640-72*count
	c.box(Rect2(start-5,16,count*144+10,56),28,Color("fff8e9fb"),c.CREAM,2,4)
	for k in count:
		var r := Rect2(start+k*144,21,144,46)
		var hover:bool = c.hit(r,"neighbors_group" if k==3 else s.STOPS[k])
		if k==i or hover: c.box(r,24,INK if k==i else Color("ffdaa3"))
		c.text_at(str(k+1),r.get_center()-Vector2(44,0),17,c.GOLD if k==i else c.TEAL,1,true)
		c.text_at(Book.NAMES[k] if k<3 else "大合影",r.get_center()+Vector2(9,0),19,c.CREAM if k==i else c.INK)
		if s.book.can_help(k): c.disk(r.end-Vector2(13,35),5,Color("ed7160"))
	if i<0:
		for k in 3:
			var n:Node3D = s.people[k]
			var p:Vector2 = s.camera.unproject_position(n.position+Vector3.UP*3.99)
			p.x = clampf(p.x,119.,1161.)
			if p.y<110.: continue
			var rect := Rect2(p-Vector2(111,22),Vector2(222,44))
			var hot:bool = c.hit(rect,s.STOPS[k])
			c.box(rect,22,TINT[k] if not hot else INK,c.CREAM,2,3)
			c.text_at(Book.NAMES[k]+"  ·  "+s.book.routine(k),p,17,c.CREAM)
			c.hit(Rect2(p.x-56,p.y+28,112,157),s.STOPS[k])
	var text:String = s.notice if s.speech>0. else s.line
	var hint:String = Book.NEXT[step] if i!=3 else "拖动换角度    ·    照片可在手机相册里装框"
	var title:String = "松果集市" if i<0 else "好街坊" if i==3 else Book.JOBS[i]
	c.paper(Rect2(24,604,989,90),27)
	c.box(Rect2(43,625,115,48),24,TINT[i] if i>=0 and i<3 else INK)
	c.text_at(title,Vector2(100,649),18,c.CREAM)
	c.text_at(text,Vector2(178,633),19,c.INK,0)
	c.text_at(hint,Vector2(178,665),16,c.TEAL,0)
	var main := Rect2(1027,604,228,87)
	var aux := Rect2(814,624,178,47)
	if s.asking:
		c.cta(aux,Book.LIKES[i][1],"neighbors_other","F",true,17)
		c.cta(main,Book.LIKES[i][0],"neighbors_yes","E")
	elif i==3: c.cta(main,"拍下这一刻","neighbors_photo","C",false,20)
	else:
		if i>=0 and s.book.can_help(i): c.cta(aux,Book.ACTION[step],"neighbors_help","H",true,17)
		var verb := "聊一聊"
		if i<0: verb = "去找"+Book.NAMES[Book.WHO[step]] if step<4 else "去合影"
		elif s.token and s.book.has_gift(i): verb = "收下心意"
		c.cta(main,verb,"neighbors_talk","E")
	if s.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.91,s.flash*2.2))

static func _journal(c,s) -> void:
	c.draw_rect(c.SCREEN,Color("182c326b"))
	c.paper(Rect2(208,109,864,501),34)
	c.text_at("街坊手账",Vector2(257,160),28,c.INK,0)
	var l = s.book.life
	c.text_at("第 %d 天    %02d:%02d"%[l.day,l.minutes/60,l.minutes%60],Vector2(513,161),18,c.TEAL)
	c.cta(Rect2(886,135,139,44),"收好","neighbors_book","J",true,17)
	for i in 3:
		var y := 244+94*i
		var e:Dictionary = s.book.entry(i)
		var rect := Rect2(247,y-40,785,80)
		var hot:bool = c.hit(rect,s.STOPS[i])
		c.box(rect,20,Color("ffdaa4") if hot else Color("f9e7cb"))
		c.box(Rect2(261,y-23,97,46),23,TINT[i])
		c.text_at(Book.NAMES[i],Vector2(310,y),20,c.CREAM)
		c.text_at(Book.JOBS[i]+"    ·    "+s.book.routine(i),Vector2(387,y-15),18,c.INK,0)
		var note := "还没说过话"
		if e.days>0:
			note = "第 %d 天见过面"%e.last
			if e.taste>=0: note += "，记得你喜欢"+Book.LIKES[i][e.taste]
		c.text_at(note,Vector2(387,y+15),16,c.TEAL,0)
		c.text_at("见面 %d 天   ›"%e.days if e.days else "去认识   ›",Vector2(934,y),18,c.INK)
	c.text_at("花车的铃铛    ·    "+Book.NEXT[s.book.step],Vector2(257,545),19,c.INK,0)
	for j in 4: c.disk(Vector2(888+j*31,546),10,c.TEAL if j<s.book.step else Color("e8cdac"))
