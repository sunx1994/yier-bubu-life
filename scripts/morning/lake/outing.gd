extends "res://scripts/morning/park/visit.gd"
const Cove = preload("res://scripts/morning/lake/cove.gd")
const Gear = preload("res://scripts/morning/lake/gear.gd")
const Bar = preload("res://scripts/morning/lake/bar.gd")
const TYPES := ["row","fish","feed","pose"]
const BITE := 2.5
const ESCAPE := 4.42
const STROKE := 1.42
var lake := Cove.new()
var gear := Gear.new()
var mode := ""
var pan := 0.
var target_pan := 0.
var close := false
var lens := 0.
var focus := Vector3.ZERO
var offset := Vector3.ZERO
var path := Vector2.ZERO
var velocity := Vector2.ZERO
var course := 0
var heading := 0.
var forward := 1
var stroke := 0.
var strokes := 0
var turn := 0
var cast := ""
var elapsed := 0.
var caught := 0
var spot := Vector3.ZERO
var feeding := false
var fed := 0
var dining := 0.
var toss := Vector3.ZERO
var pose := 0
var grip := 0.

func build(l) -> void:
	setup(l,lake,lake.boat)
	lake.add_child(gear)
	gear.hull(lake.boat)
	gear.tackle()
	gear.flock()
	photo_kind = "lake"
	for i in 2:
		contacts[i].position = Vector3((2*i-1)*1.09,.742,.01)
	for i in 3:
		gear.ducks[i].position = _roost(i)
	choose("row")
	refresh(0.)

func key(code:Key) -> String:
	match code:
		KEY_1: return "lake_row"
		KEY_2: return "lake_fish"
		KEY_3: return "lake_feed"
		KEY_4: return "lake_pose"
		KEY_A,KEY_LEFT: return "lake_left"
		KEY_D,KEY_RIGHT: return "lake_right"
		KEY_H: return "lake_pair"
		KEY_S,KEY_DOWN: return "lake_stop"
		KEY_E,KEY_ENTER,KEY_SPACE,KEY_UP: return "lake_photo" if mode=="pose" else "lake_action"
	return ""

func choose(kind:String) -> void:
	mode = kind
	if mode!="row": velocity = Vector2.ZERO
	target_pan = 0.
	drag = false
	close = false
	stroke = 0.
	elapsed = 0.
	cast = ""
	feeding = false
	for o in gear.oars: o.visible = mode=="row"
	for n in [gear.rod,gear.bobber]: n.visible = mode=="fish"
	gear.thread.visible_instance_count = -1 if mode=="fish" else 0
	gear.fish.visible = false
	for n in gear.crumbs: n.visible = false
	for n in gear.rings: n.visible = false
	match mode:
		"row": say("布布    一人一支桨，听我数拍子！")
		"fish": say("一二    嘘，等鱼漂沉下去再提竿。")
		"feed": say("布布    快看，小鸭带着一家子来了。")
		"pose": say("一二    靠过来，小鸭也要入镜啦。")

func command(id:String) -> void:
	var action := id.trim_prefix("lake_")
	if action in TYPES:
		if action!=mode: choose(action)
		return
	if action=="view":
		close = not close
		return
	if action=="pair":
		match mode:
			"row":
				forward *= -1
				say("换个方向，往码头划。" if forward<0 else "向灯塔出发！")
			"pose": pose = (pose+1)%3
			"fish","feed":
				if cast=="" and not feeding: turn = 1-turn
				else: say("先等这一轮结束再换手吧。")
		return
	if mode=="row":
		match action:
			"left": course = maxi(-2,course-1)
			"right": course = mini(2,course+1)
			"stop":
				velocity = Vector2.ZERO
				stroke = 0.
				course = 0
				say("让船停一会儿，听听水声。")
			"action":
				if stroke>0.: return
				stroke = .001
				strokes += 1
				say(["一二    一、二！","布布    好齐呀，再划一下！","一二    看，水里有我们的影子。"][(strokes-1)%3])
	elif action=="action":
		if mode=="fish": _pull()
		if mode=="feed" and not feeding:
			feeding = true
			elapsed = 0.
			dining = 0.
			toss = _paw(turn,true)
			spot = _origin()+Vector3((turn*2-1)*4.12,0,.89)
			say("布布    豌豆在这儿，慢慢吃。" if turn else "一二    给最小的那只也留一点。")

func _pull() -> void:
	if cast=="land": return
	if cast=="":
		cast = "wait"
		elapsed = 0.
		spot = _origin()+Vector3((turn*2-1)*3.73,0,1.55)
		say("布布    我来帮你盯着鱼漂。" if not turn else "一二    那边有个小水花！")
	elif elapsed<BITE:
		cast = ""
		say("提早了，再试一次吧。")
	else:
		cast = "land"
		elapsed = 0.
		caught += 1
		say("钓到啦！让它游回家吧。")

func _origin() -> Vector3:
	return Vector3(path.x,0,path.y)

func _move(dt:float) -> void:
	heading = move_toward(heading,course*.24 if mode=="row" else 0.,dt*1.1)
	if stroke>0.:
		var before := stroke
		stroke += dt
		# Integrate the immersed portion of a stroke, even on a slow frame.
		var impulse := smoothstep(.12,.77,stroke)-smoothstep(.12,.77,before)
		velocity += Vector2(sin(heading),-cos(heading)*forward)*impulse*2.31
		if stroke>=STROKE: stroke = 0.
	velocity *= exp(-dt*1.04)
	var next := path+velocity*dt
	path = next.clamp(Vector2(-1.,-9.),Vector2(3.5,.6))
	if path.x!=next.x: velocity.x = 0.
	if path.y!=next.y:
		velocity.y = 0.
		if mode=="row":
			forward = -1 if path.y<0. else 1
			say("到浮标了，咱们往回划吧。")
	var boat := lake.boat
	boat.position = _origin()+Vector3.UP*.045*sin(age*2.08)
	boat.rotation = Vector3(.019*sin(age*1.7)+.03*sin(stroke*TAU/STROKE),-heading*.64,.022*sin(age*1.45))
	lake.water.set_shader_parameter("hull",path)

func _paw(i:int,outer:bool) -> Vector3:
	return actors[i].bear.anchor("Grip"+("R" if (i==0)==outer else "L")).origin

func _reach(i:int,outer:bool,point:Vector3,amount:=1.) -> void:
	var arm := "R" if (i==0)==outer else "L"
	hands._reach(actors[i],"Arm"+arm,"Grip"+arm,lake.boat.to_global(point),amount)

func _sit(i:int) -> void:
	var a := actors[i]
	var b := a.bear
	var side := i*2-1
	var beat := age*2.5+i*.7
	var phase := TAU*stroke/STROKE
	var pull := sin(phase)*.14
	a.reset_joints()
	a.position = Vector3(side*(1.125-.08*grip),.53,.026)
	b.rotate_joint("Spine",Vector3(1.+sin(beat)+pull*43.,0,0))
	var gaze := -side*(10.+sin(beat*.58)*9.)
	if mode=="fish" or mode=="feed": gaze = (turn*2-1)*16.
	if mode=="pose": gaze = -side*(22. if pose==2 else 3.)+rad_to_deg(pan)*.65
	b.turn_joint("Head",gaze)
	var h := b.rig.find_bone("Head")
	var nod := .027*sin(beat)+(.14 if mode in ["fish","feed"] else 0.)
	b.rig.set_bone_pose_rotation(h,b.rig.get_bone_pose_rotation(h)*Quaternion(Vector3.RIGHT,nod)*Quaternion(Vector3.BACK,.078*side*grip))
	for leg in ["L","R"]:
		b.bend_leg(leg,93.,42.+sin(beat)*4.)
		b.rig.set_bone_pose_scale(b.rig.find_bone("Arm"+leg),Vector3.ONE)
		b.rotate_joint("Arm"+leg,Vector3(-27.,0.,0.))
	if grip>0.:
		_reach(i,false,Vector3(side*Duet.PAD,1.49+.026*sin(age*3.),.42),grip)
	if mode=="row":
		_reach(i,true,Vector3(side*1.83,1.37+pull,.48+.33*cos(phase)))
		var oar:Node3D = gear.oars[i]
		oar.position = lake.boat.to_local(_paw(i,true))
		var down := .38+.275*sin(phase)
		var axis := Vector3(side*(.77+.09*side*course),-down,-.11-.56*cos(phase))
		oar.quaternion = Quaternion(Vector3.UP,axis.normalized())
		var blade := oar.to_global(Vector3.UP*2.69)
		gear.ripple(3+i,blade,1.+.54*sin(phase) if stroke>0. and blade.y<.27 else 0.)
	elif mode=="fish" and i==turn:
		var swing := 1.-smoothstep(.0,.68,elapsed) if cast=="wait" else 0.
		if cast=="land": swing = sin(PI*minf(1.,elapsed/1.72))
		_reach(i,true,Vector3(side*1.95,1.32+.21*swing,.57))
	elif mode=="feed" and feeding and i==turn:
		_reach(i,true,Vector3(side*2.06,1.89,.46),1.-smoothstep(.32,1.11,elapsed))
	elif (mode=="pose" and pose==1) or (mode=="fish" and cast=="land"):
		_reach(i,true,Vector3(side*(2.23+.14*sin(age*8.+i)),1.75+.19*cos(age*8.+i),.68))

func _fishing() -> void:
	var side := turn*2-1
	var paw := _paw(turn,true)
	var direction := Vector3(side*.88,.43,.26)
	var end := paw+direction.normalized()*2.65-Vector3.UP*1.46
	var wave := 0.
	gear.fish.visible = false
	gear.bobber.visible = true
	if cast=="wait":
		if elapsed>=ESCAPE:
			cast = ""
			say("小鱼溜走了，换个地方试试？")
		else:
			var t := smoothstep(0.,.78,elapsed)
			direction.y += .58*sin(t*PI)-.32*t
			end = end.lerp(spot+Vector3.UP*(.068+.056*sin(age*6.)),t)+Vector3.UP*sin(t*PI)*.93
			if elapsed>=BITE:
				end.y = -.195+.069*sin(age*15.)
				speech = 0.
			if t==1.: wave = .43+fmod(elapsed*1.57,1.)+(.67 if elapsed>=BITE else 0.)
	elif cast=="land":
		var t := clampf(elapsed/1.83,0.,1.)
		var arc := sin(PI*t)
		direction.y += arc*.85
		end = spot+Vector3.UP*(arc*1.76+.04)
		gear.fish.visible = true
		gear.bobber.visible = false
		gear.fish.position = end+Vector3(-side*.19*arc,-.35+.18*arc,.23*arc)
		gear.fish.rotation = Vector3(t*2.95-1.48,-side*1.06+.22*sin(age*18.),.16)
		wave = 1.7-arc
		if t==1.:
			cast = ""
			gear.fish.visible = false
			turn = 1-turn
	gear.bobber.position = end
	gear.ripple(5,spot,wave)
	gear.cast_line(paw,direction,end,.13 if cast=="land" else .31)

func _roost(i:int) -> Vector3:
	var side := -1. if mode=="fish" and turn==1 else 1.
	if mode=="pose":
		return _origin()+[Vector3(-3.19,0,1.04),Vector3(3.28,0,.42),Vector3(2.73,0,1.53)][i]
	if mode=="feed":
		return _origin()+Vector3((turn*2-1)*(3.61+i*.61+.21*sin(i*2.8+age*.75)),0,-.46+.95*i+.45*sin(age+i))
	var row := mode=="row"
	return _origin()+Vector3(side*(3.16+i*1.09+.2*sin(age+i)),0,(-2.9 if row else -1.28)+i*.66+.28*cos(age*.84+i))

func _swim(d:Node3D,target:Vector3,i:int,dt:float) -> void:
	# Swim round the bow in separate lanes when changing sides, never through the hull.
	var origin := _origin()
	var p := d.position-origin
	var q := target-origin
	var a := atan2(p.x/3.22,p.z/2.38)
	var b := atan2(q.x/3.22,q.z/2.38)
	var speed := 3.34 if feeding else 2.44 if mode in ["pose","feed"] else 1.54
	var prev := d.position
	if absf(b-a)>.62:
		a = move_toward(a,b,speed*dt)
		var lane := (1.+.16*i)*minf(1.,absf(b-a))
		var arc := Vector3(sin(a)*3.22,0,cos(a)*2.38)
		p = p.move_toward(arc*maxf(1.,lane),dt*speed*4.1)
		d.position = origin+p
	else:
		d.position = d.position.move_toward(target,dt*3.1)
	var v := d.position-origin
	var radius := Vector2(v.x/3.22,v.z/2.38).length()
	if radius<1. and radius>0.: d.position = origin+Vector3(v.x,0,v.z)/radius
	var look := Vector3(-.35*v.x,0,1.)
	if feeding and d.position.distance_to(target)<.59: look = spot-d.position
	elif d.position.distance_to(target)>.31: look = d.position-prev
	d.rotation.y = lerp_angle(d.rotation.y,atan2(look.x,look.z),1.-exp(-dt*6.))
	d.position.y = .027*sin(age*3.6+i)

func _birds(dt:float) -> void:
	var positions := PackedVector3Array()
	var ready := true
	for i in 3:
		var d:Node3D = gear.ducks[i]
		var target := _roost(i)
		var dip := 0.
		if feeding:
			var angle := (i-1)*1.39
			var radial := Vector3((2*turn-1)*sin(angle),0,-cos(angle))
			target = spot+radial*1.04
			var t := clampf((elapsed-.12*i)/.85,0.,1.)
			dip = sin(clampf((dining-i*.17)*3.3,0.,PI))
			for j in 3:
				var pea:Node3D = gear.crumbs[i*3+j]
				pea.visible = t>0. and dining<.51+i*.17+j*.12
				var landing := spot+radial*.34+Vector3(.16*(j-1),.047,.16*sin(4.*j+i))
				pea.position = toss.lerp(landing,t)+Vector3.UP*(sin(t*PI)*(1.23+.12*j))
		_swim(d,target,i,dt)
		if d.position.distance_to(target)>.14: ready = false
		gear.necks[i].rotation.x = .051*sin(age*4.+i)+1.14*dip
		gear.necks[i].position.y = .346-.37*dip
		gear.ripple(i,d.position,1.13+.14*sin(age*3.+i)+dip*.33)
		positions.append(Vector3(d.position.x,d.position.z,1.))
	lake.water.set_shader_parameter("flock",positions)
	if feeding and elapsed>1.14 and ready:
		dining += dt
		if dining>1.33:
			feeding = false
			fed += 1
			turn = 1-turn
			say("最后一颗也吃完啦！")

func refresh(dt:float) -> void:
	age += dt
	elapsed += dt
	speech = maxf(0.,speech-dt)
	flash = maxf(0.,flash-dt)
	lake.breeze(age)
	_move(dt)
	grip = move_toward(grip,1. if mode=="pose" else 0.,dt*2.)
	for i in 2: _sit(i)
	if mode=="fish": _fishing()
	_birds(dt)
	var blend := 1.-exp(-dt*4.)
	pan = lerpf(pan,clampf(target_pan,-.46,.46),blend)
	lens = lerpf(lens,1. if close else 0.,blend)
	var range_z:float = {"row":10.35,"fish":9.86,"feed":10.1,"pose":8.86}[mode]-lens*1.05
	var rise:float = {"row":3.65,"fish":3.85,"feed":3.84,"pose":2.43}[mode]-.54*lens
	var x := (2*turn-1)*(1.03 if mode=="feed" else .19 if mode=="fish" else 0.)
	var aim := Vector3(x,1.29 if mode in ["feed","pose"] else 1.42,.36)
	focus = focus.lerp(aim,1. if dt==0. else blend)
	offset = offset.lerp(Vector3(sin(pan)*range_z,rise,cos(pan)*range_z),1. if dt==0. else blend)
	camera.look_at_from_position(_origin()+focus+offset,_origin()+focus)

func controls(c) -> void:
	Bar.draw(c,self)
