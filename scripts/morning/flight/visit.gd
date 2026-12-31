extends "res://scripts/morning/transit/journey.gd"
const World = preload("res://scripts/morning/flight/world.gd")
const Eyelids = preload("res://scripts/morning/rail/eyelids.gd")
var world := World.new()
var brown_eyes:Eyelids
var reversed := false
var lean := 0.
var wave := 0.
var gaze := 0.

func build(c,trip) -> void:
	t = trip
	world.lettering = c.face
	setup(c.life,world,world)
	camera.far = 480.
	brown_eyes = Eyelids.new(actors[1])
	refresh(0.)

func dissolve() -> float:
	var p:String = t.phase
	var fade := 0.
	if p in ["hall","scan","gate","seat","takeoff","cruise","land","exit","island","return"] or (p=="board" and t.inbound):
		fade = 1.-smoothstep(0.,.39,t.age)
	if p in ["scan","board","belt","takeoff","land","exit","return"]:
		fade = maxf(fade,1.-smoothstep(0.,.36,t.SPAN[p]-t.age))
	return fade

func refresh(dt:float) -> void:
	age += dt
	frames += 1
	flash = maxf(0.,flash-dt)
	speech = maxf(0.,speech-dt)
	world.scene(t,age)
	var seated := world.cabin.visible
	if reversed!=(seated and t.brown_window):
		actors.reverse()
		reversed = not reversed
	var present := seated or world.hall.visible or world.stairs.visible or world.palm.visible
	for i in 2:
		actors[i].visible = present
		contacts[i].visible = present
	if not seated:
		lens = 0.
		gaze = 0.
		lean = 0.
		grip = 0.
		brown_eyes.close(false)
	if seated: _seats(dt)
	elif world.hall.visible: _lobby()
	elif world.stairs.visible: _gate()
	elif world.palm.visible: _arrived(dt)
	else: _flight()

func _look(from:Vector3,focus:Vector3) -> void:
	camera.look_at_from_position(from,focus)

func _foot(i:int,p:Vector3,angle:float,distance:float,speed:float) -> void:
	var a := actors[i]
	var stride := distance*TAU/1.32
	a.position = p+Vector3.UP*(.038*absf(cos(stride))*speed)
	a.rotation.y = angle
	a.set_walk_pose(stride,speed)
	contacts[i].position = p+Vector3.UP*.01
	var b = a.bear
	b.turn_joint("Head",(1.-2*i)*(14.+7.*sin(1.6*age+i))*(1.-speed))
	for leg in ["L","R"]:
		var swing:float = sin(stride)*speed*(1. if leg=="L" else -1.)
		b.bend_leg(leg,26.*swing,16.*maxf(-swing,0.))

func _case() -> void:
	var a := actors[0]
	world.bag.scale = Vector3.ONE*.67
	world.bag.rotation = Vector3.ZERO
	world.bag.position = Vector3(a.position.x-1.13,0.,a.position.z+.18)
	hands._reach(a,"ArmR","GripR",world.bag.position+Vector3.UP*1.005,.98)

func _show_pass(i:int) -> void:
	var a := actors[i]
	var side := 2.*i-1.
	var arm := "L" if i==0 else "R"
	hands._reach(a,"Arm"+arm,"Grip"+arm,a.position+Vector3(-side*.69,1.234+.06*sin(age*3.),.81),.94)
	var ticket := world.stubs[i]
	ticket.position = a.bear.anchor("Grip"+arm).origin+Vector3(0,.013,.12)
	ticket.rotation = Vector3(-.15,0.,side*.2)

func _lobby() -> void:
	var p:float = t.progress()
	if t.phase=="scan":
		world.hall.inspect(p)
		for i in 2:
			var k := smoothstep(0.,1.,(p-.29*i)/.71)
			var spread := 1.-smoothstep(.0,.32,k)+smoothstep(.68,1.,k)
			var at := Vector3(14.+spread*(2.*i-1.)*1.38,0.,4.35-8.7*k)
			_foot(i,at,PI,k*8.7,minf(1.,sin(k*PI)*4.))
		world.bag.position = Vector3(17.,1.11,3.03-6.06*smoothstep(0.,1.,p))
		world.bag.rotation.x = -PI/2.
		_look(Vector3(9.7+1.8*p,4.4,12.8),Vector3(14.95,2.,0.))
		return
	world.hall.tag(p if t.phase=="tag" else 0.)
	for i in 2:
		_foot(i,Vector3((i*2.-1.)*1.36,0.,1.85),.27-.54*i,0.,0.)
		if world.stubs[i].visible: _show_pass(i)
	_case()
	if t.phase=="tag":
		_look(Vector3(4.32,3.27,7.85-p),Vector3(2.67,2.12,.17))
	else:
		var d := smoothstep(0.,4.,t.age) if t.phase=="hall" else 1.
		_look(Vector3(3.2-d,4.75,15.1-2.*d),Vector3(-.5,2.52,0.))

func _gate() -> void:
	var leaving:bool = t.phase=="exit"
	var p:float = 0. if t.phase=="gate" else t.progress()
	for i in 2:
		var turn := 1-i if leaving else i
		var k := clampf((p-.234*turn)/.738,0.,1.)
		if leaving: k = 1.-k
		var z := 15.86-14.28*k
		var spread := 1.-smoothstep(.0,.19,k)
		var x := -12.6+(2.*i-1.)*1.33*spread
		var y := clampf((13.99-z)*.3875,0.,3.255)
		var rot := (.3-.6*i)*spread
		if not leaving: rot = lerpf(rot,PI,smoothstep(.0,.105,k))
		var speed := minf(1.,sin(k*PI)*8.)
		_foot(i,Vector3(x,y,z),rot,k*(14.28 if not leaving else -14.28),speed)
		actors[i].visible = z>2.05
		contacts[i].visible = z>3.32
		if world.stubs[i].visible: _show_pass(i)
	var u := smoothstep(0.,1.,p if not leaving else 1.-p)
	_look(Vector3(-18.4-5.3*u,5.6+1.74*u,30.2-15.*u),Vector3(-11.4-1.1*u,2.26+2.16*u,11.1-5.3*u))

func _seats(dt:float) -> void:
	grip = move_toward(grip,1. if t.holding else 0.,dt*1.65)
	lean = move_toward(lean,1. if t.leaning else 0.,dt*1.11)
	lens = move_toward(lens,1. if t.window else 0.,dt*.84)
	brown_eyes.close(lean>.78)
	gaze = move_toward(gaze,1. if t.spotted else 0.,dt*.88)
	var view := smoothstep(0.,1.,lens)
	var near := smoothstep(0.,1.,gaze)*view
	var sway := .022*sin(2.1*age)
	var buckle:float = smoothstep(.08,.76,t.progress()) if t.phase=="belt" else float(t.phase=="cruise")
	for i in 2:
		_sit(i,sway)
		var a := actors[i]
		var side := i*2.-1.
		var b := a.bear
		if view>0.: b.turn_joint("Head",lerpf(-side*14.,-47.,view))
		var head := b.rig.find_bone("Head")
		var axis := (b.rig.get_bone_global_rest(head).basis.inverse()*Vector3.BACK).normalized()
		var tilt := side*lean*(.252 if a.actor_id=="bubu" else .057)
		b.rig.set_bone_pose_rotation(head,b.rig.get_bone_pose_rotation(head)*Quaternion(axis,tilt))
		var belt := world.belts[i]
		belt.visible = buckle>0.
		belt.scale.x = maxf(.001,buckle)
		belt.position = Vector3(a.position.x,1.18,.726)
	var eye := Vector3(3.38+sway,3.32,8.23).lerp(Vector3(-1.42,3.,1.82),view)
	var target := Vector3(-.32,2.13,0.).lerp(Vector3(-3.05,2.69,1.55),view)
	eye = eye.lerp(Vector3(-2.67,3.08,.84),near)
	_look(eye,target.lerp(eye+(world.cay.position-eye).normalized()*2.,near))

func _flight() -> void:
	var e:float = t.age
	var p:float = t.progress()
	var x:float
	var h:float
	var pitch:float
	var gear:float
	var offset:Vector3
	if t.phase=="takeoff":
		# Integrate the ground roll, then climb at constant horizontal speed.
		x = 86.-(2.*e*e if e<6. else 72.+24.*(e-6.))
		var up := maxf(0.,e-6.)
		h = 4.7*(up*up*.25 if up<2. else up-1.)
		pitch = -.195*smoothstep(5.,7.8,e)
		gear = 1.-smoothstep(7.4,9.6,e)
		offset = Vector3(-16.+30.*smoothstep(0.,1.,p),6.8-3.3*p,23.+2.*sin(PI*p))
	elif t.phase=="land":
		var left := maxf(0.,6.-e)
		x = 25.+24.*left if e<6. else -47.+2.*(12.-e)*(12.-e)
		h = 4.2*(left*left*.25 if left<2. else left-1.)
		pitch = -.102*smoothstep(3.4,5.98,e)*(1.-smoothstep(6.,7.45,e))
		gear = smoothstep(0.,1.91,e)
		offset = Vector3(10.-27.*p,7.+4.*cos(PI*p),24.)
	else:
		x = 70.-147.*p
		h = 43.+sin(e)
		pitch = -.03
		gear = 0.
		offset = Vector3(-16.+18.*p,8.-6.*p,24.)
	world.plane.position = Vector3(x,h-1.58*pitch,0.)
	world.plane.rotation.z = pitch
	world.plane.fly(age,gear)
	world.shade.position.x = x
	world.shade.visible = h<11.
	world.shade.scale = Vector3.ONE*maxf(.01,1.-h/11.)
	var focus := Vector3(x,h+2.26,0.)
	_look(focus+offset,focus)

func _arrived(dt:float) -> void:
	wave = move_toward(wave,1. if t.waved else 0.,dt*2.)
	for i in 2:
		var side := i*2.-1.
		var p := Vector3(side*1.296,0.,0.)
		_foot(i,p,-side*.21,0.,0.)
		if wave>0.:
			var arm := "L" if i==0 else "R"
			hands._reach(actors[i],"Arm"+arm,"Grip"+arm,p+Vector3(-side*(1.+.17*sin(age*7.)),1.477+.164*sin(age*6.),.507),wave)
	_case()
	_look(Vector3(.96,3.65,10.3),Vector3(0.,2.18,0.))
