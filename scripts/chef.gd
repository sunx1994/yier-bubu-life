extends RefCounted
## The stove is a single render per pose, including the utensils, paws and pan.
## PASS is relative to the kitchen floor anchor. The waiter takes over at t=1.
const PASS := Vector2(74,-57)
const CELL := Vector2(448,400)
const PAN := Vector2(19,-60)
const TOQUE := Vector2(112,176)
const IDLE := [0,0,1,1,1,2,2,3,2,1,0,0]
const FINISH := [28,29,30,31,28]

static func dish(c,p:Vector2,slot:int,size:float) -> void:
	if size<=0.: return
	# 192px cell, nominal bowl width 152px. The center follows the plate,
	# not the projecting tips of the chopsticks.
	var side:=size*192./152.
	var box:=Rect2(p-Vector2(side,side)*.5,Vector2(side,side))
	c.draw_texture_rect_region(c.tex("diner/dishes"),box,Rect2(clampi(slot,0,2)*192,0,192,192))

static func _pose(slot:int,t:float,clock:float) -> int:
	if t<0.: return IDLE[int(clock*3.8)%IDLE.size()]
	if t<.03: return 0
	if t<.28: return 4+mini(5,int(6.*(t-.03)/.25))
	if t<.36: return 10 if t<.32 else 11
	if t<.76:
		# Keep noodles in the broth, flip the curry vegetables, mix greens cold.
		var phase:=(t-.36)/.4
		if slot==1: return 12+mini(11,int(phase*12.))
		return 12+int(phase*(12. if slot==0 else 18.))%6
	if t<.905: return 24+mini(3,int((t-.76)*4./.145))
	if t>=1.: return 28
	return FINISH[mini(4,int((t-.905)*5./.095))]

static func _steam(c,p:Vector2,clock:float,power:float) -> void:
	for k in 3:
		var phase:=fposmod(.95*clock+k*.34,1.)
		var path:=PackedVector2Array()
		for i in 9:
			var z:=phase*22.+i*1.18
			path.append(p+Vector2(7.*(k-1)+1.65*sin(.29*z-4.*clock+k),-z))
		c.draw_polyline(path,Color(1.,.986,.87,power*(1.-phase)),1.8,true)

static func _simmer(c,p:Vector2,clock:float,t:float,slot:int) -> void:
	# Heat indicator and flickering highlights under the pan.
	c.draw_circle(p+Vector2(-12,23),1.95,Color("ff912e"))
	if slot==1 and t>.56:
		for i in 6:
			var at:=p+Vector2(11.*cos(i*PI/5),10.+sin(i*PI/5)*6.)
			var h:=4.+2.*sin(clock*21.+i)
			c.stroke([at,at+Vector2(1,-h)],Color("f56729"),3.3)
			c.draw_circle(at,1.24,Color("ffc754"))
	if slot==0:
		# Curled strands follow the spoon around the pot.
		for k in 3:
			var path:=PackedVector2Array()
			for i in 15:
				var a:=.25*i+clock*4.3+TAU*k/3
				var r:=10.+2.6*cos(3.*a-clock*7.5+k)
				path.append(p+Vector2(r*cos(a),r*.59*sin(a)))
			c.draw_polyline(path,Color("ffdb80"),1.48,true)
	_steam(c,p-Vector2(0,4),clock,.87)

static func kitchen(c,center:Vector2,slot:int,t:float,clock:float) -> void:
	var frame:=_pose(slot,t,clock)
	var uv:=Rect2(Vector2(frame%8,frame/8)*CELL,CELL)
	c.shadow(center+Vector2(-3,-4),231.,61.,.5)
	c.shadow(center+Vector2(0,1),203.,35.,.44)
	c.draw_texture_rect_region(c.tex("diner/kitchen"),Rect2(center-TOQUE,CELL*.5),uv)
	if t>=.36 and t<.76 and slot!=2:
		_simmer(c,center+PAN,clock,t,slot)
	if t>=.8:
		var u:=smoothstep(.8,.914,t)
		var p:=center+PASS+Vector2(-30.*(1.-u),-11.*sin(PI*u))
		c.shadow(p+Vector2(0,13),52.*u,15.*u,.4)
		dish(c,p,slot,42.*smoothstep(.8,.86,t))
		if slot!=2: _steam(c,p-Vector2(0,9),clock,.67*u)
