extends RefCounted
## Icons share a 100-unit square. Card illustrations use the same motifs at print scale.

const PAPER := Color("fff8e6")
const INK := Color("613f37")
const RED := Color("ed604a")
const GOLD := Color("ffc956")
const BLUE := Color("2b6082")
const BASE := Vector2(540,348)
const Book = preload("res://scripts/morning/gifts/book.gd")
const NOTES := [
	["天刚亮，灯塔就眨了眨眼。","我们也朝它眨了眨眼。","往后谁先到家，也记得","给另一只留盏小灯呀。"],
	["那只蓝帆船拐了个弯，","我们跟着它走了好远。","下次出门也留点时间，","让喜欢的东西带路吧。"],
	["海浪把两串脚印都擦掉了。","还好，牵着的手没松开。","等我们变成两只老熊，","还来这里踩浪花吧。"],
]

static func gift(c,kind:int,center:Vector2,size:float) -> void:
	c.local_frame(center,0.,Vector2.ONE*size*.01)
	match kind:
		0: _lighthouse(c)
		1: _boat(c)
		2: _chime(c)
	c.local_frame()

static func shell(c,kind:int,center:Vector2,size:float) -> void:
	c.local_frame(center,0.,Vector2.ONE*size*.01)
	match kind:
		0: _star(c)
		1: _fan(c)
		2: _conch(c)
	c.local_frame()

static func _shape(c,points:Array,fill:Color,edge:=INK,width:=3.) -> void:
	c.polygon(points,fill)
	c.stroke(points+[points[0]],edge,width)

static func _lighthouse(c) -> void:
	var body := [Vector2(-15,-13),Vector2(15,-13),Vector2(24,39),Vector2(-24,39)]
	c.polygon(body,PAPER)
	c.polygon([Vector2(-16,-6),Vector2(16,-6),Vector2(19,9),Vector2(-19,9)],RED)
	c.polygon([Vector2(-22,23),Vector2(22,23),Vector2(24,39),Vector2(-24,39)],RED)
	c.polygon([Vector2(6,-13),Vector2(15,-13),Vector2(24,39),Vector2(10,39)],Color("8b434739"))
	c.stroke(body+[body[0]],INK,3.)
	c.box(Rect2(-7,22,14,21),7,BLUE,INK,3)
	c.disk(Vector2(0,1),5,Color("78d6dc"),INK,2.)
	c.box(Rect2(-15,-32,30,19),2,GOLD,INK,3)
	for x in [-6,6]: c.stroke([Vector2(x,-30),Vector2(x,-15)],INK,2.)
	c.disk(Vector2(0,-23),4,PAPER,GOLD,1.)
	c.box(Rect2(-22,-17,44,7),3,RED,INK,3)
	_shape(c,[Vector2(-21,-31),Vector2(-9,-41),Vector2(0,-44),Vector2(9,-41),Vector2(21,-31)],RED)
	c.disk(Vector2(0,-45),3.5,GOLD,INK,2.)
	c.box(Rect2(-31,37,62,11),5,BLUE,INK,3)
	c.stroke([Vector2(-25,41),Vector2(4,41)],Color("8edbd9"),2.)

static func _boat(c) -> void:
	c.stroke([Vector2(3,-46),Vector2(3,27)],INK,4.)
	_shape(c,[Vector2(3,-46),Vector2(25,-41),Vector2(3,-35)],RED,INK,2.)
	_shape(c,[Vector2(-3,-39),Vector2(-3,16),Vector2(-42,16),Vector2(-36,-2),Vector2(-23,-20)],Color("469bd5"),BLUE)
	c.polygon([Vector2(-37,6),Vector2(-5,6),Vector2(-5,12),Vector2(-39,12)],Color("92e3e8"))
	c.stroke([Vector2(-24,-12),Vector2(-11,-26)],Color("a7e7ff"),3.)
	_shape(c,[Vector2(9,-29),Vector2(36,16),Vector2(9,16)],PAPER,BLUE)
	c.polygon([Vector2(11,5),Vector2(27,5),Vector2(31,12),Vector2(11,12)],GOLD)
	_shape(c,[Vector2(-46,23),Vector2(46,23),Vector2(33,38),Vector2(20,43),Vector2(-26,43),Vector2(-39,36)],RED)
	c.stroke([Vector2(-39,28),Vector2(38,28)],PAPER,4.)
	for x in [-17,0,17]: c.disk(Vector2(x,35),3.,GOLD,INK,1.8)
	c.stroke([Vector2(-42,43),Vector2(-32,46),Vector2(-20,43),Vector2(-8,46),Vector2(4,43),Vector2(16,46),Vector2(28,43),Vector2(40,46)],Color("3ebdc6"),4.)

static func _chime(c) -> void:
	c.disk(Vector2(0,-41),7,Color.TRANSPARENT,INK,3.)
	c.stroke([Vector2(-34,-14),Vector2(0,-35),Vector2(34,-14)],INK,3.)
	c.box(Rect2(-40,-17,80,8),4,Color("f3b370"),INK,3)
	for side in [-1,1]:
		var x:int = side*30
		c.stroke([Vector2(x,-8),Vector2(x,26)],INK,2.5)
		c.disk(Vector2(x,1),5,Color("69d5c8"),INK,2.)
		c.box(Rect2(x-5,9,10,22),5,GOLD,INK,2)
		c.disk(Vector2(x,36),4,RED,INK,2.)
	c.stroke([Vector2(0,-9),Vector2(0,44)],INK,3.)
	c.disk(Vector2(0,42),6,Color("61d5c7"),INK,2.5)
	for i in range(-2,3):
		var p := Vector2(7*i,21-2*absi(i))
		c.stroke([Vector2(0,-4),p],INK,15.)
	for i in range(-2,3):
		var p := Vector2(7*i,21-2*absi(i))
		c.stroke([Vector2(0,-4),p],Color("fb9196") if i%2 else Color("ffbdaf"),10.)
		c.stroke([p*.4,p],PAPER,2.)
	c.disk(Vector2(0,-5),6,GOLD,INK,2.)

static func _star(c) -> void:
	var points := []
	for i in 5:
		var a := TAU*i/5.-.18
		for d in [-.12,.12]: points.append(Vector2.UP.rotated(a+d)*44.)
		points.append(Vector2.UP.rotated(a+PI*.2)*20.)
	_shape(c,points,Color("ff814c"),Color("a94c3b"),4.)
	for i in 5:
		var ray := Vector2.UP.rotated(TAU*i/5.-.18)
		c.stroke([ray*16.,ray*39.],Color("ff9f60"),11.)
		for j in 3: c.draw_circle(ray*(16.+9.*j),3.5-.6*j,PAPER,true,-1,true)
	c.disk(Vector2.ZERO,8.,GOLD,Color("ef6a41"),3.)

static func _fan(c) -> void:
	var hinge := Vector2(0,32)
	for layer in 2:
		for i in range(-4,5):
			var p := hinge+Vector2.UP.rotated(.226*i)*(66.-4.4*absi(i))
			if layer==0: c.stroke([hinge,p],Color("a94858"),21.)
			else:
				c.stroke([hinge,p],Color("fa87a0") if i%2 else Color("ffafa8"),15.)
				c.stroke([hinge.lerp(p,.36),p],Color("ffe6d5"),3.)
	c.box(Rect2(-18,26,36,17),8,Color("eb718c"),Color("a94858"),3)
	c.stroke([Vector2(-9,31),Vector2(0,31)],Color("ffc7bb"),3.)

static func _conch(c) -> void:
	for i in range(4,-1,-1):
		var p := Vector2(12.-13.*i,10.-12.*i)
		var r := 34.-6.9*i
		c.disk(p,r,Color("8de2dc") if i%2 else Color("55c5cf"),BLUE,3.)
		c.draw_arc(p,r*.78,3.48,5.3,14,PAPER,3.,true)
	var lip := [Vector2(-4,27),Vector2(2,13),Vector2(16,4),Vector2(30,5),Vector2(37,14),Vector2(35,29),Vector2(23,41),Vector2(5,46),Vector2(-6,41)]
	_shape(c,lip,Color("f1978b"),BLUE,3.)
	c.stroke([Vector2(0,37),Vector2(5,19),Vector2(17,10),Vector2(27,11),Vector2(30,20),Vector2(27,29),Vector2(20,35),Vector2(8,39),Vector2(0,37)],PAPER,8.)
	c.stroke([Vector2(10,29),Vector2(14,22),Vector2(21,18)],Color("ac565f"),6.)

static func card(c,rect:Rect2,kind:int,day:int,back:bool) -> void:
	c.local_frame(rect.position,0.,rect.size/BASE)
	c.box(Rect2(Vector2.ZERO,BASE),8,PAPER,Color("c39673"),2,5)
	if back: _letter(c,kind,day)
	else: _view(c,kind,rect)
	c.local_frame()

static func _wash(c,y:int,end_y:int,top:Color,bottom:Color) -> void:
	c.draw_polygon(PackedVector2Array([Vector2(12,y),Vector2(528,y),Vector2(528,end_y),Vector2(12,end_y)]),PackedColorArray([top,top,bottom,bottom]))

static func _view(c,k:int,rect:Rect2) -> void:
	var scale := rect.size/BASE
	var sky:Color = [Color("ffa693"),Color("65cbe1"),Color("916998")][k]
	var haze:Color = [Color("ffeaac"),Color("fffadd"),Color("ffb078")][k]
	var sea:Color = [Color("6dbdc0"),Color("228fb9"),Color("a46a8c")][k]
	var foam:Color = [Color("fcf9dd"),Color("f1ffff"),Color("ffd0ad")][k]
	var sun:Vector2 = [Vector2(232,131),Vector2(454,67),Vector2(328,148)][k]
	_wash(c,12,156,sky,haze)
	for r in [65,48,32]:
		c.draw_circle(sun,r,Color("fff7ca") if r==32 else Color("fff3b82f"),true,-1,true)
	for i in 4:
		var p := Vector2(74+i*130,105.-(i%3)*26.)
		var col := Color(foam,.68)
		c.stroke([p+Vector2(-43,2),p+Vector2(47,2)],col,6.)
		for j in 3:
			c.draw_circle(p+Vector2(19*j-22,-4),10. if j!=1 else 17.,col,true,-1,true)
	var hills := sky.lerp(BLUE,.42)
	c.polygon([Vector2(12,123),Vector2(60,134),Vector2(98,130),Vector2(182,156),Vector2(12,156)],hills)
	c.polygon([Vector2(385,156),Vector2(430,142),Vector2(456,142),Vector2(528,106),Vector2(528,156)],hills)
	_wash(c,156,298,sea,Color("8be2cd") if k!=2 else Color("ff9477"))
	c.draw_line(Vector2(12,156),Vector2(528,156),foam,2.)
	for i in 55:
		var p := Vector2(26+(i*199)%460,164+(i*17)%93)
		c.stroke([p,p+Vector2(5+i%22,0)],Color(foam,.54),1.6+i%2)
	for i in 14:
		var p := Vector2(sun.x+12.*sin(i*7.),161.+i*6.)
		var w := Vector2(12.+(i*13)%29,0)
		c.stroke([p-w,p+w],Color("ffefaeae"),2.+i%3)
	for i in 3:
		var p := Vector2(208.+i*34.,48.+absf(1.-i)*18.)
		if k==2: p += Vector2(164,18)
		var d := 1. if i==1 else .67
		c.stroke([p+Vector2(-14,-5)*d,p+Vector2(-6,-4)*d,p+Vector2.DOWN*2.*d,p+Vector2(5,-6)*d,p+Vector2(12,-9)*d],Color("634761") if k==0 else PAPER,2.6)
	if k==0:
		c.polygon([Vector2(297,198),Vector2(335,176),Vector2(398,150),Vector2(482,142),Vector2(528,124),Vector2(528,198)],Color("517b77"))
		c.polygon([Vector2(311,190),Vector2(384,147),Vector2(478,144),Vector2(528,124),Vector2(528,147),Vector2(436,168)],Color("8bb16a"))
		c.box(Rect2(446,121,42,32),2,PAPER,INK,2)
		_shape(c,[Vector2(440,122),Vector2(467,104),Vector2(494,122)],RED,INK,2.)
		for x in [457,475]: c.box(Rect2(x,130,6,10),1,BLUE)
		c.local_frame(rect.position+Vector2(409,104)*scale,0.,scale*1.22)
		_lighthouse(c)
	elif k==1:
		c.shadow(Vector2(362,218),149,21,.4)
		c.local_frame(rect.position+Vector2(362,154)*scale,-.06,scale*1.38)
		_boat(c)
	c.local_frame(rect.position,0.,scale)
	var edge := []
	for i in 65:
		var t := i/64.
		edge.append(Vector2(12.+516.*t,224.+54.*t+6.*sin(10.*t)+3.*cos(26.*t)))
	var sand := Color("ffda95") if k!=2 else Color("ffbd96")
	c.polygon(edge+[Vector2(528,336),Vector2(12,336)],sand)
	c.stroke(edge,Color("cb784337"),16.)
	c.stroke(edge,foam,7.)
	for i in 46:
		var p := Vector2(26+(i*61)%483,285+(i*17)%43)
		c.draw_circle(p,1.+i%3,Color("de905771") if i%2 else Color("fffbda91"),true,-1,true)
	var x_pair:float = [201.,157.,224.][k]
	c.shadow(Vector2(x_pair,298),205,28,.39)
	c.draw_texture_rect(c.tex("bear/back"),Rect2(x_pair-101,179,128,128),false)
	c.draw_texture_rect(c.tex("morning/back0"),Rect2(x_pair-19,191,113,113),false)
	var title := Color("78404a") if k==0 else (BLUE if k==1 else PAPER)
	c.text_at("晴海市",Vector2(85,49),34,title)
	c.text_at(Book.VIEWS[k],Vector2(85,81),17,title)
	c.local_frame(rect.position+Vector2(435,306)*scale,.2,scale*.37)
	_star(c)
	c.local_frame(rect.position+Vector2(468,318)*scale,-.4,scale*.21)
	_fan(c)

static func _letter(c,k:int,day:int) -> void:
	var tint:Color = [Color("bb493c"),Color("256985"),Color("a74d67")][k]
	var rule := Color("dec5a7")
	c.box(Rect2(11,11,518,326),4,Color.TRANSPARENT,rule,1)
	c.draw_line(Vector2(338,32),Vector2(338,316),rule,1.5)
	c.text_at("写给未来的我们",Vector2(38,58),26,tint,HORIZONTAL_ALIGNMENT_LEFT)
	for i in 4:
		var y := 115+i*39
		c.draw_line(Vector2(38,y+17),Vector2(312,y+17),rule,1.)
		c.text_at(NOTES[k][i],Vector2(38,y),19,INK,HORIZONTAL_ALIGNMENT_LEFT)
	c.text_at("一二和布布",Vector2(311,291),21,tint,HORIZONTAL_ALIGNMENT_RIGHT)
	# Perforated paw stamp with a postmark overlapping its lower left corner.
	c.draw_rect(Rect2(427,32,76,91),tint)
	for i in 10:
		for x in [427,503]: c.draw_circle(Vector2(x,37+i*9),2.6,PAPER,true,-1,true)
	for i in 8:
		for y in [32,123]: c.draw_circle(Vector2(434+i*9,y),2.6,PAPER,true,-1,true)
	c.box(Rect2(435,40,60,75),3,Color.TRANSPARENT,PAPER,1)
	for p in [Vector2(451,67),Vector2(460,58),Vector2(471,58),Vector2(480,67)]:
		c.draw_circle(p,4.5,PAPER,true,-1,true)
	c.box(Rect2(453,71,25,15),7,PAPER)
	c.draw_circle(Vector2(465,74),7,PAPER,true,-1,true)
	c.text_at("晴海市",Vector2(465,100),14,PAPER)
	var stamp := Color("67554bcb")
	for r in [34,39]: c.draw_circle(Vector2(397,126),r,stamp,false,1.6,true)
	c.text_at("晴海",Vector2(397,112),14,stamp)
	c.draw_line(Vector2(369,123),Vector2(425,123),stamp,1.3)
	c.text_at("第%d天"%day,Vector2(397,135),13 if day<1000 else 10,stamp)
	for j in 3:
		var wave := []
		for i in 25: wave.append(Vector2(435+3*i,135+j*8+3*sin(.5*i)))
		c.stroke(wave,stamp,1.7)
	c.text_at("寄往",Vector2(363,203),16,tint,HORIZONTAL_ALIGNMENT_LEFT)
	c.text_at("我们的小家",Vector2(433,239),22,INK)
	c.draw_line(Vector2(362,260),Vector2(502,260),rule,1.5)
	c.text_at("阿橘投递",Vector2(433,292),16,Color("906e59"))
