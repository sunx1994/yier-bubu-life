extends RefCounted
## Small live illustrations in the same coordinate space as the day planner.
const SIZE := Vector2(350,190)
const MILK := Color("fff7de")
const HONEY := Color("ffba46")
const CORAL := Color("ef7050")
const WOOD := Color("98573c")
const BROWN := Color("623e33")
const TEAL := Color("24746e")
const MINT := Color("67c6ae")
const INK := Color("234962")

static func draw(c,rect:Rect2,kind:String,t:float) -> void:
	c.local_frame(rect.position,0.,rect.size/SIZE)
	match kind:
		"park": _park(c,t)
		"shop": _shop(c,t)
		"trip": _trip(c,t)
		"garden": _garden(c,t)
		"delivery": _delivery(c,t)
	c.local_frame()

# Keep all full-width scenery between the rounded ends of the card.
static func _sky(c,top:Color,sun:Vector2) -> void:
	c.box(Rect2(Vector2.ZERO,SIZE),16,top)
	var glow := Color("ffebbc")
	c.draw_polygon(PackedVector2Array([Vector2(0,17),Vector2(350,17),Vector2(350,158),Vector2(0,158)]),
		PackedColorArray([top,top,glow,glow]))
	c.draw_circle(sun,28,Color("fff8db65"))
	c.disk(sun,19,Color("ffd476"),MILK,2.5)

static func _ground(c,y:float,col:Color) -> void:
	c.box(Rect2(0,151,350,39),16,col)
	c.draw_rect(Rect2(0,y,350,169-y),col)

static func _cloud(c,x:float,y:float,k:float) -> void:
	var p := Vector2(x,y)
	c.draw_circle(p+Vector2(-5,-6)*k,14*k,MILK)
	c.draw_circle(p+Vector2(12,-3)*k,10*k,MILK)
	c.box(Rect2(p-Vector2(32,5)*k,Vector2(64,12)*k),6,MILK)

static func _tree(c,x:float,y:float,k:float) -> void:
	var p := Vector2(x,y)
	c.draw_line(p,p-Vector2(0,41)*k,WOOD,6*k)
	c.draw_circle(p-Vector2(0,47)*k,22*k,Color("4e9870"))
	for s in [-1,1]:
		c.draw_circle(p+Vector2(12*s,-44)*k,13*k,Color("7eb769"))
	c.draw_circle(p-Vector2(3,59)*k,18*k,Color("a5ce71"))
	c.draw_circle(p-Vector2(10,64)*k,5*k,Color("d5e892"))

static func _flower(c,p:Vector2,r:float,col:Color) -> void:
	for i in 5:
		c.draw_circle(p+Vector2.UP.rotated(i*TAU/5.)*r*.59,r*.48,col)
	c.draw_circle(p,r*.36,HONEY)

static func _water(c,y:float,t:float) -> void:
	c.draw_rect(Rect2(0,y,350,154-y),Color("66c4c6"))
	c.draw_rect(Rect2(0,y,350,4),Color("c5ece0"))
	for i in 14:
		var x := 14.+(i*83)%305+sin(t+i)*4.
		c.box(Rect2(x,y+7+(i*17)%29,12+i%3*7,2),1,Color("f4ffecad"))

static func _park(c,t:float) -> void:
	_sky(c,Color("82d6e4"),Vector2(80,43))
	_cloud(c,47+4*sin(t*.6),57,1.)
	_cloud(c,144+6*sin(t*.45),32,.67)
	_cloud(c,306-4*sin(t*.6),64,1.06)
	for i in 2:
		var ridge := [Vector2(0,117)]
		for j in 36:
			ridge.append(Vector2(10*j,82+14*i+9*sin(.33*j+3*i)+5*sin(.51*j)))
		ridge.append(Vector2(350,117))
		c.polygon(ridge,Color("9bcc9d") if i==0 else Color("66ac80"))
	_water(c,108,t)
	_ground(c,140,Color("b8d877"))
	for s in [-1,1]:
		_tree(c,175+139*s,149,1.07)
		_tree(c,175+109*s,145,.65)
		for i in 4:
			c.draw_circle(Vector2(175+s*(110+15*i),145-i*2),15,Color("7bb465"))
	# The checked picnic rug and wicker hamper anchor the kite string.
	c.polygon([Vector2(58,149),Vector2(161,149),Vector2(189,177),Vector2(39,177)],MILK)
	for i in 6:
		c.draw_line(Vector2(64+18*i,150),Vector2(49+25*i,176),Color("ed806898"),9.)
	for i in 3:
		c.draw_line(Vector2(58-5*i,153+9*i),Vector2(164+9*i,153+9*i),Color("ed806898"),4.)
	c.draw_arc(Vector2(101,147),13,PI,TAU,16,WOOD,4.,true)
	for i in 3: c.draw_circle(Vector2(92+9*i,145-i%2*4),6,CORAL if i%2==0 else HONEY)
	c.box(Rect2(82,146,38,19),5,Color("dc8a47"),WOOD,2)
	c.box(Rect2(79,145,44,6),3,HONEY,WOOD,2)
	for x in [90,109]: c.draw_rect(Rect2(x,147,3,17),WOOD)
	for i in 9:
		if i in [2,3]: continue
		_flower(c,Vector2(19+i*38,166+12*sin(i*1.9)),4+i%3,MILK if i%2==0 else CORAL)
	_kite(c,t)

static func _kite(c,t:float) -> void:
	var p := Vector2(220+6*sin(.88*t),48+4*cos(1.4*t))
	var reel := Vector2(145,158)
	var line := []
	for i in 17:
		var u := i/16.
		line.append(reel.lerp(p,u)+Vector2(16,42)*u*(1.-u))
	c.stroke(line,WOOD,1.65)
	c.box(Rect2(136,152,18,12),4,MILK,WOOD,2)
	c.box(Rect2(140,150,10,16),3,CORAL)
	var corners := [p+Vector2(11,-33),p+Vector2(40,8),p+Vector2(-14,44),p+Vector2(-39,-16)]
	for i in 4:
		c.polygon([corners[i],p,corners[(i+1)%4]],[HONEY,CORAL,Color("25b2aa"),Color("ff915b")][i])
	c.stroke(corners+[corners[0]],MILK,2.5)
	var tail:Vector2 = corners[2]
	for i in 3:
		var bow := tail+Vector2(14+7*sin(t*2.-i*1.6),11+4*cos(t*2.-i))
		c.stroke([tail,tail.lerp(bow,.5)+Vector2(-1,3),bow],CORAL,2.6)
		for s in [-1,1]:
			c.polygon([bow, bow+Vector2(-8,5)*s,bow+Vector2(-1,9)*s],HONEY if i!=1 else TEAL)
		tail = bow
	for s in [-1,1]: c.draw_circle(p+Vector2(11*s,-9),5.5,BROWN)
	c.draw_circle(p,14,MILK)
	for s in [-1,1]:
		c.draw_circle(p+Vector2(6*s,-1),2,BROWN)
		c.draw_circle(p+Vector2(9*s,4),2.4,Color("ffae93"))
	c.draw_circle(p+Vector2(0,3),2,BROWN)

static func _mug(c,p:Vector2,t:float) -> void:
	c.draw_arc(p+Vector2(10,2),5,-PI*.5,PI*.5,12,MILK,3.,true)
	c.box(Rect2(p+Vector2(-11,-4),Vector2(22,15)),7,MILK)
	c.draw_rect(Rect2(p+Vector2(-11,-4),Vector2(22,6)),MILK)
	c.stroke([p+Vector2(-12,13),p+Vector2(12,13)],MILK,2.)
	for i in [-1,1]:
		var a := p+Vector2(4*i,-8)
		c.stroke([a,a+Vector2(sin(2*t+i)*2,-3),a+Vector2(1,-6)],MILK,2.)

static func _shop(c,t:float) -> void:
	_sky(c,Color("ffcd9e"),Vector2(302,36))
	_cloud(c,42+3*sin(t*.5),38,.9)
	_ground(c,149,Color("edbc88"))
	for s in [-1,1]: _tree(c,175+142*s,159,1.3)
	c.box(Rect2(55,26,240,138),9,Color("ffdda1"),WOOD,3)
	c.box(Rect2(47,22,256,14),7,WOOD)
	c.box(Rect2(51,23,248,5),2,Color("ecac62"))
	c.box(Rect2(55,136,240,29),6,TEAL)
	for s:int in [-1,1]:
		var x := 175+s*74
		c.box(Rect2(x-35,68,70,68),5,Color("9c5a3b"),WOOD,3)
		c.box(Rect2(x-30,72,60,57),3,Color("694639"))
		for i in [-1,1]:
			var lamp := Vector2(x+14*i,93)
			c.draw_line(lamp-Vector2(0,23),lamp,BROWN,2.)
			c.draw_circle(lamp,10,Color("ffd37042"))
			c.draw_circle(lamp,5,Color("ffda86"))
			c.draw_arc(lamp,6,PI,TAU,10,HONEY,4.,true)
		for i in 3:
			c.box(Rect2(x-26+18*i,116-i%2*3,16,11),5,Color("f4af5c"))
		c.draw_rect(Rect2(x-2,73,4,58),WOOD)
		c.box(Rect2(x-38,129,76,7),3,Color("d9854d"))
	c.box(Rect2(145,63,60,102),4,TEAL,BROWN,3)
	c.box(Rect2(152,74,46,53),5,Color("97d8c4"),BROWN,2)
	c.stroke([Vector2(161,111),Vector2(175,94),Vector2(189,111)],WOOD,2.)
	c.box(Rect2(162,108,26,11),3,MILK,WOOD,1)
	c.draw_circle(Vector2(194,137),3.5,HONEY)
	c.box(Rect2(134,161,82,8),4,Color("c27c50"))
	# Scalloped canvas canopy with a round coffee sign.
	c.box(Rect2(55,56,240,27),9,Color("5e342e40"))
	for i in 11:
		var x := 43+24*i
		var col := MINT if i%2==0 else MILK
		c.polygon([Vector2(65+20*i,36),Vector2(85+20*i,36),Vector2(x+24,62),Vector2(x,62)],col)
		c.box(Rect2(x,53,24,24),12,col)
		c.draw_rect(Rect2(x,61,24,4),Color("85534735"))
	c.disk(Vector2(175,35),27,TEAL,MILK,4.)
	_mug(c,Vector2(175,35),t)
	for s:int in [-1,1]:
		var x := 175+120*s
		c.box(Rect2(x-13,145,26,24),5,CORAL,WOOD,2)
		for j in 3:
			c.draw_circle(Vector2(x-11+j*11,143-j%2*8),11,TEAL)
			_flower(c,Vector2(x-11+j*11,141-j%2*9),5,MILK)
	c.box(Rect2(213,131,44,43),5,BROWN,Color("d89151"),4)
	_mug(c,Vector2(235,152),t)

static func _trip(c,t:float) -> void:
	_sky(c,Color("83c7ea"),Vector2(250,39))
	_cloud(c,129+5*sin(.4*t),39,.85)
	_cloud(c,294+4*sin(.5*t),53,1.28)
	for j in 3:
		var p := Vector2(162+j*21,58-15*(j%2)+3*sin(t+j))
		c.stroke([p+Vector2(-6,-3),p,p+Vector2(6,-3)],INK,1.8)
	_water(c,73,t)
	for i in 5:
		c.draw_rect(Rect2(244+i*2,75+4*i,17-i*3,2),MILK)
	# A striped lighthouse on the headland behind the train.
	c.polygon([Vector2(0,76),Vector2(17,62),Vector2(64,56),Vector2(112,76)],TEAL)
	c.polygon([Vector2(43,64),Vector2(49,28),Vector2(62,28),Vector2(68,64)],MILK)
	c.draw_rect(Rect2(46,39,19,10),CORAL)
	c.box(Rect2(47,19,17,12),2,HONEY,INK,2)
	c.polygon([Vector2(41,20),Vector2(55,9),Vector2(70,20)],CORAL)
	c.box(Rect2(43,29,25,4),2,INK)
	_ground(c,151,Color("8ec271"))
	c.draw_rect(Rect2(0,148,350,11),Color("536578"))
	for i in 17: c.draw_rect(Rect2(6+20*i,153,14,4),Color("977364"))
	c.draw_rect(Rect2(0,147,350,4),MILK)
	var x := 214.+7*sin(.65*t)
	c.stroke([Vector2(x-74,97),Vector2(x-55,87),Vector2(x-74,77)],INK,3.)
	c.box(Rect2(x-85,74,26,4),2,INK)
	for i in 4:
		c.box(Rect2(x-196+i*61,135,38,12),6,INK)
	# Continuous blue lower band, raked windscreen and tapered Sea Breeze nose.
	c.polygon([Vector2(0,93),Vector2(x,93),Vector2(x+17,96),Vector2(x+30,103),
		Vector2(x+50,117),Vector2(x+82,127),Vector2(x+88,132),Vector2(x+87,137),
		Vector2(x+77,141),Vector2(0,141)],MILK)
	c.polygon([Vector2(0,129),Vector2(x+65,129),Vector2(x+88,132),Vector2(x+87,137),
		Vector2(x+77,141),Vector2(0,141)],Color("197caa"))
	c.draw_rect(Rect2(0,125,x+55,2),HONEY)
	c.draw_rect(Rect2(0,128,x+60,3),Color("4fcac8"))
	c.polygon([Vector2(x+2,99),Vector2(x+22,99),Vector2(x+50,117),Vector2(x+16,117)],INK)
	c.polygon([Vector2(x+10,101),Vector2(x+21,101),Vector2(x+40,114),Vector2(x+28,114)],Color("689abc"))
	c.box(Rect2(x+60,125,12,5),2,Color("ffdf68"),INK,1)
	for i in 7:
		var a := x-203+i*29
		c.box(Rect2(a,101,24,18),5,INK)
		c.box(Rect2(a+2,103,20,14),4,Color("447a99"))
		c.draw_line(Vector2(a+8,116),Vector2(a+16,104),Color("a9dbe989"),4.,true)
	for i in 9:
		_flower(c,Vector2(21+i*39,172+5*sin(i)),5+i%3,MILK if i%3 else CORAL)

static func _garden(c,t:float) -> void:
	c.box(Rect2(Vector2.ZERO,SIZE),16,Color("ffdfb0"))
	c.box(Rect2(22,9,306,143),13,Color("b9e5e6"),Color("ce8e58"),6)
	_cloud(c,97+4*sin(.4*t),45,1.1)
	c.draw_circle(Vector2(285,44),17,HONEY)
	c.draw_rect(Rect2(171,14,8,125),MILK)
	c.draw_rect(Rect2(28,62,294,8),MILK)
	_ground(c,143,Color("d88b56"))
	c.draw_rect(Rect2(0,139,350,24),Color("f7c384"))
	c.draw_rect(Rect2(0,161,350,5),MILK)
	for j in 2:
		var x := 80+j*74
		for i in 3:
			var stem := Vector2(x-20+i*20,81+22*j-23*(i%2)+5*sin(i*2.))
			c.draw_line(Vector2(x,138),stem,TEAL,4.,true)
			c.stroke([stem+Vector2(0,17),stem+Vector2(12,11)],Color("70b768"),8.)
			_flower(c,stem,14-j*3,CORAL if (i+j)%2 else MILK)
		c.box(Rect2(x-23,121,46,34),8,Color("cc6740") if j else TEAL)
		c.box(Rect2(x-27,117,54,12),4,CORAL if j else MINT)
		c.box(Rect2(x-18,134,5,12),2,Color("fffad34f"))
	# Water arcs from the spout toward the shorter plant.
	c.draw_arc(Vector2(286,100),24,-PI*.55,PI*.55,24,TEAL,10.,true)
	c.polygon([Vector2(237,105),Vector2(205,61),Vector2(196,65),Vector2(237,130)],TEAL)
	c.stroke([Vector2(191,69),Vector2(208,57)],TEAL,9.)
	c.box(Rect2(228,75,64,60),16,MINT,TEAL,3)
	c.box(Rect2(223,73,74,10),5,TEAL)
	_flower(c,Vector2(260,106),13,MILK)
	for i in 6:
		var u := fposmod(t*1.3+i/6.,1.)
		var p := Vector2(196-23*u-6*(i%2),60-13*u+54*u*u)
		c.draw_circle(p,2.7,Color("2398b3"))

static func _delivery(c,t:float) -> void:
	_sky(c,Color("ffd299"),Vector2(272,40))
	_cloud(c,61+3*sin(t*.7),41,1.)
	for i in 5:
		var y := 76-13*(i%3)
		var x := i*71
		c.draw_rect(Rect2(x,y,65,145-y),Color("efb489"))
		for j in 3: c.box(Rect2(x+8+j*18,y+8,12,24),5,MILK)
	for s in [-1,1]: _tree(c,175+145*s,143,1.06)
	_ground(c,138,Color("b88b76"))
	c.draw_rect(Rect2(0,135,350,8),MILK)
	for i in 7:
		var x := 12+i*63-fposmod(36*t,63.)
		var a := maxf(12.,x)
		var b := minf(338.,x+33.)
		if b>a: c.box(Rect2(a,175,b-a,4),2,Color("ffdeb5"))
	# A teal delivery scooter with a hot drink painted on the cargo case.
	for x in [115,247]:
		c.disk(Vector2(x,143),19,MILK,INK,8.)
		c.draw_circle(Vector2(x,143),9,TEAL)
	c.stroke([Vector2(145,109),Vector2(166,139),Vector2(204,139),Vector2(226,91)],TEAL,12.)
	c.stroke([Vector2(245,141),Vector2(220,67),Vector2(201,67)],INK,6.)
	c.box(Rect2(207,60,32,17),7,TEAL)
	c.disk(Vector2(239,68),8,HONEY,MILK,3)
	c.draw_arc(Vector2(247,143),24,PI+.1,TAU-.1,20,CORAL,9.,true)
	c.box(Rect2(83,104,91,34),16,TEAL)
	c.box(Rect2(86,105,83,20),10,MINT)
	c.box(Rect2(138,95,47,12),6,BROWN)
	c.box(Rect2(75,40,67,66),10,CORAL,WOOD,3)
	c.box(Rect2(71,36,75,12),5,HONEY,WOOD,3)
	_mug(c,Vector2(108,75),t)
	for i in 3:
		c.box(Rect2(38+i*6+4*sin(t*4+i),68+i*10,21-i*4,3),1,MILK)
