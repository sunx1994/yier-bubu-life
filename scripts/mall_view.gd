extends "res://scripts/mall.gd"
## 3D backgrounds share the office projection. Separate world and HUD passes
## keep interaction coordinates fixed when the camera changes levels.
const NAVY:=Color("173b46")
const HONEY:=Color("ffda88")
const SEA:=Color("247d7c")
const ROSE:=Color("bc4f4b")
const SYMBOLS:={"cloth":"heart","flower":"clean","mart":"coin","books":"book","record":"sound","gallery":"heart","cinema":"heart","cafe":"cup","restaurant":"food"}
const GUIDE:=["服务台领章，也可以在本层购物","抓到娃娃，或读完书、听唱片、赏画","拍张照片，或看完电影、坐下用餐"]

func draw(c) -> void:
	if c.animation=="mall_ride":
		travel(c)
	else:
		scene(c,level)
		people(c)
		if c.animation=="mall_shot": snapshot(c)
		if c.animation in ["mall_seal","mall_gift"]: gift(c)
		if c.timer<=0 and not c.paused and c.life.panel=="" and plans.destination=="": markers(c)
		plans.draw(c,self)
	header(c)

# The upper balconies occlude the roof of the floor below. UVs stay
# matched to the original camera projection at every zoom level.
func scene(c,n:int,cutaway:=false) -> void:
	var tex:Texture2D=c.tex("mall/level%d"%n)
	if cutaway:
		var edge:=PackedVector2Array([Vector2(126,40),Vector2(1200,100),Vector2(1161,599),Vector2(82,539)])
		if n>1:
			edge[2].y+=29
			edge[3].y+=29
		var uv:=PackedVector2Array()
		for p in edge: uv.append(p/Vector2(1280,720))
		c.draw_colored_polygon(edge,Color.WHITE,uv,tex)
	else: c.draw_texture_rect(tex,c.SCREEN,false)
	if n==1:
		var pose:=int(guests.clock*5.)%3+2 if fmod(guests.clock,6.)<1.45 else 0
		if c.animation in ["mall_gift","mall_seal"]: pose=14
		guests.host(c,0,pose,Vector2(242,357+sin(c.elapsed*4)),.65)
		var slice:=Rect2(176,323,119,66)
		c.draw_texture_rect_region(tex,slice,slice)
		for i in 8:
			var t:=fposmod(c.elapsed*1.32+i*.241,1.)
			var point:=Vector2(10,6)+Vector2.from_angle(TAU*i/8.)*(.51+.47*t)
			var drop:=Plan.screen(point,.925+.09*sin(t*PI)-.59*t*t)
			c.draw_circle(drop,1.75,Color("efffff"))
		glint(c,Plan.screen(Vector2(10,6),1.637),0.)
	if n==3:
		for p in [Vector3(9.07,6,.63),Vector3(10.02,6.18,1.263),Vector3(10.974,6,.677)]:
			glint(c,Plan.screen(Vector2(p.x,p.y),p.z),p.x)
	# Direction indicators travel along the physical rails.
	for j in 2:
		for i in 5:
			var k:=fposmod(c.elapsed*.30+i*.20,1.)
			if j: k=1.-k
			var p:=Plan.screen(Vector2(15.375+3.5*k,6.125+1.125*j),.95+1.74*k)
			c.draw_circle(p,1.65,Color("ffe58a"))

func glint(c,p:Vector2,shift:float) -> void:
	var k:=maxf(0.,sin(shift+c.elapsed*2.6))
	if k<.4: return
	var at:=p+Vector2(-10,-6)
	for d in [Vector2(4,0),Vector2(0,6)]:
		c.stroke([at-d*k,at+d*k],Color(1.,1.,.86,k),1.6)

func people(c) -> void:
	if c.room_dest.x>=0:
		var p:=Plan.screen(c.room_dest)
		c.draw_arc(p,11.+1.4*sin(c.elapsed*9.),0.,TAU,30,Color("fffaf0"),3.,true)
		c.draw_circle(p,5.,c.TEAL)
	var actors:=[{"at":Plan.screen(c.room_pos).y,"type":"bear"}]
	var pal=c.store.pal
	if pal.who(c.life)>=0: actors.append({"at":Plan.screen(pal.feet).y,"type":"pal"})
	elif c.DateMeet.visible(c): actors.append({"at":Plan.screen(c.DateMeet.MALL_MEET).y,"type":"date"})
	for g in guests.patrons:
		actors.append({"at":Flow.pose(g).y,"type":"guest","guest":g})
	actors.sort_custom(func(a,b): return a.at<b.at)
	for a in actors:
		match a.type:
			"guest": draw_guest(c,guests,a.guest)
			"pal": pal.draw_walker(c,Plan.screen(pal.feet),131.)
			"date": c.DateMeet.draw_waiter(c,Plan.screen(c.DateMeet.MALL_MEET),131.)
			"bear":
				var p:=Plan.screen(c.room_pos)
				var flip:bool=c.facing_right
				var pose:="front_blink" if c.blinking() else "front"
				if c.walking:
					pose="walk"+str(int(c.step_phase))
					if c.vertical!=0:
						pose=("down" if c.vertical>0 else "back")+str(int(c.step_phase*.5))
						flip=false
				elif c.animation in ["mall_seal","mall_gift"] or c.vertical<0: pose="back"
				elif c.vertical==0: pose="idle_blink" if c.blinking() else "idle"
				c.shadow(p,71,17,.44)
				c.paint_bear(pose,p-Vector2(0,1.3+1.4*sin(4*c.elapsed)),114.,flip)

func header(c) -> void:
	var l=c.life
	c.box(Rect2(298,24,654,55),26,NAVY,Color("fff0c6"),1,3)
	c.text_at("松果商场",Vector2(368,51),21,HONEY)
	c.stroke([Vector2(438,36),Vector2(438,66)],Color("54757a"),1.8)
	var status:="%dF   %s"%[level,NAMES[level-1]]
	if waiting!="": status="等"+c.store.pal.title(l)+"一起走"
	elif c.animation=="mall_ride": status="%dF   →   %dF    %s"%[level,target,NAMES[target-1]]
	c.text_at(status,Vector2(545,51),19,c.CREAM)
	if l.weekend():
		for i in 3:
			var filled:bool=l.flags.has("seal"+str(i+1))
			var at:=Vector2(671+37*i,52)
			c.disk(at,14,HONEY if filled else NAVY,Color("d7b786") if filled else Color("6a9698"),1.4)
			c.text_at(str(i+1)+"F",at,13,NAVY if filled else Color("a0c3c3"))
	elif c.store.pal.who(l)>=0:
		c.hq.portrait(c,c.store.pal.who(l),Vector2(672,52),19)
		c.text_at(c.store.pal.title(l),Vector2(728,52),18,HONEY)
	else: c.text_at("中庭漫步",Vector2(713,52),16,Color("aad8d3"))
	if c.timer<=0 and not c.paused and l.panel=="":
		c.city.pill(c,Vector2(856,51),"导览  M","directory","book")
	else: c.text_at(task(c) if c.timer>0 else "松果广场",Vector2(850,51),17,HONEY)

func markers(c) -> void:
	var active:=primary(c)
	for i in 3:
		var shop:String=LEVELS[level-1][i]
		var id:="visit_"+shop
		var p:=Plan.screen(DOORS[i])
		c.hit(Rect2(p-Vector2(107,137),Vector2(214,133)),id)
		c.city.pill(c,Vector2(p.x,114+15*i),Catalog.TITLES[shop],id,SYMBOLS[shop],active==id)
	c.hit(Rect2(1035,176,116,124),"mall_lift")
	c.city.pill(c,Vector2(1095,147),"电梯","mall_lift","left",active=="mall_lift")
	var kiosk:String=EXTRA[level-1]
	c.hit(Rect2(155,304,156,117),kiosk)
	c.city.pill(c,Vector2(221,453),caption(c,kiosk),kiosk,["coin","heart","social"][level-1],active==kiosk or kiosk!="service")
	if level<3:
		c.hit(Rect2(920,330,151,56),"es_up")
		c.city.pill(c,Vector2(908,489),"上 %d 楼"%(level+1),"es_up","right",active=="es_up")
	if level>1:
		c.hit(Rect2(933,388,166,71),"es_down")
		c.city.pill(c,Vector2(1061,497),"下 %d 楼"%(level-1),"es_down","left",active=="es_down")
	if level==1:
		c.hit(Rect2(524,501,190,58),"mall_exit")
		c.city.pill(c,Vector2(617,556),"回广场","mall_exit","left",active=="mall_exit")

func travel(c) -> void:
	var t:float=1.-c.timer/c.duration
	var partner:int=c.store.pal.who(c.life)
	if c.room_pos.distance_to(LIFT)<1.:
		lift(c,t,partner)
		return
	var up:=target>level
	var slide:=smoothstep(.32,.68,t)
	var shift:=(1. if up else -1.)*720.
	for n in [level,target]:
		var offset:=shift*(slide-(1. if n==target else 0.))
		if absf(offset)>=720.: continue
		c.lens=Transform2D(0.,Vector2(0,offset))
		c.local_frame()
		scene(c,n)
		other_people(c,n)
		var from_here:bool=n==level
		var lane:=5.565 if (up==from_here) else 6.688
		var a:=smoothstep(.015,.47,t if from_here else 1.-t)
		escalator_actor(c,lane,a,-1)
		if partner>=0: escalator_actor(c,lane,smoothstep(.12,.56,t if from_here else 1.-t),partner)
		c.lens=Transform2D.IDENTITY
		c.local_frame()

func other_people(c,n:int) -> void:
	var crowd:Guests=visitors[n-1]
	for g in crowd.patrons: draw_guest(c,crowd,g)

func draw_guest(c,crowd,g) -> void:
	var opacity:=Flow.opacity(g)
	if opacity<=.001: return
	if g.stage in ["mall_ride","mall_land"]:
		g.direction=Vector2.RIGHT if g.stage=="mall_ride" else Vector2.LEFT
	crowd.draw_patron(c,self,g,Flow.pose(g),opacity)

func lift(c,t:float,partner:int) -> void:
	var wide:=smoothstep(.06,.33,t)*(1.-smoothstep(.71,.97,t))
	var travel_t:=smoothstep(.315,.697,t)
	var current:=lerpf(level,target,travel_t)
	var k:=lerpf(1.,.342,wide)
	var spacing:=413.
	var center:=Vector2(640.,325.).lerp(Vector2(612.,330.),wide)
	var mid:=lerpf(current,2.,wide)
	c.draw_rect(c.SCREEN,NAVY)
	if wide>.0:
		c.draw_texture_rect(c.shade_tex,Rect2(-274,-130,1752,984),false,Color("89c9c956"))
	for n in [1,2,3]:
		var pos:=center+Vector2(-640.,(mid-n)*spacing-325.)*k
		if wide==0. and n!=roundi(current): continue
		c.lens=Transform2D(0.,Vector2.ONE*k,0.,pos)
		c.local_frame()
		scene(c,n,wide>.001)
		other_people(c,n)
	c.lens=Transform2D.IDENTITY
	c.local_frame()
	var x:=center.x+k*(Plan.screen(LIFT).x-640.)+106.*wide
	var y:=center.y+k*((mid-current)*spacing-21.)
	if wide>.25:
		var top:=center.y+k*((mid-3)*spacing-21.)
		var bottom:=center.y+k*((mid-1)*spacing-21.)
		for x0 in [x-41.,x+41.]:
			c.stroke([Vector2(x0,top-91),Vector2(x0,bottom+12)],Color("547886"),5.)
			c.stroke([Vector2(x0+1,top-91),Vector2(x0+1,bottom+12)],Color("f4bc68"),1.8)
	if wide>.87:
		for i in 3:
			var pos:=Vector2(265,center.y+(mid-i-1.)*spacing*k)
			var chosen:=i+1==roundi(current)
			c.box(Rect2(pos-Vector2(99,25),Vector2(198,50)),20,HONEY if chosen else NAVY,Color("8ea5a3"),2)
			c.text_at("%dF   "%(i+1)+NAMES[i],pos,20,NAVY if chosen else c.CREAM)
		c.text_at("松果商场",Vector2(1036,270),26,HONEY)
		c.text_at("观光电梯",Vector2(1036,312),19,c.CREAM)
		c.text_at("%dF   →   %dF"%[level,target],Vector2(1036,363),25,c.CREAM)
	var at:=Vector2(x,y)
	c.box(Rect2(at-Vector2(56,106),Vector2(112,112)),9,Color("29546a"),HONEY,3,4)
	c.box(Rect2(at-Vector2(47,97),Vector2(94,94)),4,Color("79bbce"))
	var enter:=1.-smoothstep(.0,.12,t)+smoothstep(.91,1.,t)
	if partner>=0:
		c.image_at("hq/people/"+str(partner),at+Vector2(21-88*enter,-7+35.*enter),108.,.89)
	c.paint_bear("front",at+Vector2(-18 if partner>=0 else 0,34.*enter),92.+18*enter)
	if enter<.7:
		c.box(Rect2(x-55,y-26,110,29),5,Color("479cb7ac"),Color("a0e7ef"),2)
	c.box(Rect2(x-42,y-132,84,25),9,NAVY)
	c.text_at("%d F"%roundi(current),at-Vector2(0,120),17,HONEY)

func escalator_actor(c,lane:float,u:float,partner:int) -> void:
	var start:=Vector2(14.625,lane)
	if partner>=0: start=Vector2(14.375,4. if lane<6. else 8.125)
	var p:=start.lerp(Vector2(15.375,lane),smoothstep(0.,.22,u))
	var slope:=clampf((u-.22)/.78,0.,1.)
	p.x+=slope*3.5
	var at:=Plan.screen(p,.08+1.74*slope)
	c.shadow(at,57,14,.38)
	if partner<0: c.paint_bear("idle",at,110.,lane<6.)
	else: c.image_at("hq/people/w%d_0"%partner,at,119.,.89,lane<6.)

func gift(c) -> void:
	var k:float=1.-c.timer/c.duration
	var at:=Vector2(323,319-32*sin(k*PI))
	var coin:bool=c.animation=="mall_gift"
	c.disk(at,29,c.CREAM,HONEY,3.)
	if coin: c.icon("coin",at,1.2)
	else: c.text_at("1F",at,21,ROSE)
	for i in 8:
		c.draw_circle(at+Vector2.from_angle(i*PI/4.+k)*(32.+k*34.),3.,HONEY)

func snapshot(c) -> void:
	var t:float=c.duration-c.timer
	for side in [-1,1]:
		var at:=Vector2(264+side*120,302)
		c.stroke([at+Vector2(0,23),at,at-Vector2(side*23,0)],Color.WHITE,4.)
		var low:=at+Vector2(0,190)
		c.stroke([low-Vector2(0,23),low,low-Vector2(side*23,0)],Color.WHITE,4.)
	c.disk(Vector2(262,269),24,NAVY,HONEY,2.)
	c.text_at(str(maxi(1,3-int(t/.78))),Vector2(262,269),26,HONEY)
	if t>2.25: c.draw_rect(c.SCREEN,Color(1.,1.,1.,.86*(1.-smoothstep(2.25,2.77,t))))

func menu(c) -> void:
	if c.life.panel=="claw":
		machine.draw(c)
		return
	c.dim()
	if c.life.panel=="toys":
		machine.collection(c)
		return
	if c.life.panel=="postcard":
		postcard(c)
		return
	var l=c.life
	var elevator:bool=l.panel=="mall_lift"
	c.paper(Rect2(223,94,834,492),30)
	c.text_at("观光电梯" if elevator else "松果商场导览",Vector2(270,138),26,NAVY,HORIZONTAL_ALIGNMENT_LEFT)
	var desc:="请选择楼层" if elevator else "点楼层，走到电梯再换层"
	if l.weekend(): desc="周末集章  %d / 3    ·    一楼服务台领 30 金币"%stamps(l) if not l.flags.has("mall_bonus") else "周末集章完成    ·    奖励已领取"
	c.text_at(desc,Vector2(714,140),18,SEA)
	c.hit(Rect2(974,106,62,58),"mall_close")
	c.icon("close",Vector2(1006,136),.9)
	for i in 3:
		var n:=3-i
		var r:=Rect2(252,177+i*98,777,87)
		var here:=n==level
		var hot:bool=c.hit(r,"level"+str(n))
		c.box(r,17,Color("ffe8b3") if hot else (Color("d6eee4") if here else Color("f3e5cf")))
		c.disk(r.position+Vector2(47,43),29,SEA if here else NAVY,c.CREAM,2)
		c.text_at(str(n)+"F",r.position+Vector2(47,43),22,Color.WHITE)
		var line:String=NAMES[n-1]+"    "
		for shop in LEVELS[n-1]: line+=Catalog.TITLES[shop]+"   "
		c.text_at(line,r.position+Vector2(99,27),19,NAVY,HORIZONTAL_ALIGNMENT_LEFT)
		c.text_at(GUIDE[n-1] if l.weekend() else ["服务台  ·  商场南门","松果抓抓乐  ·  每天一只","星光拍照屋  ·  可和朋友合影"][n-1],r.position+Vector2(99,60),16,SEA,HORIZONTAL_ALIGNMENT_LEFT)
		if l.flags.has("seal"+str(n)):
			c.disk(r.position+Vector2(601,42),25,Color("ffefbd"),ROSE,2)
			c.text_at("已集",r.position+Vector2(601,42),16,ROSE)
		c.text_at("本层" if here else "去 %d 楼"%n,r.position+Vector2(703,43),20,NAVY)
	var collected:=0
	for toy in Crane.TOYS:
		if l.souvenirs.has(toy): collected+=1
	c.cta(Rect2(263,492,218,53),"玩偶收藏  %d / 5"%collected,"my_toys","",true,18)
	c.text_at("点楼层或按 1 – 3 乘梯",Vector2(665,520),17,c.INK)
	if l.souvenirs.has("photo"): c.cta(Rect2(838,492,169,53),"看纪念照","album","",true,18)

func postcard(c) -> void:
	var pic:Dictionary=c.life.souvenirs.photo
	var pal:int=pic.pal
	var pair:=pal>=0
	c.paper(Rect2(366,96,548,477),12)
	var card:=Rect2(385,115,510,330)
	var bg:Texture2D=c.tex("mall/level3")
	c.draw_texture_rect_region(bg,card,Rect2(115,289,238,154))
	var b:=Vector2(560 if pair else 640,422)
	if pair: c.image_at("hq/people/"+str(pal),Vector2(720,397),291.,.89)
	var dst:=Rect2(b-Vector2(119,223),Vector2(238,238))
	c.draw_texture_rect(c.tex("bear/front"),dst,false)
	c.clothes("bear/front",dst.grow(238*.15),Rect2(-48,-48,416,416),Color.WHITE,pic.wear)
	c.icon("heart",Vector2(653,183),1.16)
	var name:String=c.Life.Colleagues.PEOPLE[pal][0] if pair else "小熊"
	c.text_at("第 %d 天   ·   松果商场   /   "%pic.day+("和"+name if pair else "独自逛街"),Vector2(640,481),19,NAVY)
	c.cta(Rect2(550,508,180,45),"收好照片","mall_close","E",false,18)
