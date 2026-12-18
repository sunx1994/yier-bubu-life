extends RefCounted
## Original shorts for the shop cinema. All film graphics are drawn live in a 960 x 540 frame.
const TITLES := ["云上的邮差","月亮的海湾"]
const DURATION := 11.
const FRAME := Rect2(0,0,960,540)
const INK := Color("1b3151")
const PAPER := Color("fff5db")
const SUN := Color("ffcb6d")
const VERMILION := Color("d74939")
const TEAL := Color("3ea098")

static func foreground(c,foot:Vector2) -> void:
	# Project the nearest backrests over the lower body. Use each person's
	# own slice so a re-draw cannot erase someone standing in the next aisle.
	if foot.x<9.1 or foot.x>19.35 or foot.y<2.22: return
	var row:=clampi(ceili((foot.y-4.76)/2.357),0,2)
	var y:=4.383+row*2.357
	if foot.y>y+.42: return
	var x:=640.+52.798*(foot.x-10.)-4.62*(foot.y-5.)
	var cy:=378.+2.97*(foot.x-10.)+33.94*(y-5.)
	var area:=Rect2(x-64.,cy-52.,128.,74.)
	var texture:Texture2D=c.tex("shops/cinema_front")
	var k:=texture.get_size()/Vector2(1280.,720.)
	c.draw_texture_rect_region(texture,area,Rect2(area.position*k,area.size*k))

static func draw(c,film:int,t:float) -> void:
	var amount:=smoothstep(.35,1.36,t)*(1.-smoothstep(9.69,10.78,t))
	var dim:=smoothstep(0.,.71,t)*(1.-smoothstep(10.22,DURATION,t))
	c.draw_rect(c.SCREEN,Color(.022,.034,.097,dim*(.56+amount*.20)))
	# Blend an in-world projection to a centered view while keeping HUD margins clear.
	var ex:=Vector2(.440,.02475).lerp(Vector2(.864,0.),amount)
	var ey:=Vector2(0.,.209).lerp(Vector2(0.,.864),amount)
	var center:=Vector2(872.3,167.5).lerp(Vector2(640,341),amount)
	c.draw_set_transform_matrix(Transform2D(ex,ey,center-480.*ex-270.*ey))
	c.draw_rect(FRAME.grow(6.+amount*12.),Color("11152b"))
	if amount>.12:
		for i in 21:
			for y in [-13,544]:
				c.draw_rect(Rect2(12+i*46,y,17,8),Color("394663"))
	paint(c,film,t)
	c.draw_set_transform(Vector2.ZERO)

static func poster(c,film:int,center:Vector2,width:float) -> void:
	var k:=width/960.
	c.draw_set_transform(center-Vector2(480,270)*k,0.,Vector2(k,k))
	paint(c,film,4.31 if film==0 else 5.35)
	c.draw_set_transform(Vector2.ZERO)

static func grad(c,y:float,h:float,a:Color,b:Color) -> void:
	var corners:=PackedVector2Array([Vector2(0,y),Vector2(960,y),Vector2(960,y+h),Vector2(0,y+h)])
	c.draw_polygon(corners,PackedColorArray([a,a,b,b]))

static func oval(c,x:float,y:float,rx:float,ry:float,col:Color,angle:=0.) -> void:
	var points:=PackedVector2Array()
	for j in 36:
		var a:=TAU*j/36.
		points.append(Vector2(x,y)+Vector2(cos(a)*rx,sin(a)*ry).rotated(angle))
	c.draw_colored_polygon(points,col)

static func twinkle(c,p:Vector2,r:float,col:Color) -> void:
	var pts:=PackedVector2Array()
	for i in 8: pts.append(p+Vector2.UP.rotated(i*PI/4.)*r*(1. if i%2==0 else .32))
	c.draw_colored_polygon(pts,col)

static func paint(c,film:int,t:float) -> void:
	if film==0: post(c,t)
	else: bay(c,t)
	var title:=smoothstep(.43,1.36,t)*(1.-smoothstep(2.21,2.98,t))
	if title>0:
		c.draw_rect(FRAME,Color(.04,.14,.23,.31*title))
		c.text_at(TITLES[film],Vector2(480,240),66,Color(1.,.98,.9,title))
		c.text_at("S O N G G U O    /    0"+str(film+1),Vector2(480,307),21,Color(1.,.81,.53,title),1,true)
		for x in [234,725]: twinkle(c,Vector2(x,244),16.,Color(1.,.91,.61,title))

static func cloud(c,x:float,y:float,k:float,col:Color) -> void:
	oval(c,x,y,73*k,17*k,col)
	oval(c,x-27*k,y-9*k,24*k,22*k,col)
	oval(c,x+2*k,y-19*k,33*k,30*k,col)
	oval(c,x+37*k,y-9*k,21*k,20*k,col)

static func post(c,t:float) -> void:
	grad(c,0,540,Color("58adcd"),Color("ffe9b6"))
	for j in 3: c.draw_circle(Vector2(783,118),111-j*21,Color(1.,.93,.65,.16))
	c.draw_circle(Vector2(783,118),65,SUN)
	for i in 5:
		cloud(c,126+i*184-4*t,103.+88*(i%2)+20*sin(i*27.+t*.53),.70+(i%3)*.14,Color("fffae7"))
	# Layered hills scroll through the valley under the plane.
	for j in range(3):
		var pts:=PackedVector2Array([Vector2(0,540)])
		for i in 81:
			var x:=i*12.
			var wave:float=(x+t*(21.+j*16.))*.010+j*2.2
			pts.append(Vector2(x,354.+j*64.+30.*sin(wave)+13.*sin(wave*2.6)))
		pts.append(Vector2(960,540))
		c.draw_colored_polygon(pts,[Color("90c4b0"),Color("62a48e"),Color("3d7e78")][j])
	var home_x:=869.-ease(clampf(t/8.,0.,1.),1.62)*138.
	for i in range(5):
		var pine:=Vector2(home_x+(i-3)*61.,407.+i%3*17)
		if i==3: continue
		c.draw_line(pine,pine+Vector2(0,52),Color("99573a"),8.)
		for j in range(3):
			var h:=pine-Vector2(0,18.*j)
			var r:=30.-5.*j
			c.polygon([h+Vector2(-r,23),h+Vector2(0,-25),h+Vector2(r,23)],Color("275862") if j==0 else Color("397865"))
	# Red-roofed post office.
	var h:=Vector2(home_x,435)
	c.draw_rect(Rect2(h+Vector2(-54,-63),Vector2(108,73)),Color("ffd58f"))
	c.draw_rect(Rect2(h+Vector2(29,-100),Vector2(15,39)),Color("8a4946"))
	c.polygon([h+Vector2(-66,-60),h+Vector2(0,-113),h+Vector2(66,-60)],VERMILION)
	c.draw_circle(h+Vector2(0,-77),10,PAPER)
	c.draw_rect(Rect2(h+Vector2(-13,-33),Vector2(26,43)),INK)
	for sign_x in [-1.,1.]:
		c.draw_rect(Rect2(h+Vector2(sign_x*33.-10,-43),Vector2(20,21)),PAPER)
	var u:=smoothstep(0.,8.7,t)
	var plane:=Vector2(143.+646*u,249.+29.*sin(t*1.95)-91.*smoothstep(5.,8.8,t))
	for i in range(8):
		var px:=plane.x-126.-i*24.
		if px<15: continue
		c.draw_circle(Vector2(px,plane.y+17-6*sin(t*2.7+i*.57)),12.-i*.8,Color(1.,1.,.98,.37))
	# Pilot with scarf and goggles.
	oval(c,plane.x-91,plane.y-22,13,35,VERMILION,-.4)
	oval(c,plane.x-26,plane.y+6,83,21,VERMILION)
	var head:=plane-Vector2(6,36)
	c.stroke([head+Vector2(0,13),head+Vector2(-38,15),head+Vector2(-66,8+9*cos(8*t))],SUN,10.)
	for off in [-19,19]: c.draw_circle(head+Vector2(off,-19),10,Color("714532"))
	c.draw_circle(head,30,Color("a8633c"))
	c.draw_circle(head+Vector2(12,6),17,Color("ffe2af"))
	c.draw_circle(head+Vector2(26,2),5,INK)
	c.draw_circle(head+Vector2(7,-9),11,Color("332e3e"))
	c.draw_circle(head+Vector2(7,-9),7,Color("a7dfe7"))
	c.draw_line(head+Vector2(-25,-7),head+Vector2(-2,-7),INK,7.)
	oval(c,plane.x+13,plane.y+9,60,32,Color("ee6443"))
	oval(c,plane.x-17,plane.y+24,56,11,Color("a83032"),-.09)
	oval(c,plane.x+65,plane.y+7,14,25,INK)
	oval(c,plane.x+82,plane.y+7,7,14.+33*absf(cos(t*17)),PAPER,.14*cos(t*17))
	c.draw_circle(plane+Vector2(83,7),8,SUN)
	twinkle(c,plane+Vector2(24,5),11,PAPER)
	# The letter glides down to the post office, then the heart lifts upwards.
	var f:=smoothstep(5.2,8.44,t)
	var letter:=Vector2(523.,281.).lerp(h-Vector2(0,88),f)+Vector2(17.*sin(PI*f),-61.*sin(PI*f))
	if t<5.2: letter=plane+Vector2(-36,51)
	if t<8.45:
		c.draw_rect(Rect2(letter-Vector2(28,17),Vector2(56,34)),PAPER)
		c.stroke([letter+Vector2(-28,-17),letter+Vector2(0,3),letter+Vector2(28,-17)],Color("c58045"),3.)
		c.draw_circle(letter,6,VERMILION)
	else:
		var heart:=h-Vector2(0,110+81*smoothstep(8.45,10.,t))
		for i in [-1,1]: c.draw_circle(heart+Vector2(i*10,-7),14,VERMILION)
		c.polygon([heart+Vector2(-23,0),heart+Vector2(23,0),heart+Vector2(0,26)],VERMILION)
		for i in range(5): twinkle(c,heart+Vector2.UP.rotated(TAU*i/5.+t*.36)*49.,8.,PAPER)

static func bay(c,t:float) -> void:
	grad(c,0,399,Color("15284f"),Color("976fa2"))
	var moon:=Vector2(705,174-4*t)
	for j in range(3): c.draw_circle(moon,133-j*25,Color(1.,.94,.72,.056))
	c.draw_circle(moon,76,Color("ffe4aa"))
	for i in range(54):
		var p:=Vector2(23+i*79%910,21+i*i*17%267)
		if p.distance_to(moon)>88.: twinkle(c,p,2.7+2.2*sin(t*2.+i),Color("ffeab8"))
	# Distant coast below the moon.
	c.polygon([Vector2(0,274),Vector2(130,322),Vector2(193,261),Vector2(305,337),Vector2(473,298),Vector2(617,357),Vector2(873,293),Vector2(960,326),Vector2(960,419),Vector2(0,419)],Color("3f476c"))
	c.polygon([Vector2(0,333),Vector2(197,303),Vector2(366,373),Vector2(451,342),Vector2(624,383),Vector2(815,311),Vector2(960,248),Vector2(960,419),Vector2(0,419)],Color("213653"))
	grad(c,375,165,Color("3f8ca3"),Color("133859"))
	for i in range(22):
		var x:=moon.x+28*sin(.81*i+2*t)
		oval(c,x,383.+7*i,23.+26.*absf(sin(i+t)),1.6,Color("eca781"))
	for i in range(30):
		var pos:=Vector2(45.+i*103%855+13*cos(i+t),391.+i*43%141)
		c.draw_line(pos,pos+Vector2(12.+i%3*9,0),Color("7bb1b6"),2.,true)
	var boat:=Vector2(126+34*t,387.+6*sin(t*2.57))
	c.polygon([boat+Vector2(-79,0),boat+Vector2(75,0),boat+Vector2(51,28),boat+Vector2(-49,28)],Color("d27c60"))
	c.draw_line(boat+Vector2(-9,0),boat+Vector2(-9,-135),PAPER,6.)
	c.polygon([boat+Vector2(-6,-130),boat+Vector2(-6,-12),boat+Vector2(61,-12)],PAPER)
	c.polygon([boat+Vector2(-15,-104),boat+Vector2(-15,-12),boat+Vector2(-64,-12)],SUN)
	c.polygon([boat+Vector2(-9,-137),boat+Vector2(-9,-109),boat+Vector2(-61,-123+8*sin(t*6))],VERMILION)
	# A whale breaches, arcs past the moon and splashes back below the water.
	var leap:=clampf((t-2.3)/5.9,0.,1.)
	var a:float=sin(PI*leap)
	var angle:float=-.59*cos(PI*leap)
	var whale:=Vector2(356+372*leap,492.-313*a)
	if a>.035:
		var k:=minf(1.,a*4.5)
		var body:=Color("456ca0")
		var tail:=whale+Vector2(-97,-14).rotated(angle)*k
		oval(c,tail.x-24*k,tail.y-8*k,44*k,14*k,body,angle+.48)
		oval(c,tail.x-26*k,tail.y+13*k,40*k,14*k,body,angle-.52)
		oval(c,whale.x,whale.y,112*k,57*k,body,angle)
		var belly:=whale+Vector2(14,29).rotated(angle)*k
		oval(c,belly.x,belly.y,83*k,29*k,Color("abdae1"),angle)
		var fin:=whale+Vector2(-19,36).rotated(angle)*k
		oval(c,fin.x,fin.y,34*k,14*k,Color("2e567e"),angle-.59)
		var eye:=whale+Vector2(58,-7).rotated(angle)*k
		c.draw_circle(eye,7*k,INK)
		c.draw_circle(eye+Vector2(2,-2)*k,2.5*k,PAPER)
		oval(c,eye.x-7*k,eye.y+14*k,10*k,5*k,Color("eea4a0"))
		if a>.52:
			for i in range(11):
				var u:=fposmod(t*1.06+i/11.,1.)
				var d:=whale+Vector2((i%2*2-1)*64.*u,-54.-217.*u*(1.-u))
				oval(c,d.x,d.y,4.,9.,Color("a4e4e9"),.6*sin(i))
	for start in [2.24,7.49]:
		var u:=clampf((t-start)/1.84,0.,1.)
		if u<=0 or u>=1: continue
		var cx:=345 if start<5 else 702
		for i in range(19):
			var x:=cx+(i-9)*13.*u
			var y:=467.-(84.+i%4*20)*sin(u*PI)
			c.draw_circle(Vector2(x,y),8.*(1.-u),Color("ade1e5"))
		oval(c,cx,474,138.*u,8.*(1.-u),Color("87cbd5"))
