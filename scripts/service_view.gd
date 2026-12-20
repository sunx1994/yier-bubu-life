extends "res://scripts/shop_crowd.gd"
## The camera is shared by floor, staff, props and actors. All coordinates
## below refer to the unscaled 1280 x 720 counter render.
const Scene=preload("res://scripts/dining_view.gd")
const Specialty=preload("res://scripts/specialty.gd")
const UNIFORM:={"cafe":0,"restaurant":1,"snackbar":1,"bakery":1,"mart":2,"flower":3,"cloth":3,
	"books":4,"gallery":4,"record":5,"cinema":5}
func focus(s,c) -> void:
	if s.kind=="restaurant":
		Scene.focus(c,dining)
		return
	if Specialty.handles(s,c,self):
		Specialty.focus(s,c,self,progress(c))
		return
	if c.animation!="pay" or not is_coffee(s,c): return
	var t:=progress(c)
	var blend:=smoothstep(0.,.135,t)*(1.-smoothstep(.929,1.,t))
	var k:=lerpf(1.,2.27,blend)
	var point:=Vector2(314.+36.*smoothstep(.59,.81,t),369.)
	c.lens=Transform2D(0.,Vector2.ONE*k,0.,Vector2(640,349).lerp(point,1.-blend)-point*k)
	c.local_frame()

func instruction(s,c) -> String:
	if YOU in line and not player_turn(): return "前面还有 %d 位  ·  正在排队"%line.find(YOU)
	if c.animation=="table": return s.label(c.life)+"  ·  "+dining.status()
	if not player_turn(): return ""
	if progress(c)>=0. and Specialty.handles(s,c,self):
		return Specialty.hint(s,c,self,progress(c))
	if c.animation=="pay":
		if is_coffee(s,c):
			var t:=progress(c)
			if t<.29: return "正在研磨咖啡豆"
			if t<.54: return "萃取浓缩咖啡"
			if t<.74: return "倒入热牛奶，拉个爱心"
			return "你的热拿铁好了，请慢用！"
		return "下单  ·  "+s.label(c.life)+"  ·  领取点菜单"
	if c.animation=="ticket": return "请收好电影票"
	if c.room_action=="cash": return "轮到你了，去柜台吧"
	return ""

func prop(c,id:int,p:Vector2,size:=46.,angle:=0.,alpha:=1.) -> void:
	c.local_frame(p,angle)
	c.draw_texture_rect_region(c.tex("staff/goods"),Rect2(-size*.5,-size*.5,size,size),Rect2(id%4*100,id/4*100,100,100),Color(1.,1.,1.,alpha))
	c.local_frame()

func steam(c,p:Vector2,k:float) -> void:
	for i in 3:
		var pts:=PackedVector2Array()
		var age:=fmod(clock*.94+i*.34,1.)
		for j in 9:
			var h:=age*24.+j*1.6
			pts.append(p+Vector2((i-1)*5+sin(clock*5.+h*.21+i)*2.,-h))
		c.draw_polyline(pts,Color(1.,.99,.88,.78*(1.-age)*k),1.55,true)

func carry(c,p:Vector2,flip:bool,bob:float,behind:bool) -> void:
	var hand:=p+Vector2(22 if flip else -22,-29-bob)
	if behind: hand=p+Vector2(-15,-31-bob)
	elif c.vertical>0: hand=p+Vector2(0,-27-bob)
	elif c.walking: hand.x+=5. if flip else -5.
	prop(c,2,hand,47.)
	steam(c,hand-Vector2(0,9),.55)

func host(c,index:int,pose:int,at:Vector2,k:float) -> void:
	var uv:=Rect2(200*(pose%8),220*(index*2+pose/8),200,220)
	c.draw_texture_rect_region(c.tex("staff/keepers"),Rect2(at-Vector2(100,184)*k,Vector2(200,220)*k),uv)

func draw_till(s,c) -> void:
	var t:=progress(c)
	var coffee:=is_coffee(s,c)
	var nook:bool=s.kind in s.NOOK
	var mood:=fmod(clock,7.9)
	var taking:bool=player_turn() and c.life.panel in ["take","tickets"]
	var pose:=1 if fmod(clock,3.37)<.15 else 0
	var x:=3.39 if not nook else 3.49
	var y:=6.55 if not nook else 7.12
	var bob:=sin(clock*3.3)*1.4
	if t>=0.:
		if coffee:
			# Left to the grinder, back to the milk jug, then along the worktop.
			x=3.45-.31*smoothstep(.05,.19,t)+.30*smoothstep(.40,.56,t)+1.39*smoothstep(.66,.83,t)
			if t<.1: pose=5
			elif t<.18: pose=7
			elif t<.3: pose=8 if int(t*28)%2 else 9
			elif t<.49: pose=7 if int(t*17)%2 else 9
			elif t<.56: pose=10
			elif t<.69: pose=11 if t<.64 else 10
			elif t<.75: pose=12
			elif t<.81: pose=13
			elif t<.93: pose=14 if t<.855 else 15
			else:
				pose=13 if t<.96 else 5
				x-=1.36*smoothstep(.91,1.,t)
			bob+=2.25*sin(t*70.) if t<.28 or (t>.68 and t<.84) else 0.
		else:
			var reach:=smoothstep(.59,.805,t)*(1.-smoothstep(.89,1.,t))
			x+=reach*(.47 if nook else 1.39)
			if Specialty.handles(s,c,self): pose=Specialty.pose(s,c,self,t)
			else: pose=5+int(clock*7)%2 if t<.52 else (13 if t<.72 else 15)
	elif taking or (player_turn() and c.room_action=="cash"):
		pose=2 if mood<.8 else 5
	elif mood<1.55 or (clock-idle_since<.94):
		pose=2+int(clock*6.)%3
	elif mood>5.1 and mood<6.32:
		x-=.26*sin((mood-5.1)*2.5)
		pose=7 if mood<5.6 else 9
	elif mood>3.1 and mood<3.75: pose=5+int(clock*5)%2
	if cinema:
		var pos:=FloorPlan.screen(Vector2(3.6+.14*(x-3.4),1.28))
		host(c,UNIFORM[s.kind],pose,pos-Vector2(0,12+bob),.625)
		var slice:=Rect2(243,188,160,84)
		var tex:Texture2D=c.tex("shops/cinema")
		var mult:=tex.get_size()/Vector2(1280,720)
		c.draw_texture_rect_region(tex,slice,Rect2(slice.position*mult,slice.size*mult))
		return
	var feet:=FloorPlan.screen(Vector2(x,y))
	host(c,UNIFORM[s.kind],pose,feet-Vector2(0,bob),.755 if not nook else .709)
	c.draw_texture_rect(c.tex("staff/"+s.kind),Rect2(96,288,320,224),false)
	if t>=0. and t<.46:
		var glow:=Vector2(318,428) if nook else Vector2(332,414)
		c.draw_circle(glow,2.+sin(clock*12.),Color("a8ffe5"))
	if coffee and t>=.09 and t<.295:
		# Visible bean hopper and the glowing extraction switch.
		for j in 7:
			var phase:=clock*13.+j*TAU/7.
			c.draw_circle(Vector2(191+10*cos(phase),335+4*sin(phase)),2.,Color("7c4a38"))
		c.draw_circle(Vector2(218,376),3.4,Color("ffdc81"))

func draw_handoff(s,c) -> void:
	var t:=progress(c)
	if t<0.: return
	var person:Vector2=c.room_pos if service==null else service.feet
	var dest:=FloorPlan.screen(person)+Vector2(-21,-26)
	if service==null and not cinema and t>.71:
		var reach:=sin(PI*smoothstep(.71,.998,t))
		dest+=Vector2(-1.-8.*reach,-3.-6.*reach-1.2*sin(c.elapsed*3.))
	if Specialty.handles(s,c,self):
		Specialty.draw(s,c,self,t,dest)
		return
	if s.kind=="restaurant":
		if t>.27:
			var paper:=Vector2(309,389).lerp(Vector2(378,391),smoothstep(.42,.79,t)).lerp(dest,smoothstep(.8,.94,t))
			paper.y-=8.*sin(PI*smoothstep(.74,.96,t))
			prop(c,7,paper,55.*smoothstep(.27,.42,t),-.17)
		return
	# Brew into a cup, carry it to the worktop, pour a heart, then pass it
	# to the customer. A single shared trajectory prevents duplicate cups.
	if t<.17: return
	var step1:=smoothstep(.17,.275,t)
	var step2:=smoothstep(.43,.536,t)
	var step3:=smoothstep(.676,.841,t)
	var take:=smoothstep(.834,.931,t)
	var cup:=Vector2(263,385).lerp(Vector2(218,401),step1)
	cup=cup.lerp(Vector2(280,393),step2).lerp(Vector2(376,390),step3).lerp(dest,take)
	cup.y-=sin(step2*PI)*17.+sin(step3*PI)*8.+sin(take*PI)*7.
	var size:=lerpf(33.,48.,step2)
	c.shadow(cup+Vector2(0,10),size*.62,8,.33)
	prop(c,0 if t<.345 else (1 if t<.638 else 2),cup,size)
	if t>.285 and t<.426:
		c.stroke([Vector2(218,384),Vector2(218.3,395)],Color("7e4229"),1.8)
		c.draw_circle(Vector2(218,396),1.5+sin(clock*22.)*.5,Color("c87e42"))
	if t>.47 and t<.698:
		var tilt:=smoothstep(.47,.56,t)*(1.-smoothstep(.625,.691,t))
		var jug:=Vector2(248.,383.).lerp(Vector2(264.,363.),tilt)
		if tilt>.73: c.stroke([jug+Vector2(9,4),cup-Vector2(0,7)],Color("fff6de"),2.2)
		prop(c,3,jug,43.,tilt*.8)
	if t>.416: steam(c,cup-Vector2(0,9),smoothstep(.42,.54,t))

func draw_patron(c,s,g:Shopper,projection:=Vector2.INF,alpha:=1.) -> void:
	var p:=projection if projection.is_finite() else FloorPlan.screen(dining.guest_position(s,g))
	if dining.seated(g):
		Scene.patron(c,s,g,p)
		return
	var back:=absf(g.direction.y)>absf(g.direction.x) and g.direction.y<0.
	var front:=absf(g.direction.y)>absf(g.direction.x) and g.direction.y>0.
	var frame:=17 if back else (18 if front else 16)
	var mirror:=g.direction.x>.01 and not (back or front)
	if g.moving:
		frame=int(g.phase)
		if back or front: frame=(8 if back else 12)+int(g.phase/2)
	elif g.stage=="browse":
		frame=17 if g.delay>1.3 else (19 if g.delay>.86 else (20 if g.delay>.42 else 21))
	elif g.stage=="service": frame=22 if progress(c)<.83 else 23
	var uv:=Rect2(frame%12*144,(((g.id+look_offset)%5)*2+frame/12)*176,144,176)
	var size:=.775 if not cinema else .70
	var bob:=1.2*sin(clock*3.1+g.id)
	c.shadow(p,57,15,.34*alpha)
	c.local_frame(p+Vector2(0,bob),0.,Vector2(-size if mirror else size,size))
	c.draw_texture_rect_region(c.tex("staff/visitors"),Rect2(-72,-148,144,176),uv,Color(1.,1.,1.,alpha))
	c.local_frame()
	if g.stage.begins_with("mall_"):
		if g.bag>=0:
			var swing:=.16*sin(g.phase*PI/4) if g.moving else .035*sin(clock*4.)
			prop(c,g.bag,p+Vector2(21 if mirror else -21,-21+bob),48.,swing,alpha)
	elif g.stage=="browse" and g.delay<1.32:
		var u:=smoothstep(0.,.28,1.32-g.delay)
		var at:=p+Vector2(30,-91-6*u+2*sin(clock*5.))
		c.disk(at,17*u,Color("fff9e7"),Color("8c624d"),1.6)
		goods(c,s,g.shelf,at,41.*u)
	elif g.stage=="queue" or (g.stage=="service" and progress(c)<.30):
		var hand:=p+Vector2(19 if mirror else -19,-27+bob)
		if s.kind in s.Catalog.FOOD: prop(c,7,hand,38.,-.09)
		else: goods(c,s,g.shelf,hand,38.)
	elif g.bought and not g.finished:
		var at:=p+Vector2(20 if mirror else -20,-20+bob)
		if s.kind=="restaurant": prop(c,7,at,38.,-.07)
		elif s.kind in ["mart","cloth"] or (linked and g.stage=="leaving" and s.kind=="flower"): prop(c,4+g.id%2,at,42.,sin(g.phase*PI/4.)*.12)
		else: goods(c,s,g.shelf,at,43.)

func goods(c,s,slot:int,at:Vector2,size:float) -> void:
	if s.kind=="restaurant": Scene.Chef.dish(c,at,slot,size*.6)
	elif s.kind=="cafe" and slot==0: prop(c,2,at,size)
	else: Specialty.item(c,s,slot,at,size)
