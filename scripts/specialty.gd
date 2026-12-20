extends RefCounted
## Counter choreography shared by the bear and autonomous shoppers.
## All tracks follow the live transaction progress. No timeline here can change
## money, time, inventory, unlocks or the queue, including after a pause.
const FIRST:={"books":0,"record":3,"gallery":6,"cinema":9,"mart":12,"cloth":15,
	"flower":18,"bakery":21,"snackbar":24,"cafe":27}
const SECONDS:={"books":3.7,"record":4.2,"gallery":4.1,"cinema":3.3,"mart":3.4,
	"cloth":3.9,"flower":4.2,"bakery":3.9,"snackbar":4.3,"cafe":3.7}
const MESSAGES:={
	"books":["夹入一枚书签","盖上书店纪念章","祝你阅读愉快！"],
	"record":["取出黑胶唱片","落针试音","带去右边的唱机慢慢听吧"],
	"gallery":["用软刷扫去浮尘","为画作配上木框","到沙发旁慢慢欣赏吧"],
	"cinema":["正在打印电影票","剪下票角","请收好票，去检票口吧"],
	"mart":["扫描商品条码","装进购物袋","请收好东西"],
	"cloth":["整理衣物","放进礼盒，系上缎带","你的礼盒包装好啦"],
	"flower":["整理枝叶","裹上花纸，打个蝴蝶结","请收好，愿你今天开心！"],
	"bakery":["夹取刚出炉的面包","铺好纸，折好两边","趁热享用吧"],
	"snackbar":["小火慢煎","翻面，烤至金黄","小心烫，趁热吃！"],
	"cafe":["准备甜点盘","淋上甜甜的果酱","甜点好了，请慢用！"]}
const DRINK:=["倒入茶汤","加奶摇匀","奶茶做好啦！"]
const SKEWER:=["木炭烤热","翻烤，刷上酱汁","小心烫，趁热吃！"]
const TOAST:=["准备吐司盘","淋上蜂蜜","吐司好了，请慢用！"]
const DONUT:=["夹取草莓甜甜圈","铺好纸，折好两边","甜甜圈打包好啦"]
const GREEN:=["整理叶片","给花盆系上缎带","记得给它浇水呀"]
const CROISSANT:=["夹取刚出炉的可颂","铺好纸，折好两边","请慢用！"]

static func slot(s,c,crowd) -> int:
	if crowd.service!=null: return crowd.service.shelf
	var i:int=s.selection(c.life)
	if s.kind=="books": i=i/2
	return clampi(i,0,2)

static func handles(s,c,crowd) -> bool:
	return s.kind in FIRST and (s.kind!="cafe" or slot(s,c,crowd)!=0)

static func duration(s,_c) -> float:
	return SECONDS.get(s.kind,3.6)

static func hint(s,c,crowd,t:float) -> String:
	var index:=slot(s,c,crowd)
	var actions:Array=MESSAGES.get(s.kind,[])
	if actions.is_empty(): return ""
	match s.kind:
		"snackbar":
			if index==1: actions=DRINK
			elif index==2: actions=SKEWER
		"bakery":
			if index==1: actions=CROISSANT
			elif index==2: actions=DONUT
		"cafe":
			if index==2: actions=TOAST
		"flower":
			if index==2: actions=GREEN
	return actions[0 if t<.31 else (1 if t<.68 else 2)]

static func focus(s,c,crowd,t:float) -> void:
	if t<0. or crowd.service!=null or not crowd.player_turn() or c.animation not in ["demo","pay","ticket"]: return
	var u:=smoothstep(0.,.21,t)*(1.-smoothstep(.836,1.,t))
	var p:=Vector2(337.+27.*smoothstep(.62,.825,t),381.)
	if s.kind in s.NOOK: p.y=396.
	if s.kind=="cinema": p=Vector2(328,207)
	var zoom:=lerpf(1.,2.06,u)
	c.lens=Transform2D(0.,Vector2.ONE*zoom,0.,p.lerp(Vector2(640,347),u)-p*zoom)
	c.local_frame()

# Poses are 3D wrist, elbow, head and eyelid keys in shopkeepers.py.
static func pose(s,c,crowd,t:float) -> int:
	if t<.085: return 5
	if t>.675:
		if t<.76: return 13
		if t<.822: return 14
		if t<.923: return 15
		return 13 if t<.962 else 5
	match s.kind:
		"books": return 10 if t<.23 else (12 if t<.34 else (11 if t<.441 else (6 if t<.534 else 10)))
		"record": return 9 if t<.19 else (10 if t<.29 else (5 if t<.462 else (1 if t<.53 else 12)))
		"gallery": return 10+int(t*18.)%2 if t<.39 else (13 if t<.53 else 12)
		"cinema": return 5+int(t*19.)%2 if t<.302 else (10 if t<.425 else (6 if t<.539 else 12))
		"mart": return 9 if t<.16 else (11 if t<.298 else (6 if t<.407 else 12))
		"cloth": return 7 if t<.181 else (12 if t<.365 else (10 if t<.495 else 6))
		"flower": return 10+int(t*14.)%2 if t<.41 else (12 if t<.542 else 5)
		"bakery": return 8 if t<.156 else (9 if t<.248 else (10 if t<.424 else 12))
		"snackbar":
			if slot(s,c,crowd)==1: return 11 if t<.32 else (10+int(t*27.)%2 if t<.57 else 12)
			return 9 if t<.33 else (8 if t<.44 else (9 if t<.54 else 10))
		"cafe": return 9 if t<.193 else (10 if t<.3 else (11 if t<.53 else 12))
	return 12

# Square frames, centred on the prop. Callers pass the physical display
# index (0, 1 or 2), including when a rack contains several individual books.
static func item(c,s,index:int,p:Vector2,size:=48.,angle:=0.) -> void:
	if s.kind not in FIRST: return
	var offset:=0 if s.kind=="cinema" else clampi(index,0,2)
	tile(c,FIRST[s.kind]+offset,p,size,angle)

static func tile(c,id:int,p:Vector2,size:=54.,angle:=0.) -> void:
	if size<.5: return
	c.local_frame(p,angle)
	c.draw_texture_rect_region(c.tex("specialty/tools"),Rect2(-size*.5,-size*.5,size,size),
		Rect2((id%8)*128,(id/8)*128,128,128))
	c.local_frame()

static func lift(t:float,a:float,b:float) -> float:
	return sin(PI*smoothstep(a,b,t))

static func window(t:float,a:float,b:float) -> float:
	return smoothstep(a,a+.075,t)*(1.-smoothstep(b-.07,b,t))

# Each object follows the same handoff path from the counter to the
# intended customer's moving paws, with a separate path at the cinema.
static func draw(s,c,crowd,t:float,dest:Vector2) -> void:
	if t<.032: return
	var index:=slot(s,c,crowd)
	var start:=Vector2(270,386)
	var end:=Vector2(375,392)
	if s.kind in s.NOOK:
		start=Vector2(294,419)
		end=Vector2(370,396)
	elif s.kind=="cinema":
		start=Vector2(277,212)
		end=Vector2(338,217)
	var travel:=smoothstep(.60,.805,t)
	var pass_to:=smoothstep(.807,.949,t)
	var at:=start.lerp(end,travel).lerp(dest,pass_to)
	at.y-=lift(t,.60,.805)*13.+lift(t,.807,.949)*6.
	var scale:=smoothstep(.032,.145,t)
	var size:=scale*57.
	c.shadow(at+Vector2(0,10),size*.74,9*scale,.28)
	match s.kind:
		"books": book(c,index,t,at,size)
		"record": record(c,index,t,at,size)
		"gallery": picture(c,index,t,at,size)
		"cinema": ticket(c,t,start,at,size)
		"mart":
			var product:=12+index
			if crowd.service==null and index==2:
				var home:int=s.selection(c.life)-3
				if home>=0 and home<6: product=[66,67,68,69,20,17][home]
			scan(c,product,t,at,size)
		"cloth": clothing(c,index,t,at,size)
		"flower": bouquet(c,index,t,at,size)
		"bakery": bakery(c,crowd,index,t,start,at,size)
		"snackbar": snack(c,crowd,index,t,start,at,size)
		"cafe": dessert(c,index,t,at,size)

static func book(c,index:int,t:float,at:Vector2,size:float) -> void:
	var drop:=smoothstep(.136,.3,t)
	tile(c,43,at+Vector2(7,-21).lerp(Vector2(7,5),drop),45.*smoothstep(.103,.16,t),-.21*(1.-drop))
	tile(c,index,at,size*1.09)
	if t>.457:
		c.disk(at+Vector2(3,2),4.18,Color("bf483b"),Color("ffde8a"),.91)
		c.draw_circle(at+Vector2(3,2),1.63,Color("ffe292"))
	var down:=smoothstep(.376,.46,t)*(1.-smoothstep(.478,.567,t))
	tile(c,42,at+Vector2(-13,-38).lerp(Vector2(2,-5),down),47.*window(t,.268,.626),-.164*(1.-down))

static func record(c,index:int,t:float,at:Vector2,size:float) -> void:
	var out:=window(t,.14,.655)
	var centre:=at-Vector2(14,4)*out
	tile(c,30,centre,size*.878,t*14.)
	tile(c,index+3,at+Vector2(15,1)*out,size)
	if t>.264 and t<.549:
		var arm:=centre+Vector2(-16,-12)
		c.stroke([arm,arm+Vector2(5,12),arm+Vector2(8,13)],Color("ebc980"),2.)
		for j in 2:
			var beat:=fmod(t*7.+j*.5,1.)
			var note:=centre+Vector2(9.*j-10,-15.-18.*beat)
			var col:=Color("c56840") if j==0 else Color("286861")
			col.a=1.-beat
			c.draw_circle(note,2.41,col)
			c.stroke([note+Vector2(1.5,0),note+Vector2(1.5,-7),note+Vector2(5,-6)],col,1.4)

static func picture(c,index:int,t:float,at:Vector2,size:float) -> void:
	tile(c,6+index,at,size)
	var brush:=Vector2(11*sin(t*41.),-23+smoothstep(.085,.338,t)*16)
	tile(c,47,at+brush,52.*window(t,.06,.399),sin(t*38.)*.265)
	var u:=smoothstep(.373,.57,t)
	tile(c,31,at+Vector2(30,-23)*(1.-u),size*smoothstep(.32,.418,t),.169*(1.-u))

static func ticket(c,t:float,start:Vector2,at:Vector2,size:float) -> void:
	var out:=smoothstep(.165,.309,t)
	var left:=Vector2(-3,-12)
	tile(c,10,start+left,53.*window(t,.03,.469))
	var point:=at+Vector2(0,6)*window(t,.103,.608)
	tile(c,9,point,size*out)
	var punch:=smoothstep(.396,.471,t)*(1.-smoothstep(.49,.569,t))
	if t>.462:
		c.draw_circle(point+Vector2(11,-1),2.16,Color("493040"))
		for j in 4:
			var u:=smoothstep(.466,.67,t)
			var d:=Vector2(j*6.-8.,j%2*9.-4.)*u
			d.y-=11.*sin(u*PI)
			c.draw_circle(point+Vector2(11,-1)+d,1.48*(1.-u),Color("f5a93a"))
	tile(c,11,point+Vector2(13,-29+23*punch),41.*window(t,.323,.61),-.18)

static func scan(c,cell:int,t:float,at:Vector2,size:float) -> void:
	var u:=smoothstep(.152,.352,t)
	var bag:=smoothstep(.389,.604,t)
	var product:=at+Vector2(-12+21*u,-20*lift(t,.384,.607))
	tile(c,cell,product,size*(1.-bag*.84),.1*(1.-u))
	var scanner:=at+Vector2(-13+u*20,-31+4*sin(PI*u))
	if t>.147 and t<.37:
		var red:=Color("ff5d42")
		c.polygon([scanner,product+Vector2(-9,0),product+Vector2(9,0)],Color("ff60405a"))
		c.stroke([product+Vector2(-10,0),product+Vector2(10,0)],red,1.59)
	tile(c,32,scanner,48.*window(t,.09,.439),-.14)
	tile(c,33,at+Vector2(19*(1.-bag),3),size*smoothstep(.391,.481,t))

static func clothing(c,index:int,t:float,at:Vector2,size:float) -> void:
	var fold:=smoothstep(.222,.422,t)
	var close:=smoothstep(.411,.543,t)
	tile(c,44,at+Vector2(0,5),size*smoothstep(.153,.261,t))
	if t<.54:
		tile(c,15+index,at-Vector2(0,10+11*lift(t,.18,.438)),size*(1.-fold*.39),-.36*(1.-fold))
	tile(c,45,at+Vector2(29,-26).lerp(Vector2(0,-3),close),size*smoothstep(.343,.425,t),.196*(1.-close))
	tile(c,35,at-Vector2(0,7),size*.63*smoothstep(.519,.616,t))

static func bouquet(c,index:int,t:float,at:Vector2,size:float) -> void:
	var trimmed:=smoothstep(.136,.352,t)
	if index==0 and t<.355:
		tile(c,70,at+Vector2(-29,-19)*(1.-trimmed),size*.87,trimmed-.97)
	tile(c,18+index,at,size*1.1,-.244*(1.-trimmed)+.09*lift(t,.17,.27))
	if index!=2:
		var folded:=smoothstep(.293,.47,t)
		tile(c,34,at+Vector2(19,-19).lerp(Vector2(1,5),folded),size*folded,.13*(1.-folded))
	var tie:=smoothstep(.45,.623,t)
	tile(c,71,at+Vector2(-25+13*tie,2),37.*window(t,.237,.563),.26*tie)
	tile(c,35,at+Vector2(-19,-7).lerp(Vector2(1,11),tie),size*.689*tie,-.58*(1.-tie))

static func bakery(c,crowd,index:int,t:float,start:Vector2,at:Vector2,size:float) -> void:
	var tray:=start+Vector2(-15,4)
	tile(c,36,tray,57.*window(t,.035,.459))
	var slide:=smoothstep(.156,.411,t)
	var loaf:=tray.lerp(at,slide)-Vector2(0,6+18*lift(t,.156,.411))
	var wrap:=smoothstep(.416,.576,t)
	tile(c,46,at,55.*window(t,.249,.57))
	tile(c,21+index,loaf,size*.858,-.113*lift(t,.14,.4))
	tile(c,37,loaf+Vector2(-7,-14-17*lift(t,.31,.5)),49.*window(t,.051,.488),-.115-.38*slide)
	if t<.589: crowd.steam(c,loaf-Vector2(0,10),window(t,.058,.59))
	tile(c,44,at+Vector2(0,8-11*wrap),size*wrap)
	tile(c,45,at-Vector2(0,6),size*smoothstep(.512,.618,t))

static func snack(c,crowd,index:int,t:float,start:Vector2,at:Vector2,size:float) -> void:
	if index==1:
		var shake:=window(t,.287,.567)
		var glass:=at+Vector2(6*sin(t*63),-11-5*sin(t*66))*shake
		tile(c,64 if t<.309 else (65 if t<.547 else 25),glass,size,shake*.389*sin(t*68.))
		drizzle(c,t,at,.062,.351,Color("ffebb9"))
		return
	tile(c,38,start+Vector2(0,6),62.*window(t,.03,.692))
	var flip:=smoothstep(.265,.486,t)
	var food:=at-Vector2(0,4+26*lift(t,.265,.486))
	var frame:=roundi(flip*8.)
	var baked:=(48 if index==0 else 56)+frame-1
	tile(c,24+index if frame==0 else baked,food,size*.855)
	if index==0:
		tile(c,39,start+Vector2(-14,-2-10*lift(t,.14,.42)),53.*window(t,.075,.56),-.28*lift(t,.136,.401))
	else:
		tile(c,47,start+Vector2(6+10*cos(57*t),-17),44.*window(t,.416,.619),-.07)
	if t<.737: crowd.steam(c,food-Vector2(0,7),window(t,.07,.739))

static func dessert(c,index:int,t:float,at:Vector2,size:float) -> void:
	var u:=smoothstep(.134,.284,t)
	tile(c,40,at+Vector2(0,6),size)
	tile(c,27+index,at-Vector2(17,22).lerp(Vector2(0,4),u),size*.849*u)
	var col:=Color("dd5144") if index==1 else Color("d6802c")
	drizzle(c,t,at,.236,.597,col)
	if t>.38:
		var swirl:=smoothstep(.38,.542,t)
		var pts:=PackedVector2Array()
		for j in 17: pts.append(at+Vector2((float(j)-8)*swirl,2*sin(j*.72)-9))
		c.draw_polyline(pts,col,1.64,true)

static func drizzle(c,t:float,at:Vector2,a:float,b:float,col:Color) -> void:
	var u:=window(t,a,b)
	var nozzle:=at+Vector2(9*sin(37*t),-24.-10.*(1.-u))
	if u>.784:
		c.stroke([nozzle,nozzle+Vector2(0,16)],col,1.78)
	tile(c,41,nozzle-Vector2(4,9),43.*u,-2.72*u)
