extends RefCounted
## Arrival time determines the queue. Save only before or after the ride.
const RIDE := 2.45
const QUEUE := 4.4

static func seconds(l) -> float:
	return RIDE+(QUEUE if l.queue_minutes() else 0.0)

static func clock(c) -> String:
	var time:float=c.duration-c.timer
	var delay:int=c.life.queue_minutes()
	var t:=maxf(0.,time-(QUEUE if delay else 0.))
	var m:int=c.life.minutes+roundi(delay*clampf(time/QUEUE,0,1))+roundi(5*t/RIDE)
	m=mini(m,1439)
	return "%02d:%02d"%[m/60,m%60]

static func doors(c, amount:float) -> void:
	# The cabin and panels share a camera. Slide each panel behind its jamb.
	var open_slot:=Rect2(520,82,240,251)
	c.draw_texture_rect_region(c.tex("hq/opened"),open_slot,Rect2(open_slot.position*1.5,open_slot.size*1.5))
	if amount>=1.: return
	var offset:=118.0*amount
	for side in [-1,1]:
		var dest:=Rect2(522 if side<0 else 640+offset,83,118-offset,250)
		var src:=Rect2(dest.position-Vector2(side*offset,0),dest.size)
		c.draw_texture_rect_region(c.tex("hq/lobby"),dest,Rect2(src.position*1.5,src.size*1.5))

static func draw(c) -> void:
	c.draw_texture_rect(c.tex("hq/lobby"),c.SCREEN,false)
	var waiting:bool=c.life.queue_minutes()>0
	var running:bool=c.animation=="lift"
	var time:float=c.duration-c.timer if running else 0.
	var t:=time-(QUEUE if waiting else 0.)
	var floor_no:=1
	if t<0: floor_no=roundi(8-7*smoothstep(.05,1.44,time)+7*smoothstep(3.5,3.91,time)-7*smoothstep(3.91,4.4,time))
	elif running: floor_no=1+roundi(7*smoothstep(1.8,2.39,t))
	c.text_at("%02d"%floor_no,Vector2(640,65),14,Color("ffdf8a"),1,true)
	var open:=smoothstep(.04,.52,t)*(1.-smoothstep(1.28,1.78,t))
	if t<0: open=smoothstep(1.4,1.86,time)*(1.-smoothstep(3.12,3.52,time))
	if open>0: doors(c,open)
	c.text_at("楼  层  指  南",Vector2(993,96),16,Color("ffdc8e"))
	for i in 3:
		c.text_at(["08     联合办公区","03     员工食堂","01     接待大厅"][i],Vector2(910,127+34*i),17,c.CREAM,HORIZONTAL_ALIGNMENT_LEFT)
	c.disk(Vector2(808,202),6,Color("fff5ac") if running else c.GOLD,Color("9e6b49"),1.3)
	c.draw_arc(Vector2(808,202),11+2*sin(c.elapsed*5),0,TAU,24,Color("ffdc88"),2,true)
	if waiting:
		for i in 4:
			var u:=smoothstep(1.1+.29*i,2.26+.299*i,time)
			if u>=1: continue
			var p:=Vector2(800+91*i,442).lerp(Vector2(640,413),minf(u*1.66,1.))
			p=p.lerp(Vector2(641,320),smoothstep(.60,1.,u))
			var pose:="w%d_%d"%[i,1+int(c.elapsed*9+i*2)%5 if u>0 else 0]
			var opacity:=1.-smoothstep(.86,1.,u)
			c.shadow(p,63,17,.36*opacity)
			c.draw_texture_rect(c.tex("hq/people/"+pose),Rect2(p.x-98,p.y-174,196,196),false,Color(1,1,1,opacity))
	var initial:=Vector2(412,467) if waiting else Vector2(563,457)
	var approach:=smoothstep(-.92,.45,t) if waiting else smoothstep(0.,.49,t)
	var board:=smoothstep(.49,1.30,t)
	var hero:=initial.lerp(Vector2(641,403),approach).lerp(Vector2(640,320),board)
	var moving:=approach>0. and board<1.
	var bob:=absf(sin(c.elapsed*12))*-4. if moving else sin(c.elapsed*3)*1.7
	var mode:="bear/idle_blink" if c.blinking() else "bear/idle"
	if moving: mode="bear/back%d"%(int(c.elapsed*9)%4) if board>0 else "motion/stride/%02d"%(int(c.elapsed*12)%8)
	if board<1.:
		c.shadow(hero,114,29,.42)
		c.bear_frame(mode,hero+Vector2(0,bob),183.-20.*board,.9375,board<=0.,0.,Color(1,1,1,1.-smoothstep(.89,1.,board)))
	if not running and not c.paused:
		c.hit(Rect2(492,68,342,315),"lift")
		c.chip(Vector2(639,190),"lift","等下一趟" if waiting else "上 8 楼","clock",true)
	var info:="准时直达，按 E 乘梯" if not waiting else "早高峰，前面有 4 人  ·  预计多等 %d 分钟"%c.life.queue_minutes()
	if running:
		info="电梯到了，请上楼" if t>=0 else "早高峰排队中  ·  还要等 %d 分钟"%ceili(-t*c.life.queue_minutes()/QUEUE)
		if t>1.29: info="正在前往 8 楼  ·  "+c.life.job_name()
	c.box(Rect2(397,512,486,53),26,Color("193649ef"),Color("fff2cb90"),1,3)
	c.text_at(info,Vector2(640,538),20,c.CREAM)
