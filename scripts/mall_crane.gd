extends RefCounted
## Pine Mall's free timing game. The caller owns the daily prize and all
## changes to Life. Neither choosing a toy nor lifting it counts as delivery.
const TOYS := ["蜂蜜小熊","草莓兔","薄荷猫","布丁小鸭","蓝莓企鹅"]
const FUR := [Color("ffc370"),Color("ffabb5"),Color("89dfc8"),Color("ffe16a"),Color("92c8fb")]
const ACCENTS := [Color("4fc5af"),Color("d85369"),Color("f37855"),Color("62b1ed"),Color("8e83d5")]
const RAIL_START := 395.
const RAIL_END := 979.
const SPEED := 118.
const HATCH := 307.
const FLOOR_Y := 404.
const HIGH := 211.
const LOW := FLOOR_Y - 60.
const MARGIN := 31.
const DIP := .68
const GRIP := .96
const LIFT := 1.60
const TRAVEL := 2.76
const OPEN := 2.98
const LAND := 3.33
const FINISH := 3.54
const NAVY := Color("2f4c5a")
const ROSE := Color("ce4948")
const MILK := Color("fff6dc")
const EYES := Color("4b3536")
const METAL := Color("adc6cd")
const GLASS := Rect2(235,150,810,332)

var result:int=0
var prize:String=""
var clock:=0.
var x:=RAIL_START
var held:=-1
var cycle:=-1.
var velvet:Texture2D

func start() -> void:
	clock=0.
	x=RAIL_START
	held=-1
	cycle=-1.
	result=0
	prize=""

func can_close() -> bool:
	return cycle<0. or result!=0

func _slot(i:int) -> float:
	return 454.+126.*i

func drop() -> void:
	if result<0:
		start()
		return
	if cycle>=0.: return
	# Latch the carriage at input time. Every target has an identical window
	# and there is no random failure once the jaws surround a plush.
	cycle=0.
	for i in TOYS.size():
		if absf(x-_slot(i))<=MARGIN:
			held=i
			break

func tick(c,dt:float) -> void:
	clock+=dt
	if cycle<0.:
		x=RAIL_START+pingpong(clock*SPEED,RAIL_END-RAIL_START)
		return
	if result!=0: return
	var previous:=cycle
	cycle+=dt
	if previous==0.: c.play_cue("scan")
	if previous<DIP and cycle>=DIP: c.play_cue("stamp")
	if held<0:
		if cycle>=LIFT:
			result=-1
			c.play_cue("no")
		return
	if previous<LIFT and cycle>=LIFT: c.play_cue("pop")
	if previous<LAND and cycle>=LAND: c.play_cue("bell")
	if cycle>=FINISH:
		prize=TOYS[held]
		result=1

# One reusable, softly shaded sphere. Different ellipses use the same
# upper-left key light so the faces, ears and little paws stay dimensional.
func _make_velvet() -> Texture2D:
	var img:=Image.create(128,128,false,Image.FORMAT_RGBA8)
	for j in 128:
		for i in 128:
			var p:=(Vector2(i,j)-Vector2(63.5,63.5))/63.
			var r:=p.length_squared()
			if r>=1.02: continue
			var z:=sqrt(maxf(0.,1.-r))
			var light:=-.34*p.x-.64*p.y+.69*z
			var v:=clampf(.79+.19*light+.06*z,0.,1.)
			img.set_pixel(i,j,Color(minf(v+.035,1.),v,v-.008,1.-smoothstep(.965,1.015,r)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _ball(c,p:Vector2,w:float,h:float,color:Color) -> void:
	var size:=Vector2(w,h)
	c.draw_texture_rect(velvet,Rect2(p-.5*size,size),false,color)

func _star(c,p:Vector2,r:float,col:Color) -> void:
	var vertices:=PackedVector2Array()
	for i in 8:
		vertices.append(p+Vector2.from_angle(i*PI/4.)*r*(.29 if i%2 else 1.))
	c.draw_colored_polygon(vertices,col)

func _plush(c,id:int,at:Vector2,angle:float) -> void:
	var coat:Color=FUR[id]
	var scarf:Color=ACCENTS[id]
	c.local_frame(at,angle)
	_ball(c,Vector2(0,36),60,51,coat)
	_ball(c,Vector2(0,40),39,36,MILK)
	for side in [-1.,1.]:
		_ball(c,Vector2(32*side,34),19,28,coat)
		_ball(c,Vector2(20*side,56),29,23,coat)
		_ball(c,Vector2(20*side,57),17,13,MILK)
		if id==0:
			_ball(c,Vector2(side*32,-27),30,29,coat)
			_ball(c,Vector2(side*32,-27),19,19,Color("cf8051"))
		elif id==1:
			c.local_frame(at,angle+side*.21)
			_ball(c,Vector2(side*11,-37),24,46,coat)
			_ball(c,Vector2(side*11,-39),12,31,MILK)
			c.local_frame(at,angle)
		elif id==2:
			var tip:=Vector2(38*side,-42)
			c.polygon([tip,Vector2(11*side,-27),Vector2(44*side,-8)],coat.darkened(.08))
			c.polygon([tip+Vector2(-4*side,7),Vector2(19*side,-23),Vector2(39*side,-12)],Color("ffac9b"))
		elif id==3:
			_ball(c,Vector2(6*side,-35+side*3),13,22,coat)
	_ball(c,Vector2(0,28),61,13,scarf)
	_ball(c,Vector2(-19,38),17,23,scarf)
	_ball(c,Vector2.ZERO,90,71,coat)
	if id==4:
		for side in [-1.,1.]:
			_ball(c,Vector2(side*14,6),47,52,MILK)
	elif id in [0,2]: _ball(c,Vector2(0,11),33,24,MILK)
	for side in [-1.,1.]:
		var eye:=Vector2(17*side,1)
		_ball(c,eye,8,11,EYES)
		c.draw_circle(eye-Vector2(1,2),1.4,Color.WHITE,true,-1.,true)
		_ball(c,Vector2(29*side,10),13,8,Color("fd8c8c"))
		if id==2:
			for h in [8.,14.]:
				c.stroke([Vector2(33*side,h),Vector2(49*side,h+(h-11))],EYES,1.4)
		if id in [0,1,2]:
			c.draw_arc(Vector2(4*side,9),4,0.,PI,10,EYES,1.8,true)
	if id in [3,4]:
		_ball(c,Vector2(0,9),19,11,Color("ff8741"))
		c.stroke([Vector2(-7,10),Vector2(7,10)],Color("ce5c29"),1.8)
	else: _ball(c,Vector2(0,7),8,6,EYES)
	if id==4:
		_ball(c,Vector2(0,-31),51,22,scarf)
		_ball(c,Vector2(0,-42),13,13,MILK)
		_ball(c,Vector2(0,-25),60,10,scarf)
	c.local_frame()

func _cabinet(c) -> void:
	c.box(Rect2(207,95,866,493),40,Color("a8343d"),c.INK,3,8)
	c.box(Rect2(208,89,864,487),38,Color("ff8a75"),c.INK,3)
	c.box(Rect2(214,94,852,477),33,Color.TRANSPARENT,Color("ffc8a4"),3)
	c.box(Rect2(224,135,832,358),24,MILK,ROSE,2)
	c.box(GLASS,16,Color("75c8cd"),NAVY,4)
	c.box(Rect2(252,171,776,280),13,Color("a2e2db"),Color("5faeb5"),3)
	# Soft top falloff, stars, and a bank of candy balls below the shelf.
	for j in 12:
		c.draw_rect(Rect2(255,181+j*17,770,17),Color(.10,.35,.49,.19-.015*j))
	for i in 16:
		var pos:=Vector2(285+i*48,223.+fmod(i*53.,97.))
		_star(c,pos,5.+2.*sin(clock*3.+i),Color("fff9d4bd"))
	c.polygon([Vector2(238,455),Vector2(265,415),Vector2(1015,415),Vector2(1042,455)],Color("f7d491"))
	c.box(Rect2(239,443,802,35),10,Color("efb681"))
	for i in 31:
		var at:=Vector2(253+i*25,443+((i*7)%19))
		_ball(c,at,33,33,FUR[i%5])
	# Prize chute. Only a toy dropped into this recess is awarded.
	c.box(Rect2(245,375,124,100),14,NAVY,MILK,4)
	c.box(Rect2(258,388,98,73),11,Color("233541"))
	for y in [400,419]:
		c.stroke([Vector2(292,y),Vector2(307,y+9),Vector2(322,y)],Color("fed879"),4.)
	c.text_at("取物口",Vector2(307,448),16,MILK)
	# Horizontal guide rail and tracking grooves.
	c.box(Rect2(248,157,784,22),9,NAVY)
	c.box(Rect2(251,159,778,9),4,METAL)
	c.stroke([Vector2(256,161),Vector2(1024,161)],Color.WHITE,2)
	for side in [0,1]:
		for i in 9:
			var at:=Vector2(255+i*30+side*512,116)
			var lit:=posmod(i-int(clock*5.),3)!=0
			c.disk(at,7.,Color("fff4b2") if lit else Color("f8c16c"),ROSE,1.5)
			if lit: c.draw_circle(at-Vector2(2,2),2.6,Color.WHITE)
	c.box(Rect2(513,94,254,47),22,MILK,ROSE,2,2)
	c.text_at("松果抓抓乐",Vector2(640,117),26,ROSE)
	for sx in [545,735]: _star(c,Vector2(sx,117),11,Color("ffb227"))

func _claw(c,at:Vector2,close:float) -> void:
	var x0:=at.x
	c.box(Rect2(x0-33,153,66,27),9,Color("ffb84f"),NAVY,2)
	for side in [-1,1]:
		c.disk(Vector2(x0+21*side,166),7,METAL,NAVY,2)
	c.stroke([Vector2(x0,180),at],NAVY,10.)
	for j in int((at.y-180.)/7.):
		var a:=Vector2(x0,181+j*7)
		c.stroke([a+Vector2(-4,0),a+Vector2(4,3)],METAL,2.5)
	for side in [-1.,1.]:
		var shoulder:=at+Vector2(16*side,5)
		var elbow:=at+Vector2(side*lerpf(54.,46.,close),lerpf(34.,43.,close))
		var wrist:=elbow+Vector2(0,35)
		var toe:=wrist+Vector2(side*lerpf(-6.,-21.,close),10.)
		var chain:=[shoulder,elbow,wrist,toe]
		c.stroke(chain,NAVY,11.)
		c.stroke(chain,METAL,7.)
		c.stroke([wrist,toe],Color("fff9e8"),5.)
		c.disk(elbow,7.,MILK,NAVY,2)
	c.box(Rect2(at.x-26,at.y-11,52,25),11,Color("f26156"),NAVY,2)
	c.box(Rect2(at.x-20,at.y-8,40,5),2,Color("ffb69e"))
	c.disk(at+Vector2(0,4),5,Color("fff46c"),Color("bd413c"),1)

func _controls(c) -> void:
	var label:="对准娃娃的脸，按 E 或点玻璃下爪"
	var action:="下爪"
	if result>0:
		label="抓到"+prize+"啦！"
		action="带走"
	elif result<0:
		label="差一点！下次对准脸的正中间"
		action="再试一次"
	elif cycle>=0.:
		label="正在抓取…" if cycle<LIFT else "送往取物口…"
	c.box(Rect2(234,496,565,68),18,Color("ffe5bc"),ROSE,2)
	c.box(Rect2(241,503,551,54),13,NAVY)
	c.text_at(label,Vector2(514,530),21,MILK)
	if can_close():
		if cycle<0.: c.hit(GLASS,"claw_drop")
		c.cta(Rect2(814,501,176,54),action,"claw_close" if result>0 else "claw_drop","E",false,21)
		var hot:bool=c.hit(Rect2(1001,503,53,54),"claw_close")
		c.disk(Vector2(1027,529),23.,Color("ffe09d") if hot else MILK,c.INK,2.)
		c.icon("close",Vector2(1027,529),.84)
	else:
		c.box(Rect2(817,519,223,21),10,NAVY)
		var t:=cycle/(LIFT if held<0 else FINISH)
		c.box(Rect2(821,523,215.*clampf(t,.06,1.),13),6,Color("ffdb78"))

func draw(c) -> void:
	if velvet==null: velvet=_make_velvet()
	c.dim()
	_cabinet(c)
	var transport:=smoothstep(LIFT,TRAVEL,cycle) if held>=0 else 0.
	var arm:=Vector2(lerpf(x,HATCH,transport),HIGH+(LOW-HIGH)*(smoothstep(0.,DIP,cycle)-smoothstep(GRIP,LIFT,cycle)))
	var grip:=smoothstep(DIP,GRIP,cycle)-smoothstep(TRAVEL,OPEN,cycle)
	if cycle<0.:
		for j in 10:
			var y:=304.+j*11.+fmod(clock*38.,11.)
			c.stroke([Vector2(x,y),Vector2(x,y+4)],Color("fffbdc"),2.5)
	# A picked toy is drawn separately so it can pass in front of the others.
	for i in TOYS.size():
		var p:=Vector2(_slot(i),FLOOR_Y)
		if i==held and cycle>=DIP: continue
		c.shadow(p+Vector2(0,60),93,20,.44)
		_plush(c,i,p,.08*sin(4.*i))
	if held>=0 and cycle>=DIP:
		var toy:=arm+Vector2(0,60)
		toy.x=lerpf(_slot(held),arm.x,smoothstep(DIP,GRIP,cycle))
		# The toy swings under acceleration, then free-falls into the chute.
		var sway:=.11*sin(transport*TAU)
		toy.x+=sway*43.
		var fall:=clampf((cycle-OPEN)/(LAND-OPEN),0.,1.)
		toy.y=lerpf(toy.y,420.,fall*fall)
		if cycle>=LAND:
			toy.y-=8.*sin(PI*smoothstep(LAND,FINISH,cycle))
			for i in 9:
				var r:=65.+4.*sin(clock*5.+i)
				_star(c,toy+Vector2.from_angle(PI*(1.+i/8.))*r,7.,MILK)
		_plush(c,held,toy,sway)
	_claw(c,arm,grip)
	for offset in [0,32]:
		c.stroke([Vector2(347+offset,192),Vector2(267+offset,334)],Color("ffffff35"),15. if offset==0 else 5.)
	c.box(Rect2(240,471,800,8),4,Color("fff0c6"))
	_controls(c)

func collection(c) -> void:
	if velvet==null: velvet=_make_velvet()
	c.paper(Rect2(175,134,930,404),27)
	c.text_at("我的玩偶柜",Vector2(640,185),28,NAVY)
	for i in TOYS.size():
		var mine:bool=c.life.souvenirs.has(TOYS[i])
		var at:=Vector2(304+i*168,298)
		c.box(Rect2(at-Vector2(77,77),Vector2(154,182)),17,Color("ffebc8") if mine else Color("eee5d6"))
		if mine: _plush(c,i,at,.05*sin(clock*3+i))
		else: c.text_at("?",at,45,Color("c8b89d"))
		c.text_at(TOYS[i],at+Vector2(0,83),17,NAVY if mine else c.FAINT)
	c.text_at("每天可以带走一只，没抓中可以免费再试。",Vector2(640,437),18,c.FAINT)
	c.cta(Rect2(541,466,198,48),"收好","mall_close","E",true,19)
