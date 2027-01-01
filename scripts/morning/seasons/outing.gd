extends "res://scripts/morning/park/visit.gd"
const Dates = preload("res://scripts/morning/seasons/calendar.gd")
const Grove = preload("res://scripts/morning/seasons/bank.gd")
const Model = preload("res://scripts/morning/ride/riverside.gd")
var field := Grove.new()
var items := []
var bench := Model.new()
var flying := Model.new()
var season := 0
var stage := 0
var choice := 1
var target := 0
var move := 0.
var elapsed := 0.
var close := false
var lens := 0.
var sparkle := -1.
var catches := [2,0,1]
var flower_colors := ["ff6273","ffbc29","b588ec"]

func build(l) -> void:
	photo_kind = "season"
	season = Dates.season(l.day)
	field.season = season
	field.festival = Dates.festive(l.day)
	setup(l,field,field)
	field.add_child(bench)
	bench.position.z = .88
	field.add_child(flying)
	if season==0:
		for i in 5:
			bench._part(1,Vector3(0,.18+i*.087,0),Vector3(.83-.056*i,.35,.76-.051*i),"fff1c5" if i==3 else "1ea399")
		for i in 3:
			for j in 3:
				var bloom := piece()
				var x := (i-1)*.39
				var y := 1.05+(.31 if i==1 else 0.)
				bloom._part(0,Vector3(x*.46,(y+.48)*.5,0),Vector3(.048,y-.34,.048),"4c8943",x)
				bloom._part(1,Vector3(x*.7,.81,0),Vector3(.39,.12,.12),"76af3a",x*1.3)
				for n in 8:
					var a := TAU*n/8
					bloom._part(1,Vector3(x+.197*cos(a),y+.197*sin(a),.05),Vector3(.233,.232,.133),flower_colors[j])
				bloom._part(1,Vector3(x,y,.17),Vector3.ONE*.235,"ffe187")
				bloom._batch()
	elif season==1:
		for i in 3:
			var x := (i-1)*.57
			bench._box(x,.48,0,.06,.91,.06,"88482d")
			for y in [.62,1.23]:
				bench._box(x,y,0,.42,.078,.4,"a1332c")
			bench._part(1,Vector3(x,.93,0),Vector3(.475,.58,.48),"a65336")
			var lit := piece()
			lit._part(1,Vector3(x,.93,0),Vector3(.52,.6,.52),"ffdf5c")
			lit._box(x,.93,.257,.084,.4,.02,"fffddf")
			lit._batch()
			glow(lit,Vector3(x,1.,.3))
		flying._part(1,Vector3.ZERO,Vector3.ONE*.19,"fff192")
		for s in [-1.,1.]: flying._part(1,Vector3(.1*s,.094,0),Vector3(.17,.083,.06),"fff9cd",-s*.7)
		glow(flying,Vector3.ZERO)
		flying._batch()
	elif season==2:
		for i in 5:
			bench._box(0,.12+.088*i,0,.76+.075*i,.095,.73,"c97639" if i%2 else "ed9d41")
		for x in [-.28,.28]: bench._box(x,.27,.38,.07,.48,.06,"ffdf84")
		for i in 3:
			var fruit := piece()
			apple(fruit,Vector3((i-1)*.257,.59+(.16 if i==1 else 0.),0))
			fruit._batch()
		apple(flying,Vector3.ZERO)
		flying._batch()
	else:
		var body := piece()
		body._part(1,Vector3(0,.458,0),Vector3(1.14,1.04,1.07),"f9fbff")
		for y in [.3,.56]: body._part(1,Vector3(0,y,.51),Vector3.ONE*.096,"74372e")
		body._batch()
		var head := piece()
		head._part(1,Vector3(0,1.29,0),Vector3(1.04,.94,.98),"fffaf6")
		for x in [-1.,1.]:
			head._part(1,Vector3(x*.35,1.64,0),Vector3.ONE*.305,"f9fcff")
			head._part(1,Vector3(x*.195,1.29,.451),Vector3.ONE*.089,"402d2b")
			head._part(1,Vector3(x*.29,1.2,.401),Vector3(.153,.082,.061),"fa9a88")
			head._part(0,Vector3(.62*x,.72,0),Vector3(.051,.53,.056),"925a41",.93*x)
		head._part(1,Vector3(0,1.212,.52),Vector3(.12,.1,.21),"ff8025")
		head._batch()
		for color in ["e53737","129887","ff9b18"]:
			var scarf := piece()
			scarf._part(1,Vector3(0,.918,0),Vector3(1.05,.198,1.04),color)
			scarf._part(0,Vector3(.23,.74,.48),Vector3(.166,.46,.09),color,-.25)
			scarf._part(0,Vector3(.27,.595,.534),Vector3(.17,.058,.025),"fff6cf",-.25)
			scarf._batch()
		bench._part(1,Vector3(0,.017,0),Vector3(1.63,.032,1.35),"c2ddeb")
		flying._part(1,Vector3.ZERO,Vector3.ONE,"ffffff")
		flying._batch()
	bench._batch()
	reset()
	refresh(0.)

func piece() -> Node3D:
	var node := Model.new()
	bench.add_child(node)
	node.visible = false
	items.append(node)
	return node

func glow(node:Node3D,p:Vector3) -> void:
	var lamp := OmniLight3D.new()
	node.add_child(lamp)
	lamp.position = p
	lamp.light_color = Color("ffb916")
	lamp.omni_range = 1.6
	lamp.light_energy = 1.4

func apple(node,p:Vector3) -> void:
	node._part(1,p,Vector3(.365,.356,.36),"ec341e")
	node._box(p.x,p.y+.2,p.z,.036,.153,.033,"723123")
	node._part(1,p+Vector3(.082,.234,0),Vector3(.194,.081,.091),"7bb334",-.39)

func reset() -> void:
	stage = 0
	target = 2
	choice = 1
	elapsed = 0.
	move = 0.
	sparkle = -1.
	line = ""
	speech = 0.
	for n in items: n.visible = false
	catches.shuffle()

func select(i:int) -> void:
	if stage==3 or move>0.: return
	choice = i
	if season==1:
		if i!=target:
			say("跟着萤火虫，点它停的那一盏。")
			return
		items[i].visible = true
	elif season==2: return
	move = .88

func advance(c) -> void:
	if season==0: items[3*stage+choice].visible = true
	if season==3: items[stage if stage<2 else 2+choice].visible = true
	stage += 1
	elapsed = 0.
	speech = 0.
	if stage==3:
		flying.visible = false
		sparkle = 0.
		var first := Dates.finish(c)
		say(["这束花，最中间那朵像你。","湖边的灯，全亮啦！","接住了！回去做苹果派吧。","一二，快看！我们有第三只熊啦。"][season])
		if first and field.festival: line += "  节日盖章啦！"
		c.play_cue("bell")
	else:
		if season==1:
			var unlit := []
			for i in 3:
				if not items[i].visible: unlit.append(i)
			target = unlit.pick_random()
		c.play_cue("pop")

func tick(c,dt:float) -> void:
	if stage<3:
		elapsed += dt
		if season==2 and elapsed>=2.55:
			if choice==catches[stage]: advance(c)
			else:
				say("差一点！看苹果在哪边，移动篮子。")
				elapsed = 0.
		if move>0.:
			move = maxf(0.,move-dt)
			if move==0.: advance(c)
	else: sparkle += dt
	refresh(dt)

func refresh(dt:float) -> void:
	age += dt
	flash = maxf(0.,flash-dt)
	speech = maxf(0.,speech-dt)
	field.wind(age,sparkle if field.festival else -1.)
	lens = lerpf(lens,float(close),minf(1.,dt*4.))
	var focus := Vector3(0,1.39,.18)
	camera.look_at_from_position(focus+Vector3(sin(age*.53)*.42,1.92-.55*lens,8.32-1.72*lens),focus)
	var reach := sin(PI*move/.88)
	flying.visible = stage<3 and season!=0
	if stage<3:
		if season==1:
			flying.position = Vector3((target-1)*.57,1.55+.091*sin(6.*age)-reach*.3,1.)
		if season==2:
			bench.position.x = move_toward(bench.position.x,(choice-1)*.65,dt*5.)
			flying.position = Vector3((catches[stage]-1)*.65,3.21-2.47*pow(elapsed/2.55,2),.9)
		if season==3:
			flying.visible = stage<2
			var u := 1.-move/.88 if move>0. else 0.
			flying.scale = Vector3.ONE*(.37+.64*u)
			flying.position = Vector3((1.-u)*(-.91 if stage==0 else .91),flying.scale.x*.48+(u*.82+sin(u*PI)*.56 if stage==1 else 0.),1.19-u*.31)
	else: bench.position.x = move_toward(bench.position.x,0.,dt*3.)
	for i in 2:
		var a := actors[i]
		var side := i*2-1
		var done := stage==3
		var cheer := maxf(0.,sin(sparkle*PI*2.))*maxf(0.,1.-sparkle) if done else 0.
		a.reset_joints()
		for joint in ["ArmR","ArmL"]:
			a.bear.rig.set_bone_pose_scale(a.bear.rig.find_bone(joint),Vector3.ONE)
		a.position = Vector3(side*(1.4-.13*reach),.02+.15*cheer,.05)
		a.rotation.y = -side*(.13 if done else .42+.1*reach)
		a.bear.turn_joint("Head",-side*(3. if done else 14.))
		a.bear.rotate_joint("Spine",Vector3(4.+2.*sin(age*2.5+i)+14.*reach,0,0))
		contacts[i].position = Vector3(a.position.x,.014,.08)
		var arm := "L" if i==0 else "R"
		var goal := Vector3(side*.51+bench.position.x,.85+.1*sin(age*3.)+.54*reach,.78)
		if done: goal = Vector3(side*.6,1.47+.19*sin(age*4.+i),.46)
		hands._reach(a,"Arm"+arm,"Grip"+arm,goal,.66+.34*reach)
