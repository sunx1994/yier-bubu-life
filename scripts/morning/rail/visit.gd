extends "res://scripts/morning/transit/journey.gd"
## Reuse the commuter gait, grip markers and sliding-door paths with a dedicated set.
const World = preload("res://scripts/morning/rail/world.gd")
var world := World.new()
var beach
var lean := 0.
var promenade := 0.
var greeting := 0.
var reversed := false
const Eyelids = preload("res://scripts/morning/rail/eyelids.gd")
var lids:MeshInstance3D
var brown_eyes:Eyelids
var inn
var shop

func build(c,trip) -> void:
	t = trip
	world.font = c.face
	world.departure = t.start
	setup(c.life,world,world)
	brown_eyes = Eyelids.new(actors[1])
	lids = brown_eyes.lids
	refresh(0.)

func dissolve() -> float:
	var e:float = t.elapsed
	match t.phase:
		"hall": return 1.-smoothstep(.015,.56,e)
		"check": return smoothstep(3.01,3.4,e)
		"approach","exit","shore","beach","gifts": return 1.-smoothstep(0.,.48,e)
		"board": return smoothstep(3.99,4.4,e)
		"travel": return 1.-smoothstep(.0,.54,e)
		"return": return maxf(1.-smoothstep(0.,.46,e),smoothstep(3.98,4.6,e))
	return 0.

func refresh(dt:float) -> void:
	age += dt
	frames += 1
	flash = maxf(0.,flash-dt)
	speech = maxf(0.,speech-dt)
	world.set_scene(t,age)
	var sitting:bool = t.seated()
	if reversed!=(sitting and t.bubu_window):
		actors.reverse()
		reversed = not reversed
	if inn and inn.visible and t.phase!="hotel": inn.leave(self)
	if t.phase!="hotel": brown_eyes.close(sitting and lean>.63)
	for a in actors: a.visible = t.phase!="return"
	for s in contacts: s.visible = t.phase!="return"
	world.bag.visible = t.phase not in ["return","beach","hotel","gifts"]
	if (beach and beach.visible and t.phase!="beach") or (shop and shop.visible and t.phase!="gifts"):
		if beach: beach.visible = false
		if shop: shop.visible = false
		for actor in actors:
			var rig = actor.bear.rig
			for arm in ["ArmL","ArmR"]: rig.set_bone_pose_scale(rig.find_bone(arm),Vector3.ONE)
	if t.phase=="gifts":
		if not shop:
			shop = load("res://scripts/morning/gifts/visit.gd").new()
			world.add_child(shop)
			shop.setup(world.font)
		shop.visible = true
		shop.advance(self,dt)
	elif t.phase=="hotel":
		if not inn:
			inn = load("res://scripts/morning/hotel/visit.gd").new()
			world.add_child(inn)
			inn.setup(self)
		inn.advance(self,dt)
	elif t.phase=="beach":
		if not beach:
			beach = load("res://scripts/morning/beach/day.gd").new()
			world.add_child(beach)
			beach.setup()
		beach.visible = true
		world.sea.visible = false
		beach.advance(self,dt)
	elif sitting: _window(dt)
	elif world.hall.visible: _concourse()
	elif world.pier.visible: _harbor(dt)
	else: _platform(dt)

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

func _carry() -> void:
	var a := actors[0]
	var rolling := Vector3(-1.091,0,.03)
	if t.phase in ["board","exit"]:
		rolling = Vector3(-.83,0.,.74)
	elif t.phase=="check":
		rolling.z = .55
	elif t.phase=="shore": rolling.x = -1.16
	var p := a.position+rolling
	world.bag.position = Vector3(p.x,maxf(0.,p.y-.03),p.z)
	world.bag.scale = Vector3.ONE*.647
	hands._reach(a,"ArmR","GripR",world.bag.position+Vector3.UP*.97,.98)

func _concourse() -> void:
	var moving:bool = t.phase=="check"
	var f := smoothstep(.26,3.18,t.elapsed) if moving else 0.
	var stride := sin(f*PI)
	for i in 2:
		var s := i*2.-1.
		_foot(i,Vector3(s*1.54,0.,3.28-6.96*f),s*lerpf(.24,PI,smoothstep(.0,.55,t.elapsed) if moving else 0.),6.96*f,minf(1.,stride*3.))
		var stub:Node3D = world.hall.stubs[i]
		stub.visible = t.phase=="gate" or moving and f<.3
		if stub.visible:
			var arm := "L" if i==0 else "R"
			hands._reach(actors[i],"Arm"+arm,"Grip"+arm,actors[i].position+Vector3(-s*.71,1.31,.621),1.)
			stub.position = actors[i].bear.anchor("Grip"+arm).origin+Vector3(-s*.085,.109,.117)
			stub.rotation.z = -.238*s
			stub.scale = Vector3.ONE*clampf(1.-f*3.31,.01,1.)
	_carry()
	var intro := 1.-smoothstep(.0,3.4,age)
	_look(Vector3(-2.12+sin(age*.35)*.71,4.12+intro*1.37+.54*f,16.47+intro*4.42-f*8.59),Vector3(0.,2.34+.84*intro-.27*f,.79-f*3.38))

func _platform(dt:float) -> void:
	var e:float = t.elapsed
	var leaving:bool = t.phase=="exit"
	if t.phase=="return":
		_look(Vector3(-12.2+e,4.18,15.31),Vector3(-2.4-e*2.,2.59,0.))
		return
	for i in 2: _walk(i,dt,leaving)
	_carry()
	var long_view := 1.-smoothstep(1.52,4.63,e) if t.phase=="approach" else 0.
	var close := smoothstep(.0,2.93,e) if t.phase=="board" else 0.
	if leaving:
		_look(Vector3(3.12,4.14,12.19),Vector3(0.,1.654,1.16))
	else:
		var focus := Vector3(-1.98+1.98*close+2.43*long_view,2.41,.17)
		_look(focus+Vector3(-8.88+5.88*close-4.6*long_view,3.-1.62*close+1.43*long_view,15.1-5.48*close+3.21*long_view),focus)

func _window(dt:float) -> void:
	grip = move_toward(grip,1. if t.hold else 0.,dt*1.67)
	lean = move_toward(lean,1. if t.resting else 0.,dt*.95)
	lens = move_toward(lens,1. if t.wide else 0.,dt*.805)
	var view := 1.-smoothstep(0.,1.,lens)
	var sway := sin(age*3.5)*.046*sin(PI*t.progress())
	world.bag.position = Vector3(4.42,1.91,-.519)
	world.bag.scale = Vector3.ONE*.94
	for i in 2:
		_sit(i,sway)
		var a := actors[i]
		var side := i*2.-1.
		var b := a.bear
		var sleepy:bool = a.actor_id=="bubu"
		var head := b.rig.find_bone("Head")
		var axis := (b.rig.get_bone_global_rest(head).basis.inverse()*Vector3.BACK).normalized()
		var tilt := side*lean*(.262 if sleepy else .053)
		b.rig.set_bone_pose_rotation(head,b.rig.get_bone_pose_rotation(head)*Quaternion(axis,tilt))
		var ball:Node3D = world.coach.rice[i]
		var home := Vector3(.278*side,1.3,1.834)
		ball.position = home
		ball.scale = Vector3.ONE
		if t.snack>0.:
			var u:float = 4.2-t.snack-i*.51
			var up := smoothstep(.54,1.68,u)
			var bite := smoothstep(1.68,2.18,u)
			var reach := smoothstep(0.,.61,u)*(1.-smoothstep(2.02,3.03,u))
			var arm := "L" if i==0 else "R"
			var target := Vector3(side*(.519+.321*up),1.384+up*.774,1.063+.054*up)
			hands._reach(a,"Arm"+arm,"Grip"+arm,target,reach)
			var palm := b.anchor("Grip"+arm).origin
			ball.position = home.lerp(palm+Vector3((.12+.127*up)*side,.14+.186*up,.073+.098*up),smoothstep(.02,.74,u))
			ball.scale = Vector3.ONE*maxf(.004,1.-bite+smoothstep(3.17,3.61,u))
			if u>2.36: ball.position = home
		if view>0.: b.turn_joint("Head",-view*(48. if i==0 else 56.)-side*13.)
	var focus := Vector3(-.348,2.507-.244*lean,.31)
	var point := focus+Vector3(1.99+.51*sin(age*.31)+sway,1.53-.79*lean,9.23-2.38*lean)
	# Dolly sideways into the aisle before moving forward past seat A.
	var offset := smoothstep(.0,.72,view)
	var zoom := smoothstep(.35,1.,view)
	point.x = lerpf(point.x,-3.57,offset)
	point.y = lerpf(point.y,3.1,view)
	point.z = lerpf(point.z,1.049,zoom)
	_look(point,focus.lerp(Vector3(-3.49,2.78,-9.),view))

func _harbor(dt:float) -> void:
	var was := promenade
	promenade = move_toward(promenade,1. if t.pier else 0.,dt*.239)
	greeting = move_toward(greeting,1. if t.wave else 0.,dt*2.)
	var dx := 6.38*smoothstep(0.,1.,promenade)
	var amount := minf(1.,sin(promenade*PI)*3.76)
	for i in 2:
		var side := i*2.-1.
		var facing := signf(promenade-was)*PI*.5
		var p := Vector3(.42+dx+side*1.314,0.,.836+.177*side)
		_foot(i,p,lerpf(-side*.26,facing,amount),dx,amount)
		if greeting>0.:
			var arm := "L" if i==0 else "R"
			hands._reach(actors[i],"Arm"+arm,"Grip"+arm,p+Vector3(-side*(1.+.14*sin(age*7.)),1.408+.184*sin(age*6.),.507),greeting*(1.-amount))
	_carry()
	var focus := Vector3(dx,2.13,.39)
	_look(focus+Vector3(1.63-3.76*promenade,1.93-.36*promenade,11.59-1.14*promenade),focus)
