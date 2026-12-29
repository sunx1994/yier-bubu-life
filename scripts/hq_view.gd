extends "res://scripts/hq.gd"

const Layers = preload("res://scripts/hq_regions.gd")
var regions := Layers.ITEMS
var art := "hq/"
const SIZE := 109.
const GOLD := Color("ffcc68")
const NAVY := Color("18364be8")
const LIFT := Vector2(536,156)

func caption(c,id:String) -> String:
	match id:
		"topic","smalltalk": return "找"+Social.PEOPLE[Social.who(c.life)][0]
		"invite": return "约午饭"
		"meal_pair": return "一起吃饭"
		"work": return c.life.work_name()
		"assist": return c.life.HELP[c.life.help_dept()]
		"meeting": return "去开会"
		"team": return "找同事帮忙"
		"rest": return "喝咖啡"
		"leave": return "下楼回家"
	return c.LABEL.get(id,"")

func layer(c,index:int) -> void:
	var item: Array=regions[index]
	var r:Rect2=item[0]
	c.draw_texture_rect_region(c.tex(art+"front"),Rect2(r.position/1.5,r.size/1.5),Rect2(item[1],r.size))

func staff(c,idx:int,pos:Vector2) -> void:
	var phase:float=c.elapsed+idx*.86
	var beat:=fmod(phase,2.48+.17*idx)
	var nod:bool=beat<.167 or (idx==6 and c.life.office_task()=="director" and beat>.67 and beat<.90)
	var p:=screen(pos)+Vector2(0,sin(phase*3.7)*.85)
	c.image_at("hq/people/%d"%idx+("b" if nod else ""),p,159,.875)

# Two delegates walk the aisles, gather behind the table and return after the briefing.
# Paths begin and end at chair centres, outside the player's walkable grid.
var delegate_routes := {}
var gathering := false
var elapsed_move := 0.
const STEP_SPEED := 4.0

# The manager checks the central aisle once, then heads back before
# assigning work. A resumed ongoing shift starts with the manager seated.
var rounds:=Curve2D.new()
var round_time:=0.
const ROUND_START:=.9
const LEG:=3.
const HELLO:=1.3

func manager(c) -> void:
	var dt:=round_time-ROUND_START
	if dt<=0. or dt>=2*LEG+HELLO:
		staff(c,6,Vector2(17.48,1.318))
		return
	if dt>=LEG and dt<=LEG+HELLO:
		var feet:=screen(rounds.sample_baked(rounds.get_baked_length()))
		c.shadow(feet,47,12,.3)
		c.image_at("hq/people/w6_0",feet,133,.89)
		var at:=feet+Vector2(0,-123.)
		c.box(Rect2(at-Vector2(75,17),Vector2(150,34)),17,c.CREAM,c.INK,2,3)
		c.text_at("大家辛苦啦！",at,17)
		return
	var progress:=dt/LEG if dt<LEG else (2*LEG+HELLO-dt)/LEG
	moving_staff(c,6,rounds,progress*rounds.get_baked_length(),dt<LEG)

func arrive(l) -> void:
	rounds.clear_points()
	for p in [Vector2(17.48,1.318),Vector2(15.08,1.318),Vector2(15.08,5.22),Vector2(10.88,5.22)]:
		rounds.add_point(p)
	round_time=0. if l.work==0 else 10.
	delegate_routes.clear()
	meal_seat=-1
	meal_at=0.
	gathering=l.office_task()=="meeting"
	elapsed_move=10.
	for i in 2:
		var department:int=l.help_dept() if i==0 else l.partner_dept()
		var x:float=DESKS[department]+(-1.83 if i==0 else 1.83)
		var aisle:=5.0+.64*i
		var path:=Curve2D.new()
		path.bake_interval=.09
		for pos in [Vector2(x,7.28),Vector2(x,aisle),Vector2(4.61+i*.42,aisle),Vector2(4.61+i*.42,1.427),Vector2(1.205+i*2.39,1.427)]:
			path.add_point(pos)
		delegate_routes[2*department+i]=path

func tick(c,delta:float) -> void:
	if c.life.work>=2: round_time=10.
	elif c.life.panel=="": round_time=minf(10.,round_time+delta)
	var assemble:bool=c.life.office_task()=="meeting" or (c.life.work==0 and c.animation=="work" and c.timer<2.58)
	if assemble!=gathering:
		gathering=assemble
		elapsed_move=0.
	elapsed_move=minf(10.,elapsed_move+delta)
	if meal_seat>=0:
		going_to_lunch=c.room_action=="meal_pair" or c.pending=="invite"
		delay=maxf(0.,delay-delta)
		if delay<=0.:
			meal_at=move_toward(meal_at,meal_path.get_baked_length() if going_to_lunch else 0.,meal_speed*delta)
		if not going_to_lunch and meal_at<=0.: meal_seat=-1

func desk_people(c) -> void:
	for i in 6:
		if Social.absent(c.life,i): continue
		var home:=Vector2(DESKS[i/2]+(-1.83 if i%2==0 else 1.83),7.28)
		if meal_seat==i and meal_at>0.:
			if meal_at>=meal_path.get_baked_length()-.001: staff(c,i,meal_path.sample_baked(meal_at))
			else: moving_staff(c,i,meal_path,meal_at,going_to_lunch)
			continue
		if not delegate_routes.has(i):
			staff(c,i,home)
			continue
		var path:Curve2D=delegate_routes[i]
		var length:=path.get_baked_length()
		var speed:=maxf(STEP_SPEED,length/4.25)
		var progress:=clampf((elapsed_move-.18*(i%2))*speed,0.,length)
		var at:=progress if gathering else length-progress
		var pos:=path.sample_baked(at)
		if at<=.001 or at>=length-.001:
			staff(c,i,pos)
			continue
		moving_staff(c,i,path,at,gathering)
	manager(c)

func moving_staff(c,i:int,path:Curve2D,at:float,outbound:bool) -> void:
	var pos:=path.sample_baked(at)
	var length:=path.get_baked_length()
	var dir:=path.sample_baked(minf(length,at+.09))-path.sample_baked(maxf(0.,at-.09))
	var flip:bool=(dir.x>0 if absf(dir.x)>.01 else dir.y>0)==outbound
	var p:=screen(pos)
	c.shadow(p,47,12,.3)
	c.image_at("hq/people/w%d_%d"%[i,1+int(c.elapsed*10+i)%5],p,133,.89,flip)

func player(c) -> void:
	var feet:=screen(c.room_pos)
	var mode:="bear/front_blink" if c.blinking() else "bear/front"
	var flip:bool=c.facing_right
	var bob:=1.05*sin(c.elapsed*3.)
	var act:String=c.animation
	var phase:=int(c.step_phase)%8
	if c.walking:
		if c.vertical==0: mode="motion/stride/%02d"%phase
		else:
			mode=("bear/down" if c.vertical>0 else "bear/back")+str(phase/2)
			flip=false
		bob=-2.2*absf(sin(c.step_phase*PI/4.))
	elif act!="":
		var t:float=1.-c.timer/c.duration
		flip=act in ["chat","team","raise"]
		if c.pending in ["topic","smalltalk"]: flip=Social.who(c.life)%2==0
		match act:
			"work","bonus":
				var u:=smoothstep(0.,.115,t)*smoothstep(0.,.125,1.-t)
				feet=feet.lerp(screen(Vector2(DESKS[c.life.job_index()],7.51)),u)
				bob=-7.*sin(PI*u)
				var f:=int((c.duration-c.timer)*c.Acting.FPS)
				mode="hq/typing/%02d"%(f%c.Acting.KEYFRAMES if f<c.Acting.OUT_FRAME else 16+(f-c.Acting.OUT_FRAME))
			"leave":
				mode="bear/back%d"%(int(c.elapsed*9)%4)
				feet=feet.lerp(screen(Vector2(7.625,.63)),t)
			"rest": mode=c.motion_key("coffee")
			"chat","team","assist","raise","meeting":
				mode="bear/idle_blink" if c.blinking() else "bear/idle"
				bob=-absf(sin(PI*t*3.))*3.
				if act=="meeting":
					feet+=Vector2(0,-28.*smoothstep(0.,.2,t)*smoothstep(0.,.2,1.-t))
				if act=="raise": feet.x+=35.*sin(PI*t)
			"lunch":
				# Both solo and invited meals use the pantry, independent of home meals.
				var frames: int = c.CLIPS[act][1]
				mode="hq/lunch/%02d"%clampi(int(t*frames),0,frames-1)
				feet=feet.lerp(screen(Vector2(12.06,3.12)),smoothstep(0.,.18,t)*smoothstep(0.,.18,1.-t))
				flip=true
			_: mode=c.motion_key(act)
	c.shadow(feet,71,18,.43)
	c.bear_frame(mode,feet+Vector2(0,bob),SIZE,.9375,flip)

func actors(c) -> void:
	var y:float=c.room_pos.y
	var working:bool=c.animation in ["work","bonus"]
	# People are drawn on the chairs. Reapplying an entire chair layer on top
	# of the occupied seats would put their backrests in front of the staff.
	if y<3.05 and not working:
		player(c)
	desk_people(c)
	layer(c,0)
	layer(c,1)
	if y<3.03: layer(c,2)
	if y>=3.05 or working: player(c)
	if y<4.29: layer(c,3)
	if y<6.84 and not working and y>=5.65:
		# Only the empty chair in the middle of each pod can overlap the bear.
		for i in 3:
			if absf(c.room_pos.x-DESKS[i])>1.22: continue
			var r:Rect2=regions[4+i][0]
			var cx:=screen(Vector2(DESKS[i],7.28)).x*1.5
			var cut:=Rect2(cx-46,r.position.y,92,r.size.y)
			var uv:Vector2=regions[4+i][1]+cut.position-r.position
			c.draw_texture_rect_region(c.tex(art+"front"),Rect2(cut.position/1.5,cut.size/1.5),Rect2(uv,cut.size))
	if y<8.84:
		for i in 3: layer(c,7+i)
	if c.pending in Social.CHOICES:
		social_bubble(c)
	elif c.animation in ["assist","chat","team","meeting","raise"]:
		var t:float=1.-c.timer/c.duration
		var q:=screen(c.room_pos)+Vector2(0,-116.-5*sin(PI*t))
		var title:String={"meeting":"这版通过！","chat":"早呀！","team":"一起做吧！","assist":"交给我！","raise":"谈谈加薪"}[c.animation]
		c.box(Rect2(q-Vector2(52,15),Vector2(104,30)),14,c.CREAM,c.INK,1,2)
		c.text_at(title,q,16)
		if t>.57: c.icon("heart",q+Vector2(0,-20.-(t-.57)*36.),.62)

func banner(c) -> void:
	var l=c.life
	var job:int=l.job_index()
	var status:=where(c.room_pos)
	var line: String
	if c.pending=="invite": line="和"+Social.PEOPLE[Social.who(l)][0]+"一起吃午饭"
	elif c.pending in ["topic","smalltalk"]: line="正在和"+Social.PEOPLE[Social.who(l)][0]+"聊天"
	elif l.panel in Social.PANELS: line="同事录   ·   聊聊爱好，约顿午饭"
	elif c.animation=="meeting": line="讨论"+l.MEET[job]+"，把分工记下来"
	elif c.animation=="assist": line="正在帮"+l.TEAMS[l.help_dept()]+l.HELP[l.help_dept()]
	elif c.animation=="team": line="和"+l.TEAMS[l.partner_dept()]+"一起处理临时任务"
	elif c.animation=="bonus": line="赶一赶进度，今天能多拿 20 金币"
	elif l.panel=="boss": line="选择临时任务的处理方式"
	elif c.note_time>0 and c.note!="": line=c.note
	elif c.room_action!="": line="前往"+where(spot(c.room_action,l))+"  ·  "+caption(c,c.room_action)
	elif l.work==3: line="工资已到账  +%d   ·   去电梯下楼吧"%l.total_pay()
	elif l.office_task()=="director": line="老板在办公室等你，过去聊聊吧"
	elif l.office_task()=="meeting": line="去会议室确认"+l.MEET[job]+("，也可以先吃饭" if not l.flags.has("lunch") else "")
	elif l.office_task()=="team": line="去"+l.TEAMS[l.partner_dept()]+"找同事协作"
	elif l.office_task()=="bonus": line="回工位处理老板交办的任务"
	else: line="%s   ·   日薪 %d   ·   最早 %s 下班"%[l.rank_name(),l.total_pay(),l.finish_time(job)]
	c.box(Rect2(309,13,636,69),24,NAVY,Color("c7d9cb85"),1,3)
	c.box(Rect2(329,27,95,39),14,c.CAREER_COLORS[job])
	c.text_at(l.TEAMS[job],Vector2(376,46),18,Color.WHITE)
	c.text_at(l.job_name()+"   /   "+status,Vector2(442,32),18,c.CREAM,HORIZONTAL_ALIGNMENT_LEFT)
	c.text_at(line,Vector2(442,59),16,Color("ffdb98"),HORIZONTAL_ALIGNMENT_LEFT)
	c.text_at("工作   %d / 3"%l.work,Vector2(876,33),16,c.CREAM)
	for i in 3:
		c.box(Rect2(828+i*34,52,29,8),4,GOLD if l.work>i else Color("647787"))

func signboard(c,at:Vector2,title:String,color:Color) -> void:
	var wide:=float(title.length())*15.+28.
	c.box(Rect2(at.x-wide*.5,at.y-12,wide,24),8,color,Color("fff1da"),1,2)
	c.text_at(title,at,15,Color.WHITE)

func labels(c) -> void:
	var l=c.life
	var ink:=Color("385361")
	for item in [[Vector2(215,315),"会议室"],[Vector2(795,350),"茶水间"],[Vector2(1061,362),"老板办公室"]]:
		if screen(c.room_pos).distance_to(item[0]+Vector2(0,52))>65:
			signboard(c,item[0],item[1],ink)
	c.box(Rect2(522,100,32,13),3,Color("293f4f"))
	c.text_at("08",Vector2(538,106),10,GOLD,1,true)
	for i in 3:
		var at:=screen(Vector2(DESKS[i],8.87),.36)
		signboard(c,at,l.TEAMS[i],c.CAREER_COLORS[i])
	if c.timer>0 or c.paused or l.panel!="": return
	if c.room_dest.x>=0:
		var dest:=screen(c.room_dest)
		c.draw_arc(dest,11+2*sin(c.elapsed*6),0,TAU,22,Color("fff7c9"),2,true)
		c.draw_circle(dest,4,GOLD)
	var available:=options(l)
	var work_id:String=l.office_task()
	var focus:=primary(c)
	var actor:=screen(c.room_pos)
	var high:=""
	var hover:=Vector2.ZERO
	var desk_x:float=DESKS[l.job_index()]
	for id in available:
		var pt:=screen(spot(id,l))
		var at:=pt-Vector2(0,81)
		var area:=Rect2(at-Vector2(43,25),Vector2(86,87))
		var symbol:="social"
		var title:=""
		match id:
			"work","bonus":
				var seat:=screen(Vector2(desk_x,7.28))
				at=seat-Vector2(0,70)
				area=Rect2(seat-Vector2(46,66),Vector2(92,119))
				title=l.work_name() if id=="work" else "补做任务"
				symbol="pc"
			"meeting":
				at=Vector2(252,183)
				area=Rect2(134,111,249,217)
				title="开会"
			"director","raise":
				at=Vector2(1051,144)
				title="来一下！" if id=="director" else "申请加薪"
				area=Rect2(933,135,239,238)
				symbol="social" if id=="director" else "coin"
			"chat","assist","team":
				var seat:=screen(Vector2(spot(id,l).x+(-.92 if id=="assist" else .92),7.28))
				area=Rect2(seat-Vector2(45,94),Vector2(90,126))
				at=seat-Vector2(0,102)
				if id=="assist": title="帮帮我！"
				if id=="team": title="一起做"
			"rest":
				at=Vector2(746,161)
				area=Rect2(683,116,125,121)
				symbol="cup"
			"lunch":
				at=Vector2(803,269)
				area=Rect2(745,242,119,90)
				symbol="food"
			"leave":
				at=LIFT
				area=Rect2(468,100,146,154)
				title="下楼"
				symbol="left"
		var hit_id:String="pal%d"%(l.job_index()*2) if id=="chat" else id
		var hot:bool=c.hit(area,hit_id)
		if actor.distance_to(at+Vector2(0,71))<57 and c.room_action==id: continue
		if hot:
			high=caption(c,id)
			if id=="assist": high+="   +8 金币"
			hover=at
		var selected:bool=id==work_id or id==focus
		if title!="":
			var highlight:bool=id in ["director","assist"]
			var col:Color=GOLD if selected else c.CREAM
			if highlight: col=Color("f98c6a") if id=="director" else Color("ffdf99")
			var w:float=c.face.get_string_size(title,0,-1,16).x+48.
			if highlight: at.y+=2.6*sin(c.elapsed*4)
			var r:=Rect2(at.x-w*.5,at.y-16,w,32)
			c.hit(r,id)
			c.box(r,15,col,c.INK,2,3)
			c.polygon([at+Vector2(-6,14),at+Vector2(0,22),at+Vector2(6,14)],col)
			c.stroke([at+Vector2(-6,15),at+Vector2(0,22),at+Vector2(6,15)],c.INK,1.7)
			c.icon(symbol,Vector2(r.position.x+19,at.y),.67)
			c.text_at(title,at+Vector2(12,0),16)
		else:
			c.disk(at,16,GOLD if hot or selected else c.CREAM,c.INK,1.8)
			c.icon(symbol,at,.71)
			c.hit(Rect2(at-Vector2(20,20),Vector2(40,40)),hit_id)
	if seat_buttons(c): return
	if high!="":
		var w:float=c.face.get_string_size(high,0,-1,16).x+28
		var p:=hover-Vector2(0,39)
		if p.y<110: p.y=hover.y+47
		c.box(Rect2(p.x-w/2,p.y-16,w,32),12,NAVY)
		c.text_at(high,p,16,c.CREAM)

func backdrop(c) -> void:
	c.draw_texture_rect(c.tex(art+"office"),c.SCREEN,false)

func draw(c) -> void:
	if c.animation=="work" and c.acting.cutaway(c,c.duration-c.timer): return
	backdrop(c)
	actors(c)
	labels(c)
	banner(c)

# Social interactions start at the colleague's desk, then follow the same
# walk/cancel/commit rules as regular office actions.
var meal_seat := -1
var meal_path := Curve2D.new()
var meal_speed := 0.
var meal_at := 0.
var delay := 0.
var going_to_lunch := false

func off_desk(l,i:int) -> String:
	if Social.absent(l,i): return "请假中"
	if Social.attending(l,i): return "在开会"
	if meal_seat==i: return "在茶水间"
	if delegate_routes.has(i) and not gathering:
		var length:float=delegate_routes[i].get_baked_length()
		if elapsed_move<minf(length/STEP_SPEED,4.25)+.18*(i%2): return "回工位中"
	return ""

func social_key(c,key:Key) -> bool:
	var l=c.life
	if c.timer>0: return false
	if key==KEY_C and l.panel in ["","roster","pal"]:
		c.request("roster" if l.panel=="" else "close_roster")
		return true
	if l.panel not in Social.PANELS: return false
	if key==KEY_ESCAPE: c.request("close_roster")
	elif l.panel=="roster" and key>=KEY_1 and key<=KEY_6:
		c.request("pal%d"%(key-KEY_1))
	elif l.panel=="pal" and key>=KEY_1 and key<=KEY_3:
		c.request(Social.CHOICES[key-KEY_1])
	return true

func start_meal(c,i:int) -> void:
	if not c.target_floor(ROOMS.lunch,"meal_pair"): return
	meal_seat=i
	meal_at=0.
	going_to_lunch=true
	delay=.47
	var x:float=DESKS[i/2]+(-1.83 if i%2==0 else 1.83)
	meal_path.clear_points()
	for p in [Vector2(x,7.28),Vector2(x,5.05),Vector2(10.87,5.05),
		Vector2(10.87,1.81),Vector2(13.76,1.81),Vector2(13.76,2.94)]:
		meal_path.add_point(p)
	var distance:=0.
	for j in range(1,route.size()): distance+=route[j].distance_to(route[j-1])
	meal_speed=clampf(meal_path.get_baked_length()/(distance/SPEED+1.0),3.8,5.1)

func social_action(c,id:String) -> bool:
	var l=c.life
	if l.panel not in ["","roster","pal"]: return false
	if id in ["roster","close_roster","pal0","pal1","pal2","pal3","pal4","pal5"]:
		c.stop_route()
		c.buttons.clear()
		if id.begins_with("pal"):
			l.flags.seat=int(id.right(1))
			l.panel="pal"
		else:
			l.panel="roster" if id=="roster" else ""
		c.play_cue("pop")
		return true
	if id not in Social.CHOICES and id!="meal_pair": return l.panel in Social.PANELS
	var i:=Social.who(l)
	var task: String="invite" if id=="meal_pair" else id
	if not Social.allowed(l,i,task): return true
	if id=="meal_pair":
		if c.room_action==id or meal_seat!=i or l.panel!="": return true
	elif off_desk(l,i)!="" or (id=="invite" and meal_seat>=0): return true
	var target:=spot(id,l)
	if c.room_pos.distance_to(target)>.15:
		if l.panel=="pal":
			l.panel=""
			c.buttons.clear()
			c.target_floor(target,id)
		return true
	c.stop_route()
	l.panel=""
	c.buttons.clear()
	if id=="invite":
		start_meal(c,i)
		return true
	c.play_cue("tap")
	c.note_time=0
	c.animation="lunch" if id=="meal_pair" else "chat"
	c.duration=4. if id=="meal_pair" else 2.4
	c.timer=c.duration
	c.pending=task
	return true

func social_bubble(c) -> void:
	var i:=Social.who(c.life)
	var t:float=1.-c.timer/c.duration
	var meal:bool=c.pending=="invite"
	if meal and meal_at<meal_path.get_baked_length(): return
	var pos:=screen(Vector2(13.76,2.94) if meal else Vector2(DESKS[i/2]+(-1.83 if i%2==0 else 1.83),7.28))
	var quote:=Social.response(c.life,i)
	if meal: quote="我带了小菜，一起吃！" if Social.score(c.life,i)>=Social.FRIEND else "明天也一起吃吧？"
	elif c.pending=="smalltalk" and not load("res://scripts/dates.gd").due(c.life,i): quote="今天也辛苦啦！" if c.life.minutes>=720 else "早呀，今天也要加油！"
	var width:float=c.face.get_string_size(quote,0,-1,17).x+38
	var at:=Vector2(clampf(pos.x,width/2.+18,1262-width/2.),pos.y-(133 if meal else 183)-3*sin(PI*t))
	c.box(Rect2(at-Vector2(width/2.,20),Vector2(width,40)),19,c.CREAM,c.INK,2,4)
	c.text_at(quote,at,17)
	c.icon("heart",pos+Vector2(38,-87.-22*t),.6+.23*sin(t*PI))

func seat_buttons(c) -> bool:
	var l=c.life
	c.chip(Vector2(116,565),"roster","同事录  C","social",false,false)
	var found:=-1
	for i in 6:
		if Social.absent(l,i):
			var seat:=screen(Vector2(DESKS[i/2]+1.83,7.28))
			var notice:=Rect2(seat-Vector2(27,81),Vector2(100,29))
			c.box(notice,12,Color("516879"),c.CREAM,1,2)
			c.text_at(Social.PEOPLE[i][0]+"请假",notice.get_center(),16,c.CREAM)
			c.hit(notice,"pal%d"%i)
			continue
		if off_desk(l,i)!="": continue
		var at:=screen(Vector2(DESKS[i/2]+(-1.83 if i%2==0 else 1.83),7.28))
		var r:=Rect2(at-Vector2(36,94),Vector2(72,85))
		if c.hit(r,"pal%d"%i): found=i
	if found==-1: return false
	var p:=screen(Vector2(DESKS[found/2]+(-1.83 if found%2==0 else 1.83),7.28))
	p.y-=147
	c.box(Rect2(p-Vector2(68,19),Vector2(136,38)),18,NAVY)
	c.text_at(Social.PEOPLE[found][0],p-Vector2(31,0),18,c.CREAM)
	c.icon("heart",p+Vector2(6,0),.6)
	c.text_at(str(Social.score(l,found)),p+Vector2(35,0),17,c.CREAM,1,true)
	return true

func portrait(c,i:int,p:Vector2,r:float) -> void:
	c.disk(p,r,[Color("deebd6"),Color("ffe5c0"),Color("dce7f9")][i/2],c.CAREER_COLORS[i/2],2)
	c.draw_texture_rect_region(c.tex("hq/people/"+str(i)),Rect2(p-Vector2(r,r),Vector2.ONE*r*2.),Rect2(67,58,106,106))

func gauge(c,n:int,p:Vector2,w:int) -> void:
	c.box(Rect2(p,Vector2(w,10)),5,Color("eadad2"))
	if n>0: c.box(Rect2(p,Vector2(maxf(5.,w*n/100.),10)),5,Color("ee8293"))
	for tier in [Social.FRIEND,Social.CLOSE]:
		var x:float=p.x+w*tier/100.
		c.draw_line(Vector2(x,p.y),Vector2(x,p.y+10),Color.WHITE,2.)

func social_menu(c) -> void:
	c.dim()
	if c.life.panel=="pal":
		detail(c,Social.who(c.life))
		return
	c.paper(Rect2(175,89,930,536),32)
	c.icon("social",Vector2(230,141),1.1)
	c.text_at("同事录",Vector2(262,141),29,c.INK,0)
	c.text_at("点击头像或按 1 至 6，选一位同事",Vector2(390,143),18,c.FAINT,0)
	c.cta(Rect2(973,115,96,43),"关闭","close_roster","",true,17)
	for i in 6:
		var p:=Vector2(207+292*(i/2),192+169*(i%2))
		var n:=Social.score(c.life,i)
		var card:=Rect2(p,Vector2(280,156))
		var hot:bool=c.hit(card,"pal%d"%i)
		var dept:Color=c.CAREER_COLORS[i/2]
		c.box(card,22,Color("fff0d0") if hot else Color("fffdf8"),dept if hot else Color("dfc9b3"),2,2)
		portrait(c,i,p+Vector2(53,55),35)
		c.disk(p+Vector2(27,29),12,dept,Color.WHITE,1.5)
		c.text_at(str(i+1),p+Vector2(27,29),14,Color.WHITE,1,true)
		c.text_at(Social.PEOPLE[i][0],p+Vector2(106,39),22,c.INK,0)
		c.text_at(Social.PEOPLE[i][1],p+Vector2(106,73),16,c.FAINT,0)
		c.box(Rect2(p+Vector2(193,20),Vector2(69,31)),14,dept)
		c.text_at(c.life.TEAMS[i/2],p+Vector2(227,35),15,Color.WHITE)
		c.icon("heart",p+Vector2(33,108),.6)
		c.text_at(str(n),p+Vector2(60,108),16,c.INK,1,true)
		c.text_at(Social.level(n),p+Vector2(88,108),16,c.INK,0)
		var status:String=off_desk(c.life,i)
		if status=="": status="聊过了" if Social.talked(c.life,i) else "在工位"
		c.text_at(status,p+Vector2(256,108),15,dept,2)
		gauge(c,n,p+Vector2(24,129),232)
	c.text_at("好感 25 成为朋友，一起午餐多回 8 精力。好感 60 成为挚友，每天到岗送咖啡。",Vector2(640,567),18)

func detail(c,i:int) -> void:
	var l=c.life
	var n:=Social.score(l,i)
	var person:Array=Social.PEOPLE[i]
	var hue:Color=c.CAREER_COLORS[i/2]
	c.paper(Rect2(252,124,776,465),30)
	portrait(c,i,Vector2(368,243),68)
	c.text_at(person[0],Vector2(470,192),30,c.INK,0)
	c.text_at(l.TEAMS[i/2]+"   ·   "+person[1],Vector2(470,237),19,hue,0)
	c.icon("heart",Vector2(483,280),.8)
	c.text_at("%d   %s"%[n,Social.level(n)],Vector2(508,280),18,c.INK,0)
	gauge(c,n,Vector2(613,275),234)
	c.cta(Rect2(866,154,89,41),"同事录","roster","",true,17)
	c.hit(Rect2(959,152,49,48),"close_roster")
	c.icon("close",Vector2(982,176),1.04)
	var status:=off_desk(l,i)
	var line:String=["有空聊两句吗？","你回来啦，今天过得怎么样？","老朋友，我给你留了咖啡！"][0 if n<25 else 1 if n<60 else 2]
	if l.work==3: line="辛苦啦，明天见！"
	elif Social.absent(l,i): line="今天请假啦，有事明天再聊吧！"
	elif status!="": line="我在开会，散会后再找我吧。" if status=="在开会" else "我正往回走，稍等一下吧。"
	elif Social.talked(l,i): line="刚才聊得真开心，明天再聊吧！"
	elif l.work>0 and not l.flags.has("lunch"): line="正想休息一下，要一起吃个饭吗？"
	c.box(Rect2(289,329,702,60),18,Color("f2e5d5"))
	c.text_at("“"+line+"”",Vector2(640,359),20)
	for idx in 3:
		var id:String=Social.CHOICES[idx]
		var r:=Rect2(288+239*idx,420,224,68)
		var title:String=[person[2],"打个招呼","一起吃饭"][idx]
		var info:String=["20 分钟   好感 +12","5 分钟   好感 +5","45 分钟   好感 +15"][idx]
		if Social.allowed(l,i,id) and status=="" and (idx!=2 or meal_seat<0):
			c.cta(r,title,id,str(idx+1),idx!=0,20)
		else:
			c.box(r,23,Color("eadfd1"),Color("d8c4ae"),2)
			c.text_at(title,r.get_center(),20,c.FAINT)
			if l.work==3: info="明天再约"
			elif status!="": info=status
			elif idx!=2: info="今天聊过了"
			elif l.flags.has("lunch"): info="吃过午饭了"
			elif meal_seat>=0: info="稍等一会儿"
			else: info="完成第一项工作后"
		c.text_at(info,Vector2(r.get_center().x,528),17,c.FAINT)
