extends RefCounted
const Looks = preload("res://scripts/morning/closet/looks.gd")
const GREEN := Color("205e56")
const TEA := Color("35786b")
const GOLD := Color("f9b753")
const EDGE := Color("dfbc97")
const PAPER := Color("fff9ec")
const BLUSH := [Color("f6ead6"),Color("ffe4dc"),Color("deeff5"),Color("dceee1"),Color("f0e5fa"),Color("dcece1")]
const STAGE := Rect2(0,0,778,720)

static func hanger(c,p:Vector2) -> void:
	c.draw_arc(p+Vector2(-1,-9),5,-PI,PI*.5,16,c.CREAM,2.5,true)
	c.draw_polyline(PackedVector2Array([p+Vector2(0,-4),p,p+Vector2(-16,8),p+Vector2(-16,10),p+Vector2(16,10),p+Vector2(16,8),p]),c.CREAM,2.5,true)

static func entry(c) -> void:
	var at:Vector2 = c.flat.camera*Vector2(867,181)
	var r := Rect2(at-Vector2(63,20),Vector2(126,40))
	c.hit(c.flat.camera*Rect2(826,171,78,107),"style_open")
	c.box(r,20,TEA if c.hit(r,"style_open") else GREEN,Color("fae5c0"),2,4)
	hanger(c,at-Vector2(38,0))
	c.text_at("衣柜",at+Vector2(1,0),18,PAPER)
	c.box(Rect2(at+Vector2(28,-12),Vector2(23,24)),6,Color("fff1d5"))
	c.text_at("I",at+Vector2(39,0),16,c.INK,1,true)

static func chip(c,r:Rect2,id:String,title:String,on:=false) -> void:
	var hot:bool = c.hit(r,"style_"+id)
	c.box(r,20,GREEN if on else Color("ffdfab") if hot else PAPER,GREEN if on else EDGE,2,2)
	c.text_at(title,r.get_center(),17,PAPER if on else c.INK)

static func preview(c,s,v) -> void:
	c.draw_texture_rect_region(v.get_texture(),STAGE,Rect2(251,0,778,720))
	c.hit(STAGE,"style_spin")
	# Hang the dialogue in the top margin. Keep names clear of the hats.
	var w := maxf(325.,c.face.get_string_size(s.line,0,-1,19).x+117.)
	c.box(Rect2(389-w*.5,23,w,53),26,Color("193e40f5"),EDGE,1,5)
	c.flat.portrait(c,s.who==0,Vector2(419-w*.5,49),21)
	c.text_at("布布" if s.who==0 else "一二",Vector2(468-w*.5,49),17,GOLD)
	c.text_at(s.line,Vector2(436,49),19,PAPER)
	var x:int = 210+s.who*358
	c.box(Rect2(x-49,620,98,5),3,GREEN)
	for side in [-1,1]:
		var p := Vector2(389+side*325,666)
		var hot:bool = c.hit(Rect2(p-Vector2(29,26),Vector2(58,52)),"style_left" if side<0 else "style_right")
		c.disk(p,25,GOLD if hot else PAPER,c.INK,2)
		c.draw_polyline(PackedVector2Array([p+Vector2(-side*4,-8),p+Vector2(side*5,0),p+Vector2(-side*4,8)]),c.INK,3,true)
	chip(c,Rect2(106,643,139,46),"front","转回正面")
	chip(c,Rect2(256,643,146,46),"walk","走两步",s.pose==1)
	chip(c,Rect2(413,643,107,46),"hi","挥挥手",s.pose==2)
	c.cta(Rect2(532,640,139,46),"合影","style_snap","C",false,18)
	if s.flash>0.: c.draw_rect(STAGE,Color(1.,.976,.91,minf(.87,s.flash*3.)))

static func card(c,s,n:int,i:int,cols:int) -> void:
	var w := 210 if cols==2 else 137
	var at := Vector2(807+(224 if cols==2 else 149)*(i%cols),211+177*(i/cols))
	var r := Rect2(at,Vector2(w,163))
	var on:bool = s.selected()==n
	var hot:bool = c.hit(r,"style_pick_"+str(n))
	c.box(r,21,Color("fffdfa") if not hot else Color("fff1ca"),GREEN if on else GOLD if hot else EDGE,4 if on else 1,4)
	c.box(Rect2(at+Vector2(8,8),Vector2(w-16,114)),16,BLUSH[n])
	var center := at+Vector2(w*.5,65)
	if s.tab>=4 and n==0:
		c.draw_arc(center,22,0,TAU,40,Color("bc9774"),3,true)
		c.draw_line(center+Vector2(-15,15),center+Vector2(15,-15),Color("bc9774"),3,true)
	else:
		var size := Vector2(150,108) if s.tab==0 else Vector2(138,99)
		if cols==3: size *= .86
		var source := Rect2(Looks.cell(s.who,s.tab,n)*Vector2i(300,216),Vector2i(300,216))
		c.draw_texture_rect_region(c.tex("morning/closet/catalogue"),Rect2(center-size*.5,size),source)
	var label:String = Looks.LABELS[s.tab][n]
	if n>=4:
		if s.tab==0 and s.count_owned(s.who,n)<4:
			label += " %d/4"%s.count_owned(s.who,n)
		for t in range(1,5):
			var record = s.purchases.get(Looks.piece(s.who,t,n))
			if (s.tab==0 or s.tab==t) and record and record.from!=s.who:
				c.icon("heart",at+Vector2(21,23),.62)
				break
	c.text_at(label,at+Vector2(w*.5,140),16 if cols==3 else 19,GREEN if on else c.INK)
	if on:
		var p := at+Vector2(w-26,26)
		c.disk(p,14,GREEN,PAPER,1.5)
		c.draw_polyline(PackedVector2Array([p+Vector2(-6,0),p+Vector2(-1,5),p+Vector2(7,-5)]),PAPER,2.8,true)

static func draw(c,s,v) -> void:
	c.buttons.clear()
	c.draw_rect(c.SCREEN,Color("f6e5cd"))
	if v: preview(c,s,v)
	c.draw_rect(Rect2(778,0,502,720),Color("fff3de"))
	c.draw_rect(Rect2(775,0,6,720),Color("a57750"))
	c.draw_rect(Rect2(781,0,4,720),Color("edbf8c"))
	c.disk(Vector2(834,45),23,GREEN)
	hanger(c,Vector2(834,45))
	c.text_at("我们的衣柜",Vector2(871,45),28,c.INK,0)
	chip(c,Rect2(1091,25,150,40),"match","穿成一对")
	for i in 2:
		var r := Rect2(807+224*i,85,210,55)
		var hot:bool = c.hit(r,"style_who_"+str(i))
		var on:bool = s.who==i
		c.box(r,28,GREEN if on else Color("ffdea2") if hot else PAPER,GREEN if on else EDGE,2)
		c.flat.portrait(c,i==1,r.get_center()-Vector2(47,0),22)
		c.text_at("一二" if i==0 else "布布",r.get_center()+Vector2(18,0),21,PAPER if on else c.INK)
	for i in Looks.TABS.size():
		var r := Rect2(805+73*i,152,73,43)
		var hot:bool = c.hit(r,"style_tab_"+str(i))
		var on:bool = i==s.tab
		if on or hot: c.box(r.grow(-2),17,Color("ffda90") if on else Color("ffe7bd"))
		c.text_at(Looks.TABS[i],r.get_center(),18,c.INK if on else Color("785744"))
	var options:Array = s.choices()
	for i in options.size(): card(c,s,options[i],i,3 if options.size()>4 else 2)
	if s.tab==5:
		c.text_at("背上小包，转个身看看。",Vector2(1024,432),20,GREEN)
		c.text_at("骑车时，前座会先把包收好。",Vector2(1024,470),17,c.FAINT)
	c.text_at("拖动双熊转身  ·  Tab 换人  ·  方向键旋转",Vector2(1025,578),17,TEA)
	c.text_at("爱心是对方送的  ·  点套装穿上已拥有的单品" if options.size()>4 else "在家和出门都穿这身，睡前换回睡衣",Vector2(1025,606),16,c.FAINT)
	c.cta(Rect2(807,633,159,53),"不换了","style_cancel","",true,20)
	c.cta(Rect2(981,633,260,53),"就这样穿","style_save","E",false,21)

