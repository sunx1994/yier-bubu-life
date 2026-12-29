extends "res://scripts/morning/park/visit.gd"
const Meadow = preload("res://scripts/morning/meadow/field.gd")
const Props = preload("res://scripts/morning/meadow/props.gd")
const Bar = preload("res://scripts/morning/meadow/bar.gd")
const TYPES := ["kite","disc","picnic"]
const FLIGHT := 1.38
const CATCH_FROM := .61
var field := Meadow.new()
var props := Props.new()
var shade := RideStage.contact(Vector2(.99,.64))
var target_pan := 0.
var pan := 0.
var close := false
var lens := 0.
var wind := 0.
var reel := 0
var lift := 0.
var sway := 0.
var bob := 0.
var holder := 0
var pass_age := 0.
var thrower := 0
var flying := false
var progress := 0.
var caught := false
var dropped := false
var pickup := 0.
var rally := 0
var best := 0
var meal := ""
var bite := 0.
var giver := 1
var shared := 0
var drinks := 0
var camera_focus := Vector3.ZERO
var distance := 9.
var elevation := 2.

func build(l) -> void:
	setup(l,field,field)
	field.add_child(props)
	field.add_child(shade)
	props.rig_kite()
	props.rig_disc()
	props.rig_picnic()
	choose("kite")
	refresh(0.)

func choose(kind:String) -> void:
	photo_kind = kind
	props.kite.visible = kind=="kite"
	props.spool.visible = props.kite.visible
	for bow in props.bows: bow.visible = props.kite.visible
	for line_mesh in [props.thread,props.ribbon]:
		line_mesh.visible_instance_count = -1 if props.kite.visible else 0
	props.disc.visible = kind=="disc"
	props.picnic.visible = kind=="picnic"
	shade.visible = kind!="picnic"
	drag = false
	target_pan = 0.
	close = false
	pass_age = 0.
	flying = false
	dropped = false
	pickup = 0.
	progress = 0.
	rally = 0
	meal = ""
	bite = 0.
	match kind:
		"kite": say("布布    我托着风筝，你拉着线往前跑！" if reel==0 else "布布    风还在，我们再飞一圈吧。")
		"disc": say("布布    飞盘快到的时候，记得接住哦。")
		"picnic": say("布布    这颗最甜的草莓，留给你了。" if shared==0 else "一二    还有半篮子呢，慢慢吃。")

func key(code:Key) -> String:
	match code:
		KEY_1: return "meadow_kite"
		KEY_2: return "meadow_disc"
		KEY_3: return "meadow_picnic"
		KEY_E,KEY_SPACE,KEY_ENTER: return "meadow_action"
		KEY_H: return "meadow_pair"
		KEY_S: return "meadow_reel"
	return ""

func command(id:String) -> void:
	var kind := id.trim_prefix("meadow_")
	if kind in TYPES:
		if kind!=photo_kind: choose(kind)
		return
	if id=="meadow_view":
		close = not close
		return
	if id=="meadow_pair":
		if photo_kind=="picnic" and meal=="":
			meal = "cups"
			say("一二    碰个杯吧，敬今天的好风！")
		elif photo_kind=="kite" and pass_age==0.:
			if lift>.32:
				pass_age = .001
				say("布布    线轴给我，你歇一会儿。" if holder==0 else "一二    换我来，你看好风向。")
			else: say("一起把风筝放高一点再交接吧。")
		return
	if id=="meadow_reel" and photo_kind=="kite":
		reel = maxi(0,reel-1)
		say("慢慢收线，别让尾巴缠住了。")
		return
	if id!="meadow_action": return
	match photo_kind:
		"kite":
			reel = 1 if reel==3 else reel+1
			say(["","一二    跑起来，风来了！","布布    再多放一点线吧。","一二    看，飞得比风车还高了！"][reel])
		"disc": _throw_or_catch()
		"picnic":
			if meal=="":
				meal = "berry"
				say("布布    啊——张嘴！" if giver==1 else "一二    这回轮到我喂你啦。")

func _throw_or_catch() -> void:
	if dropped:
		dropped = false
		pickup = 1.
		progress = 0.
		say("捡到了！这次看准绿格再接。")
	elif not flying:
		pickup = 0.
		flying = true
		caught = false
		progress = 0.
		say("一二    布布，接着！" if thrower==0 else "布布    一二，接好喽！")
	elif not caught:
		if progress>=CATCH_FROM and progress<=1.:
			caught = true
			say("伸手，稳稳接住！")
		else: say("再等半拍，进绿格时再按一次。")

func refresh(dt:float) -> void:
	age += dt
	speech = maxf(0.,speech-dt)
	flash = maxf(0.,flash-dt)
	wind = field.wind(age)
	field.breeze(age)
	field.rotor.rotation.z -= dt*wind*1.8
	var blend := 1.-exp(-dt*5.)
	pan = lerpf(pan,clampf(target_pan,-.42,.42),blend)
	lens = lerpf(lens,1. if close else 0.,blend)
	match photo_kind:
		"kite": _kite(dt)
		"disc": _disc(dt)
		"picnic": _picnic(dt)
	camera.look_at_from_position(camera_focus+Vector3(sin(pan)*distance,elevation,cos(pan)*distance),camera_focus)

func _pose(i:int,pos:Vector3,yaw:float,glance:float,nod:float,step:=0.) -> void:
	var a := actors[i]
	a.reset_joints()
	for joint in ["ArmR","ArmL"]:
		a.bear.rig.set_bone_pose_scale(a.bear.rig.find_bone(joint),Vector3.ONE)
	a.position = pos
	a.rotation.y = yaw
	if step!=0.:
		var gait := lift*TAU*2.5+i*.51
		a.set_walk_pose(gait,step)
		a.position.y += .065*absf(sin(gait))*step
	a.bear.turn_joint("Head",glance)
	var h := a.bear.rig.find_bone("Head")
	var r := a.bear.rig.get_bone_pose_rotation(h)
	a.bear.rig.set_bone_pose_rotation(h,r*Quaternion(Vector3.RIGHT,nod+.022*sin(age*2.6+i)))
	contacts[i].position = Vector3(pos.x,pos.y+.013,pos.z)

func _paw(i:int,goal:Vector3,strength:=1.) -> Vector3:
	var arm := "L" if i==0 else "R"
	var a := actors[i]
	hands._reach(a,"Arm"+arm,"Grip"+arm,goal,strength)
	return a.bear.anchor("Grip"+arm).origin

func _kite(dt:float) -> void:
	var old := lift
	lift = move_toward(lift,[0.,.49,.75,1.][reel],dt*.34)
	var run := clampf(absf(lift-old)/maxf(.001,dt)*3.,0.,1.)
	# With little line out the bridle stays between the bears' paws.
	# Gusts deflect the kite more at the far end of the line.
	var n := maxi(1,ceili(dt*90.))
	for j in n:
		var h := dt/n
		var target := (1.3*sin(age*1.28)+.52*sin(age*2.62))*wind
		bob += ((target-sway)*8.-bob*2.5)*h
		sway += bob*h
	var x := -lift*.78
	var z := -1.18+lift*2.56
	var join := 0.
	if pass_age>0.:
		pass_age += dt
		join = smoothstep(0.,.5,pass_age)*(1.-smoothstep(.87,1.37,pass_age))
		if pass_age>=1.37:
			holder = 1-holder
			pass_age = 0.
	var palms:Array[Vector3] = []
	for i in 2:
		var side := i*2-1
		var spacing := lerpf(1.49,1.066,join)
		var pos := Vector3(x+side*spacing,.015,z)
		_pose(i,pos,-side*.17,-side*13.,-.016-lift*.31,run)
		var grip := Vector3(x+side*(spacing-.985),1.09+.16*lift,z+.39)
		var raising := 1.-smoothstep(.01,.23,lift)
		if i!=holder: grip.y += raising*.29
		palms.append(_paw(i,grip,1. if i==holder or pass_age>0. else .55+.45*raising))
	var mix := smoothstep(.5,.87,pass_age)
	var origin := palms[holder].lerp(palms[1-holder],mix)+Vector3(0,.035,.13)
	props.spool.position = origin
	var u := smoothstep(0.,.51,lift)
	var tip := Vector3(x+sway*lift,1.6+lift*(3.61+.46*wind),z+.52-3.2*lift)
	props.kite.position = tip
	props.kite.rotation = Vector3(-.09+.1*sin(age*2.),-.12*lift,.14*sin(age*2.7)+.2*bob*lift)
	props.kite.scale = Vector3.ONE*(.81+.49*u)
	props.fly(origin,.023+u*(.39-.31*wind),age)
	shade.position = Vector3(tip.x,.024,tip.z)
	camera_focus = Vector3(x,1.57+lift*1.48,z-1.14*lift)
	distance = 8.44+6.58*lift-.63*lens
	elevation = 1.68-.86*lift

func _disc(dt:float) -> void:
	pickup = move_toward(pickup,0.,dt*1.9)
	if flying:
		progress += dt/FLIGHT
		if progress>=1. and caught:
			flying = false
			progress = 0.
			thrower = 1-thrower
			rally += 1
			best = maxi(rally,best)
			say("接住啦！已经连续接到 %d 次。"%rally)
		elif progress>=1.28:
			flying = false
			dropped = true
			thrower = 1-thrower
			rally = 0
			progress = 0.
			say("掉进草丛啦，捡回来再玩一次吧。")
	# Wind up with the disc still in the paw. The arc starts on release.
	var pull := sin(PI*smoothstep(0.,.17,progress))
	var follow := sin(PI*smoothstep(.17,.53,progress))
	var palms:Array[Vector3] = []
	for i in 2:
		var side := i*2-1
		var jump := 0.
		if flying and caught and i!=thrower: jump = sin(PI*smoothstep(.64,1.,progress))*.176
		var pos := Vector3(side*3.05,.018,0)
		var throwing := i==thrower
		var turn := (.39*pull-.27*follow) if throwing else 0.
		var squat := (1. if dropped else pickup) if throwing else 0.
		_pose(i,pos,-side*(.71-turn),-side*(13.+18.*turn),-.08*sin(PI*progress)+.26*squat)
		actors[i].position.y += jump-.16*squat
		actors[i].bear.rotate_joint("Spine",Vector3(31.*squat+8.*follow,0,0))
		if squat>0.:
			for foot in ["L","R"]: actors[i].bear.bend_leg(foot,49.*squat,77.*squat)
		var reach := 1.-smoothstep(.45,.85,progress) if throwing else smoothstep(.34,.96,progress)
		var goal := Vector3(side*2.11,1.17+jump+.05*sin(age*4.),.46)
		if throwing:
			goal += Vector3(side*.74*pull,-.27*pull+.17*follow,.52*pull)
			goal.y = lerpf(goal.y,.15,squat)
		palms.append(_paw(i,goal,reach)+Vector3(-side*.22,.09,.083))
	var disc := props.disc
	var start := palms[thrower]
	var end := palms[1-thrower]
	disc.position = start
	if flying:
		var u := clampf((progress-.17)/.83,0.,1.)
		disc.position = start.lerp(end,u)+Vector3(0,4.*u*(1.-u)*1.34,.41*sin(u*PI))
		if progress>1.:
			disc.position.y = lerpf(end.y,.11,(progress-1.)/.28)
	elif dropped or pickup>0.:
		disc.position = start.lerp(Vector3((thrower*2-1)*1.91,.11,.55),1. if dropped else pickup)
	disc.rotation = Vector3(.17,.0,.16*sin(progress*TAU))
	disc.rotate_object_local(Vector3.UP,maxf(0.,progress-.17)*30.)
	shade.position = Vector3(disc.position.x,.023,disc.position.z)
	camera_focus = Vector3(0,1.53,0)
	distance = 9.41-1.23*lens
	elevation = 1.97

func _picnic(dt:float) -> void:
	if meal!="": bite = minf(1.,bite+dt/2.85)
	var cups := meal=="cups"
	var cheers := smoothstep(.03,.39,bite)*(1.-smoothstep(.56,.97,bite)) if cups else 0.
	var offer := smoothstep(0.,.41,bite)*(1.-smoothstep(.52,.93,bite)) if not cups else 0.
	var eat := smoothstep(.5,.72,bite)*(1.-smoothstep(.8,1.,bite)) if not cups else 0.
	var palms:Array[Vector3] = []
	for i in 2:
		var side := i*2-1
		var seat := Vector3(side*(1.29-.18*maxf(offer,cheers)),-.11,-.28)
		_pose(i,seat,-side*.32,-side*(14.+6.*sin(age*2.)),.086+.07*eat)
		var b := actors[i].bear
		for leg in ["L","R"]: b.bend_leg(leg,93.,41.+4.*sin(age*3.+i))
		contacts[i].position.y = .079
		var take := cheers if cups else offer
		var target := Vector3(side*.11,.87,.16).lerp(Vector3(side*.84,1.31,.61),eat if i!=giver else 0.)
		var palm := _paw(i,target,maxf(take,eat if i!=giver else 0.))
		palms.append(palm)
		var cup:Node3D = props.cups[i]
		var base := Vector3(side*1.79,.29,1.06)
		cup.position = base.lerp(Vector3(side*.19,1.03,.35),cheers)
		cup.rotation.z = side*cheers*.08
		var fruit:Node3D = props.berries[i]
		fruit.position = Vector3(side*.77,.62,1.44)
		fruit.scale = Vector3.ONE
	if meal=="berry":
		var berry:Node3D = props.berries[giver]
		var point := palms[giver].lerp(palms[1-giver],smoothstep(.4,.56,bite))+Vector3(0,.125,.175)
		berry.position = berry.position.lerp(point,smoothstep(.0,.23,bite))
		berry.scale = Vector3.ONE*maxf(.001,1.-smoothstep(.69,.79,bite))
	if bite>=1.:
		if cups:
			drinks += 1
			say("布布    干杯！下次带一壶柠檬茶吧。")
		else:
			shared += 1
			giver = 1-giver
			say("一二    好甜！换我挑一颗给你。" if giver==0 else "布布    你挑的这颗最好吃。")
		meal = ""
		bite = 0.
	camera_focus = Vector3(0,1.27,.41)
	distance = 7.65-.86*lens
	elevation = 2.36-.7*lens

func controls(c) -> void:
	Bar.draw(c,self)
