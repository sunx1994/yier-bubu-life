extends RefCounted
const Corners = preload("res://scripts/morning/moving/corners.gd")
const Plan = preload("res://scripts/morning/moving/plan.gd")
const Flat = preload("res://scripts/flat.gd")
const CUT := {"shelf":Rect2(0,60,280,240),"lamp":Rect2(294,0,146,298),"plant":Rect2(452,84,184,216)}
const FOOT := {"shelf":Vector2(150,256),"lamp":Vector2(368,256),"plant":Vector2(548,256)}
const PINE := Color("205d55")
const PAPER := Color("fff9e9")
const MINT := Color("52e5ad")
const ROSE := Color("ff7572")
const EDGE := Color("dab790")

static func bounds(id:String,at:Vector2) -> Rect2:
	if id in Plan.GIFTS: return Corners.bounds(id,at)
	var r:Rect2 = CUT[id]
	return Rect2(at+(r.position-FOOT[id])*.5,r.size*.5).grow(-10)

static func piece(c,id:String,at:Vector2,night:bool) -> void:
	if id in Plan.GIFTS:
		var data = c.draft if c.draft and c.draft.editor and not c.draft.editor.comparing else c.nest
		Corners.draw(c,id,at,night,data.tones)
		return
	var r:Rect2 = CUT[id]
	if night and id=="lamp":
		c.draw_texture_rect(c.shade_tex,Rect2(at-Vector2(96,175),Vector2(190,196)),false,Color("ffbd485c"))
	c.shadow(at+Vector2(0,4),108 if id=="shelf" else 55,22 if id=="shelf" else 15,.42)
	c.draw_texture_rect_region(c.tex("morning/moving/pieces"),bounds(id,at).grow(10),r,Color("d3b4a4") if night else Color.WHITE)

static func tile(c,r:Rect2,ok:bool) -> void:
	var pts := PackedVector2Array()
	for p in [r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y),r.position]:
		pts.append(Flat.screen(p))
	var col := MINT if ok else ROSE
	c.draw_colored_polygon(pts,Color(col,.54))
	c.draw_polyline(pts,Color("17433994") if ok else Color("842838a3"),8,true)
	c.draw_polyline(pts,col,4,true)
	for p in pts: c.draw_circle(p,3.5,PAPER,true,-1,true)

static func room(c,v,s,data) -> void:
	var e = s.editor
	var night:bool = e.lighting(v.night_light(c.life))
	var active:String = e.held if e.moved else ""
	c.draw_rect(c.SCREEN,Color("254963"))
	c.lens = e.view()
	c.local_frame()
	v.backdrop(c,night)
	for item in v.UPGRADES:
		if item not in Plan.NAMES and data.placed(c.life,item): v.furnishing(c,item,night,data.swap)
	v.kitchen(c,night)
	v.guest(c)
	var keys := Plan.layers(Plan.bought(c.life,data.basket),v.positions,data.swap)
	for id in keys:
		if id!=active: v.furnishing(c,id,night,data.swap)
	if v.expanded: v.sofa_pose(c,2.8+sin(c.elapsed)*.2,night)
	else:
		# In the compact room the bears' heads hide the narrow strip behind the sofa.
		v.partner(c,night)
		v.avatar(c,night)
	if e.held in Plan.NAMES:
		for hint in e.hints:
			var pos:Vector2 = e.hint_at(hint)
			c.disk(pos,12,Color("297964e6"),PAPER,1.8)
			for axis in [Vector2.UP,Vector2.RIGHT]:
				c.draw_line(pos-5*axis,pos+5*axis,PAPER,2.3,true)
	if active in Plan.NAMES:
		tile(c,Plan.footprint(active,v.positions,data.swap).grow(.12),e.warning=="")
		var at := Flat.screen(Plan.point(active,v.positions,data.swap))
		piece(c,active,at-Vector2(0,6),night)
		c.draw_arc(at,9,0,TAU,24,PAPER,2,true)
		c.draw_circle(at,6,MINT if e.warning=="" else ROSE,true,-1,true)
	if e.held!="" and e.toy!="":
		for k in s.PERCH:
			if k=="shelf" and "shelf" not in keys: continue
			var p:Vector2 = v.perch_at(k,s.points,true)
			c.disk(p,36,Color("1e654b8c"),MINT if e.perch==k else PAPER,3)
			c.icon("heart",p,.75)
	v.show_pieces(c,data,night,false,true,e.toy if active!="" else "")
	if active!="" and e.toy!="":
		var p:Vector2 = e.view().affine_inverse()*e.pointer if e.perch=="" else v.perch_at(e.perch,s.points,true)
		c.mall.machine.draw_prize(c,s.Crane.TOYS.find(e.toy),p,.5)
	c.lens = Transform2D.IDENTITY
	c.local_frame()

static func grip(c,r:Rect2,id:String) -> void:
	var p := Vector2(r.end.x-10,r.position.y+13) if r.get_center().y>225 and r.get_center().y<288 and absf(r.get_center().x-640)<170 else r.end-Vector2(9,14)
	var hot:bool = c.hit(r,"nest_grab_"+id)
	c.disk(p,13 if hot else 11,Color("df8331") if hot else PINE,PAPER,1.7)
	for x in [-1,1]:
		for y in [-1,1]: c.draw_circle(p+Vector2(2.8*x,2.8*y),1.65,PAPER,true,-1,true)

static func card(c,s,i:int,id:String) -> void:
	var toy := id=="toy"
	var r := Rect2(34+167*i,599,157,88)
	var p := r.get_center()
	var active:bool = s.editor.held==id or (toy and s.editor.held.begins_with("toy"))
	var hot:bool = (not toy or s.selected!="") and c.hit(r,"nest_tray_"+id)
	var chosen:bool = not toy and s.placed(c.life,id)
	c.box(r,16,Color("ffe0a0") if active or hot else Color("e3f2e5") if chosen else PAPER,PINE if active or chosen else EDGE,2)
	var label:String
	var info:String
	if toy:
		label = s.selected if s.selected!="" else "玩偶"
		info = "拖到亮圈" if s.selected!="" else "去抓一只"
		if s.selected!="": c.mall.machine.draw_prize(c,s.Crane.TOYS.find(s.selected),p-Vector2(43,1),.49)
		else: c.icon("heart",p-Vector2(44,0),1.)
	else:
		var src:Rect2 = CUT[id]
		var size := src.size*minf(71./src.size.x,78./src.size.y)
		c.draw_texture_rect_region(c.tex("morning/moving/pieces"),Rect2(p-Vector2(43,0)-size*.5,size),src)
		label = Plan.NAMES[id]
		info = "已拥有" if c.life.get(id) else ("待付 " if chosen else "")+str(c.PRICES[id])+" 币"
	c.text_at(label,p+Vector2(27,-12),18)
	c.text_at(info,p+Vector2(27,15),15,PINE if chosen else c.FAINT)

static func bar(c,s) -> void:
	var e = s.editor
	if e.held=="":
		for id in Plan.layers(Plan.bought(c.life,s.basket),s.points,s.swap):
			grip(c,e.view()*bounds(id,Flat.screen(Plan.point(id,s.points,s.swap))),id)
		for k in s.toys:
			grip(c,e.view()*Rect2(c.flat.perch_at(k,s.points,true)-Vector2(22,23),Vector2(44,46)),"toy_"+k)
	c.cta(Rect2(18,16,96,50),"图册","nest_items","",true,18)
	c.paper(Rect2(127,15,220,53),25)
	for i in 2:
		var r := Rect2(133+i*106,21,102,41)
		var on:bool = e.gifts==(i==1)
		var hot:bool = c.hit(r,"nest_gifts" if i else "nest_basics")
		c.box(r,19,PINE if on else Color("ffda8e") if hot else Color("f6e8d4"))
		c.text_at("新摆件" if i else "家具",r.get_center(),18,PAPER if on else c.INK)
	var line:String = s.line
	if e.held!="":
		if not e.moved: line = "试试带加号的空位，右键放回原处。" if e.toy=="" else "把玩偶拖到发亮的位置。"
		else: line = "这里可以放，松手试试看。" if e.pressing else "这里可以放，再点一下就好。"
	if e.warning!="": line = e.warning
	c.box(Rect2(363,15,518,53),26,Color("8f3d39") if e.warning!="" else Color("183937f5"),EDGE,1.6,4)
	c.flat.portrait(c,true,Vector2(394,42),21)
	c.text_at("布布",Vector2(439,42),16,Color("ffda8e"))
	var font_size := mini(18,floori(394.*18./maxf(1.,c.face.get_string_size(line,0,-1,18).x)))
	c.text_at(line,Vector2(667,42),font_size,PAPER)
	var night:bool = e.lighting(c.flat.night_light(c.life))
	var light := Rect2(898,16,108,50)
	c.box(light,24,Color("ffdf9b") if c.hit(light,"nest_light") else PAPER,c.INK,2,4)
	c.icon("sun" if night else "moon",Vector2(925,41),.77)
	c.text_at("日景" if night else "夜景",Vector2(968,41),17)
	for i in 2:
		var r := Rect2(1019+125*i,16,115,49)
		var label := "撤销" if i==0 else "重做"
		var key := "Z" if i==0 else "Y"
		if (e.undo if i==0 else e.redo).is_empty():
			c.box(r,17,Color("173642b8"),Color("82a5a6"),1.5)
			c.text_at(key+"   "+label,r.get_center(),18,Color("bed1ce"))
		else: c.cta(r,label,"nest_undo" if i==0 else "nest_redo",key,true,18)
	c.paper(Rect2(18,584,1244,118),26)
	if e.gifts:
		Corners.tray(c,s)
		return
	for i in 4: card(c,s,i,["shelf","lamp","plant","toy"][i])
	c.draw_line(Vector2(707,602),Vector2(707,684),EDGE,1.6)
	c.cta(Rect2(724,613,141,55),"恢复预设","nest_reset","",true,17)
	c.cta(Rect2(878,613,141,55),"放弃试摆","nest_back","",true,17)
	c.cta(Rect2(1033,599,207,53),"一起看看","nest_review","E",false,20)
	c.text_at("现有 %d  ·  待付 %d 币"%[c.life.coins,s.total(c)],Vector2(1136,677),16,PINE if s.total(c)<=c.life.coins else Color("a74744"))
