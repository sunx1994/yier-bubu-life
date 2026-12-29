extends "res://scripts/morning/comfort/view.gd"
const Program = preload("res://scripts/morning/friday/show.gd")
const Film = Program.Shorts
const REEL := "morning/friday/"

func header(c) -> void:
	if c.breakfast.arrival=="film":
		banner(c,"一起","去沙发看看票根  ·  Esc 取消","heart")
	elif c.life.place=="home" and c.note_time>0 and c.note.begins_with("布布：") and not Program.memory(c.life,1).is_empty() and c.phase==c.Phase.FREE:
		banner(c,"布布",c.note.trim_prefix("布布："),"heart")
	else: super.header(c)

func bedside_line(c) -> String:
	var m := Program.memory(c.life)
	if m.is_empty() or hug_again: return super.bedside_line(c)
	if m.answer=="us": return "喜欢的话，以后都留你旁边的位置。"
	if m.answer=="story": return "晚安，梦里接着看下半场。"
	return super.bedside_line(c)

func friday_scene(c,s) -> void:
	match s.scene:
		"invite":
			var k := smoothstep(0.,.82,s.age)
			var point:Vector2 = c.life.position-Vector2(c.camera_x-63,c.camera_y+90)
			var zoom := 1.+1.12*k
			var offset := (Vector2(640,300)-point)*k+point*(1.-zoom)
			c.lens = Transform2D(0.,Vector2.ONE*zoom,0.,offset.clamp(Vector2(1280,720)*(1.-zoom),Vector2.ZERO))
			c.local_frame()
			c.street()
			c.lens = Transform2D.IDENTITY
			c.local_frame()
		"playing": project(c,s)
		"offer","share","credits": close_seats(c,s)
		"talk","reply","souvenir","put_away": ticket_home(c,s)

func ticket_home(c,s) -> void:
	var t:float = s.age if s.scene=="talk" else (1.23-s.age if s.scene=="put_away" else 3.)
	var k := smoothstep(0.,1.22,t)
	var focus := Vector2(640,282)
	var zoom := 1.+2.35*k
	var offset := (focus-COUCH_CENTER)*k+COUCH_CENTER*(1.-zoom)
	c.lens = Transform2D(0.,Vector2.ONE*zoom,0.,offset.clamp(Vector2(1280,720)*(1.-zoom),Vector2.ZERO))
	c.local_frame()
	backdrop(c,true)
	decorate(c,true,false)
	kitchen(c,true)
	guest(c)
	if t<1.1: sofa_pose(c,t)
	else:
		var u := smoothstep(1.1,2.21,t)*.59
		if s.scene=="reply": u += .41*smoothstep(1.31,2.29,s.age)
		if s.scene in ["souvenir","put_away"]: u = 1.
		var h := FRAME*352./288.
		c.shadow(COUCH_CENTER+Vector2(0,49),212,43,.52)
		c.local_frame(COUCH_CENTER+Vector2(0,sin(c.elapsed*2.4)*.81),.036)
		c.draw_texture_rect(c.tex(REEL+"stub%02d"%roundi(u*8.)),Rect2(-FRAME,-h*.5,2.*FRAME,h),false,WARM)
		if u>.96: c.icon("heart",Vector2(0,-60),.78)
	c.lens = Transform2D.IDENTITY
	c.local_frame()

# The same two live shorts as the original cinema. Frame the projection with
# house lights, side curtains and the second row, then cut to a reverse angle.
func auditorium(c,dark:bool) -> void:
	var top := Color("100f26") if dark else Color("23162a")
	var bottom := Color("39243d") if dark else Color("773139")
	c.draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(1280,0),Vector2(1280,720),Vector2(0,720)]),PackedColorArray([top,top,bottom,bottom]))
	for side: int in [-1,1]:
		for j in 5:
			var x := 640+side*(522+j*30)
			c.box(Rect2(x-21,-50,42,730),20,Color("461629") if dark else Color("782837"))
			c.box(Rect2(x-17,-50,17,725),8,Color("642036") if dark else Color("ad3946"))
		for y in [166,407]:
			var p := Vector2(640+side*568,y)
			c.draw_texture_rect(c.shade_tex,Rect2(p-Vector2(72,62),Vector2(144,124)),false,Color(1,.58,.14,.35))
			c.box(Rect2(p-Vector2(14,23),Vector2(28,46)),11,Color("ffd688"),Color("b46a36"),3)
			c.box(Rect2(p+Vector2(-17,16),Vector2(34,8)),4,Color("844334"))
	for j in 11:
		var x := 640+(j-5)*114
		c.box(Rect2(x-56,504,112,203),25,Color("3b1429"),Color("240f23"),5)
		c.box(Rect2(x-50,510,100,86),21,Color("641f35"))
		c.box(Rect2(x-26,550,52,6),3,Color("ae5550"))

func project(c,s) -> void:
	auditorium(c,true)
	var t:float = s.elapsed_film
	var progress := smoothstep(0.,1.35,t)*(1.-smoothstep(9.46,11.,t))
	var width := 782.+142.*progress
	var height := width*.5625
	var at := Vector2(640,273+7*progress)
	var area := Rect2(at-Vector2(width,height)*.5,Vector2(width,height))
	var tint := Color("ffdba6") if s.film==0 else Color("b3d9ff")
	c.draw_texture_rect(c.shade_tex,area.grow(139),false,Color(tint,.33))
	c.box(area.grow(14),8,Color("100e21"),Color("664354"),2)
	c.local_frame(area.position,0.,Vector2.ONE*width/960.)
	Film.paint(c,s.film,t)
	c.local_frame()
	for side: int in [-1,1]:
		var x := 640+side*115
		var y := 684+int(38*progress)
		var tilt := sin(.82*t+side*.72)*.044-side*.038
		var p := Vector2(x,y+sin(c.elapsed*2.7+side)*1.6)
		var color := Color("ad8497").lerp(tint,.31+.055*sin(t*3.))
		if side>0: c.image_at("morning/back0",p,263,.936,false,tilt,color)
		else: c.paint_bear("back",p,255.,false,tilt,color)
		c.box(Rect2(x-115,622,230,160),39,Color("611e37"),Color("290f22"),7)
		c.box(Rect2(x-109,629,218,142),36,Color("45142b"),Color("902d44"),3)
		c.box(Rect2(x-28,650,56,32),9,Color("25132b"),Color("ae7048"),2)
		c.text_at("03" if side<0 else "04",Vector2(x,666),18,Color("ffdc95"),1,true)
	for x in [23,253,1027,1257]:
		c.box(Rect2(x-116,598,232,190),39,Color("40102a"),Color("240d20"),8)
		c.box(Rect2(x-107,607,214,155),35,Color("310e22"))
	if t<.52: c.draw_rect(c.SCREEN,Color(.05,.03,.11,.83*(1.-smoothstep(0.,.52,t))))

func close_seats(c,s) -> void:
	auditorium(c,false)
	for side: int in [-1,1]:
		c.polygon([Vector2(640+side*52,-80),Vector2(640+side*531,535),Vector2(640+side*23,584)],Color(.75,.78,1.,.055))
	for i in 52:
		var p := Vector2(fposmod(181.*i+6*c.elapsed,1178)+51,119+fposmod(61*i-8*c.elapsed,401))
		c.draw_circle(p,1.2+i%2,Color(1,.74,.45,.15+.14*sin(c.elapsed+i*.5)))
	var key := "watch" if c.life.flags.has("popcorn") else "plain"
	var f := 2.
	if s.scene=="share":
		key = s.shared if s.shared!="both" else ("give" if s.first=="take" else "take")
		f = 20.*clampf((s.age-.08)/2.21,0.,1.)
	elif s.scene=="credits": f = 4.*smoothstep(.22,1.48,s.age)
	else: f = 2.*smoothstep(.1,1.01,s.age)
	var width := 924.+22.*smoothstep(0.,2.6,s.age) if s.scene=="credits" else 932.
	var h := width*502./824.
	var light := Color("ffe4c5") if s.scene=="credits" else (Color("ffe4cd") if s.film==0 else Color("e1e6ff"))
	var tint := light.lerp(Color.WHITE,.177+.111*cos(c.elapsed*4.1))
	c.draw_texture_rect(c.tex(REEL+key+"%02d"%roundi(f)),Rect2(640-width*.5,553.-h,width,h),false,tint)
	for j in 5:
		c.box(Rect2(j*265-20,528+abs(j-2)*19,260,210),43,Color("5b1831"),Color("2d1024"),6)
		c.box(Rect2(j*265-9,539+abs(j-2)*19,238,210),36,Color("461329"))
	if s.scene=="credits" and s.age>1.25:
		c.icon("heart",Vector2(640,101),smoothstep(1.25,1.61,s.age))
	if s.scene=="offer" and s.age>1.45:
		c.draw_arc(Vector2(638,412),58.+3.*sin(c.elapsed*4.),0,TAU,64,Color("ffde86"),2.,true)

# The stub uses the same reel and the answer just saved at the sofa.
func ticket_card(c,s) -> void:
	var k := smoothstep(0.,.43,s.age)
	var y := 388.+(1.-k)*352.
	var red := Color("ab4850")
	var gold := Color("dda466")
	c.draw_rect(c.SCREEN,Color(.08,.025,.09,.28*k))
	c.local_frame(Vector2(637,y+88),-.047)
	c.box(Rect2(-399,-99,798,198),16,Color("ebb577"),red,4.)
	c.local_frame()
	c.paper(Rect2(240,y,800,198),17)
	c.box(Rect2(253,y+13,774,172),11,Color("fff1cd"),gold,2.)
	c.box(Rect2(269,y+27,252,144),8,Color("492934"))
	Film.poster(c,s.film,Vector2(395,y+99),240.)
	c.text_at("北街影院   ·   周五   "+c.life.clock(c.life.flags.screening),Vector2(685,y+45),19,red)
	c.text_at(Film.TITLES[s.film],Vector2(685,y+95),32)
	var line := "最喜欢的，是你偷偷笑的那一幕。" if s.answer=="us" else "最喜欢"+Program.moment(s.film)+"那一幕。"
	c.text_at(line,Vector2(685,y+148),17,c.TEAL)
	for i in 12:
		c.draw_line(Vector2(850,y+8+i*16),Vector2(850,y+15+i*16),gold,2.)
	for edge in [y,y+198.]: c.draw_circle(Vector2(850,edge),9.,red)
	portrait(c,false,Vector2(906,y+53),24)
	portrait(c,true,Vector2(969,y+53),24)
	c.icon("heart",Vector2(937,y+39),.58)
	c.text_at("第 2 排",Vector2(938,y+105),19,red)
	c.text_at("03  +  04",Vector2(938,y+146),23,red,1,true)

func friday_controls(c,s) -> void:
	if s.scene=="put_away": return
	if s.scene=="souvenir": ticket_card(c,s)
	var cinema:bool = s.scene in ["playing","offer","share","credits"]
	if not s.stopped and s.scene=="playing":
		c.cta(Rect2(1100,637,134,46),"暂停","fri_cancel","",true,18)
		return
	var lines:Array = s.lines(c)
	var keys:Array = s.options(c.life)
	if s.stopped: c.draw_rect(c.SCREEN,Color(.06,.03,.14,.55))
	if cinema or s.scene in ["talk","reply"]:
		var title:String = Program.Shorts.TITLES[s.film]
		var label := "第 2 排   ·   "+title if cinema else "周五票根   ·   "+title
		c.box(Rect2(465 if cinema else 29,22,350,46),22,Color("241929eb"),Color("ddac72"),2.)
		c.text_at(label,Vector2(640 if cinema else 204,45),20,Color("ffdea3"))
	if s.scene in ["invite","talk","reply","gather","ready","offer"]:
		var exit := "稍后再说" if s.scene=="invite" else ("继续看" if s.scene=="offer" else "先等等")
		c.cta(Rect2(1062,22,186,45),"Esc  "+exit,"fri_cancel","",true,17)
	if lines[1]!="":
		var y := 540 if not keys.is_empty() else 576
		c.paper(Rect2(150,y,980,139 if not keys.is_empty() else 88),26)
		if lines[0]!="":
			portrait(c,lines[0]=="布布",Vector2(204,y+43),29)
			c.text_at(lines[0],Vector2(272,y+43),20,c.TEAL)
		c.text_at(lines[1],Vector2(682,y+43),22)
	if keys.is_empty(): return
	if s.scene=="offer": c.hit(Rect2(574,313,128,147),"fri_take")
	var w := 214. if keys.size()==4 else 274.
	for i in keys.size():
		var id:String = keys[i]
		var label:String = Program.LABELS[id]
		if id=="fri_late" and s.scene=="ready": label = "免费改到 20:30"
		if id=="fri_more" and s.first=="give": label = "接过这一颗"
		if id=="fri_begin" and c.life.minutes<c.life.flags.screening: label = "等到 "+c.life.clock(c.life.flags.screening)+" 开场"
		if id=="fri_story": label = Program.moment(s.film)
		var x := 640.-.5*w+(i-.5*(keys.size()-1))*(w+16.)
		c.cta(Rect2(x,614,w,49),label,id,"E" if keys.size()==1 else str(i+1),i>0,19)
