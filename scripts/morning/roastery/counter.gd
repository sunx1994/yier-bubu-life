extends "res://scripts/morning/park/visit.gd"
const Room = preload("res://scripts/morning/roastery/room.gd")
const Mug = preload("res://scripts/morning/roastery/cup.gd")
const Resident = preload("res://scripts/morning/neighbors/resident.gd")
const Parts = preload("res://scripts/morning/park/parts.gd")
const BASE := Vector3(-.49,.93,1.13)
const FINISH := Vector3(.34,.93,1.17)
var room := Room.new()
var cup := Mug.new()
var guests:Array[Resident] = []
var order
var focus := Vector3.ZERO
var props := Parts.new()
var ingredients := []
var joy := Node3D.new()
var lean := [0.,0.]

func build(c,s) -> void:
	order = s
	setup(c.life,room,room)
	room.signboard(c.face)
	photo_kind = "roastery"
	room.add_child(cup)
	cup.build()
	room.add_child(props)
	room.add_child(joy)
	for i in 3:
		var n := Resident.new()
		room.add_child(n)
		n.shadow = RideStage.contact(Vector2(1.35,.77))
		room.add_child(n.shadow)
		n.build(i,0)
		n.position = Vector3(6.1,0.,2.45)
		n.scale = Vector3.ONE*.81
		guests.append(n)
		_supplies(i)
	# Two sugar-pink lobes and a tapered bottom catch the light as the heart bobs.
	for x in [-.092,.092]:
		props.round_part(joy,Vector3(x,.062,0),Vector3(.256,.269,.13),"f65570")
	props.piece(joy,BoxMesh.new(),Vector3(0,-.035,0),Vector3(.254,.254,.091),"f65570").rotation.z = PI*.25
	refresh(0.)

func _supplies(i:int) -> void:
	var holder := Node3D.new()
	props.add_child(holder)
	ingredients.append(holder)
	holder.position = Vector3((i-1)*1.27,.93,1.13)
	if i==1:
		props.cylinder(holder,.265,.38,.53,"fff8eb")
		props.round_part(holder,Vector3.UP*.53,Vector3(.38,.22,.38),"fff8eb")
		props.cylinder(holder,.628,.222,.19,"fff8eb")
		props.cylinder(holder,.735,.25,.06,"5aa0bd")
		props.cylinder(holder,.264,.387,.26,"7cc3d4")
		props.round_part(holder,Vector3(0,.27,.196),Vector3(.124,.161,.026),"fff3d1")
		return
	props.cylinder(holder,.12,.773,.24,"bb693f")
	for j in 3: props.cylinder(holder,.04+j*.088,.789,.032,"eca45d")
	for j in (23 if i==0 else 8):
		var a := j*2.4
		var r := sqrt(j/(23. if i==0 else 8.))*.292
		var p := Vector3(sin(a)*r,.443-.56*r,cos(a)*r)
		if i==0:
			props.round_part(holder,p,Vector3(.143,.103,.212),"663527" if j%2 else "874932").rotation.y = a
		else:
			props.round_part(holder,p,Vector3(.237,.267,.237),"ee4251")
			props.round_part(holder,p+Vector3.UP*.126,Vector3(.155,.075,.145),"62904c")

func _staff(i:int,stage:String,dt_staff:float) -> void:
	var a := actors[i]
	var left:bool = (i==0)!=order.flipped
	var side := -1. if left else 1.
	var progress:float = 1.-order.swapping/1.4
	var crossing := sin(smoothstep(0.,1.,progress)*PI)
	var x := side*1.22*(smoothstep(0.,1.,progress)*2.-1.)
	var working:bool = stage in ["pass","milk","pour","art","serve","deliver"]
	var active:bool = stage in ["pour","pass"] if left else stage in ["pass","milk","art","serve","deliver"]
	lean[i] = move_toward(lean[i],1. if active else 0.,dt_staff*3.9)
	a.position = Vector3(x+side*.18*lean[i],.14*lean[i],-.26+.058*lean[i]-(2.23 if left else -.06)*crossing)
	a.rotation.y = side*crossing*1.42 - side*.1
	contacts[i].position = a.position+Vector3.UP*.009
	var b := a.bear
	a.reset_joints()
	for joint in ["ArmL","ArmR"]:
		b.rig.set_bone_pose_scale(b.rig.find_bone(joint),Vector3.ONE)
	a.set_walk_pose(age*13.+i*.93,crossing)
	var look := -side*5. if stage in ["group","receipt","close"] else (-side*14. if working or order.guest<0 else 22.)+sin(age*2.+i)*5.
	b.turn_joint("Head",look*(1.-crossing))
	b.rotate_joint("Spine",Vector3(1.8*sin(age*2.86+i)+(5. if working else 0.),0,1.91*sin(age*2.2+i)))
	if crossing>.001: return
	if active:
		var arm := "L" if left else "R"
		var p := Vector3(side*.66,1.24+.063*sin(age*5.),.64)
		if cup.pouring(): p = cup.handle()
		if stage=="pass": p.x = lerpf(p.x,clampf(cup.position.x,side*.69-.22,side*.69+.22),.83)
		hands._reach(a,"Arm"+arm,"Grip"+arm,p,1.)
		if cup.pouring(): cup.hold(b.anchor("Grip"+arm).origin)
	if stage=="deliver" and not left:
		hands._reach(a,"ArmL","GripL",Vector3(1.91,1.18,.645),1.)
	if stage in ["ready","arrive","thanks","receipt","group"]:
		var wave := sin(age*4.+i)
		b.rotate_joint("Arm"+("R" if left else "L"),Vector3(-65.,0.,side*(51.+wave*17.)))

func _customer(dt:float,stage:String) -> void:
	joy.hide()
	for i in 3:
		var n := guests[i]
		if stage=="group":
			n.visible = true
			n.shadow.show()
			n.scale = Vector3.ONE*.72
			var x := (i-1)*2.66
			var origin := -6. if i==0 else 6. if i==2 else 0.
			var start := Vector3(origin,0.,6.5 if i==1 else 2.58)
			if order.t<=dt: n.position = start
			var target := start.lerp(Vector3(x,0,2.58+sin(i*PI*.5)*.49),smoothstep(.0,1.38,order.t))
			n.animate(age,dt,target,-x*.08,1.,.5+.45*sin(age*3.+i),true)
			continue
		var chosen:bool = order.guest==i and stage not in ["close","receipt"]
		n.visible = chosen or absf(n.position.x)<5.95
		n.shadow.visible = n.visible
		if not n.visible: continue
		var at := Vector3(3.04 if chosen else 6.1*signf(n.position.x),0.,2.43)
		if not chosen and n.position.z>2.98: at = Vector3(0.,0.,7.6)
		var wave := 1. if stage=="arrive" or not chosen else 0.
		var tasting:bool = chosen and stage in ["deliver","thanks"]
		n.animate(age,dt,at,(-.85 if n.position.x<3.1 else -1.56) if chosen else 1.55,1.,wave,false)
		if tasting: n.arms[0].rotation.x = -1.49
		if chosen and stage=="thanks":
			joy.visible = true
			joy.position = n.position+Vector3(-.45,2.82+.076*sin(age*4.),.0)
			joy.scale = Vector3.ONE*smoothstep(0.,.29,order.t)
			n.face.rotation.z += sin(age*5.)*.11

func _drink(stage:String) -> void:
	cup.visible = stage in ["pour","pass","art","milk","serve","deliver","thanks"]
	for i in 3:
		ingredients[i].visible = stage=="stock" or (stage=="ready" and order.ledger.stock[i]>0)
	if not cup.visible: return
	var t:float = order.t
	var base := clampf((t-.13)*.83,0.,.86) if stage=="pour" else 1.
	var milk := smoothstep(0.,1.66,t) if stage=="milk" else 1. if stage in ["serve","deliver","thanks"] else 0.
	var move := smoothstep(.05,1.41,t) if stage=="pass" else 0. if stage=="pour" else 1.
	var hand := smoothstep(0.,1.55,t) if stage=="deliver" else 1. if stage=="thanks" else 0.
	cup.position = BASE.lerp(FINISH,move).lerp(Vector3(2.42,.884+.043*sin(age*4.),2.59),hand)
	cup.position.y += .084*sin(move*PI)+.25*sin(hand*PI)
	cup.scale = Vector3.ONE*(1.-.34*hand)
	cup.rotation.y = -.23*hand
	cup.display(order.guest,base,milk,order.style,age)

func refresh(dt:float) -> void:
	age += dt
	flash = maxf(0.,flash-dt)
	var stage:String = order.phase
	_drink(stage)
	for i in 2: _staff(i,stage,dt)
	_customer(dt,stage)
	var detail := stage in ["milk","serve"]
	var aim := Vector3(.32,1.54,.42)
	var eye := Vector3(.27,4.23,9.57)
	if stage in ["ready","receipt","close","stock"]:
		aim.x = 1.48 if stage!="ready" else 0.
		eye.x = aim.x
	elif stage=="group":
		aim = Vector3(0,1.49,1.3)
		eye = Vector3(0,4.25,10.98)
	elif stage in ["deliver","thanks"]:
		aim = Vector3(1.15,1.52,.65)
		eye = Vector3(.52,3.48,8.52)
	elif stage in ["pour","pass","art"]:
		aim = Vector3(.28,1.52,.5)
		eye = Vector3(.26,4.36,9.25)
	if detail:
		aim = FINISH+Vector3.UP*.46
		eye = FINISH+Vector3(.05,3.14,1.91)
	var f := 1. if dt==0. else 1.-exp(-dt*4.9)
	focus = focus.lerp(aim,f)
	camera.fov = 34.
	camera.look_at_from_position(camera.position.lerp(eye,f),focus)
