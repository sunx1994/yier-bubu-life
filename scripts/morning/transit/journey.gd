extends "res://scripts/morning/park/visit.gd"
const Street = preload("res://scripts/morning/transit/city.gd")
var town: Street
var t
var frames := 0
var lens := 1.
var grip := 0.
var steps := [0.,0.]
var last_foot := [Vector3.ZERO,Vector3.ZERO]

func build(c,trip) -> void:
	t = trip
	town = Street.new()
	town.font = c.face
	town.t = trip
	photo_kind = "metro" if t.rail else "bus"
	setup(c.life,town,town)
	refresh(0.)

func dissolve() -> float:
	var e:float = t.elapsed
	match t.phase:
		"approach": return 1.-smoothstep(.04,.61,e)
		"board": return smoothstep(3.99,4.4,e)
		"travel": return 1.-smoothstep(0.,.42,e)
		"exit": return 1.-smoothstep(0.,.39,e)
		"finish": return smoothstep(0.,.52,e)
	return 0.

func refresh(dt:float) -> void:
	age += dt
	frames += 1
	speech = maxf(0.,speech-dt)
	flash = maxf(0.,flash-dt)
	lens = lerpf(lens,1. if t.wide else 0.,1.-exp(-5.*dt))
	grip = move_toward(grip,1. if t.hold else 0.,dt*1.65)
	town.breeze(age)
	var e:float = t.elapsed
	if t.phase in ["travel","arrive"]:
		town.inside(t.progress(),age)
		var sway := .039*sin(3.3*age)*sin(PI*t.progress())
		for i in 2: _sit(i,sway)
		var focus := Vector3(0,2.48-.24*lens,0.)
		camera.look_at_from_position(focus+Vector3(-.87+sin(age*.85)*.32+sway,.23+1.24*lens,7.61+1.37*lens),focus)
		return
	var arriving:bool = t.phase in ["exit","finish"]
	var slide := 1.
	var distance := 0.
	if t.phase=="approach":
		distance = 24.*pow(1.-minf(1.,e/2.33),2.)
		slide = smoothstep(2.41,3.27,e)
	elif t.phase=="board": slide = 1.-smoothstep(3.34,4.12,e)
	elif t.phase=="exit": slide = smoothstep(0.,.88,e)
	town.outside(arriving,distance,slide)
	for i in 2: _walk(i,dt,arriving)
	var wide := lens
	if t.phase=="board": wide *= 1.-smoothstep(0.,2.43,e)*.69
	elif t.phase=="exit": wide *= .35+.65*smoothstep(0.,3.,e)
	var pan_in := 1.-smoothstep(.34,3.24,e) if t.phase=="approach" else 0.
	var focus := Vector3(1.54*wide+pan_in,2.13+.24*wide,1.29-.73*wide)
	var arm := Vector3(-2.17-6.71*wide-4.1*pan_in,1.46+1.44*wide,9.786+4.1*wide+1.3*pan_in)
	if arriving:
		arm.x = -arm.x*.56
		focus.y -= .79
		arm.z += 1.76
	camera.look_at_from_position(focus+arm,focus)

func _walk(i:int,dt:float,exiting:bool) -> void:
	var a := actors[i]
	var side := i*2.-1.
	var first:bool = i==t.lead
	var phase := 0.
	if t.phase=="board": phase = clampf((t.elapsed-.14-(0. if first else 1.19))/1.89,0.,1.)
	elif t.phase=="exit": phase = 1.-clampf((t.elapsed-.67-(1.19 if first else 0.))/1.89,0.,1.)
	var f := lerpf(phase,smoothstep(0.,1.,phase),.38)
	var apron := 1.-smoothstep(0.,.45,f)
	var z := lerpf(3.22,-2.59,f)
	# Fan out into the aisle after clearing the jamb, keeping hats apart.
	var aisle := smoothstep(.681,1.,f)
	var p := Vector3(side*(.127+1.17*apron+1.17*aisle),.244*(1.-smoothstep(-.31,.45,z)),z)
	var amount := smoothstep(.0,.12,phase)*(1.-smoothstep(.88,1.,phase))
	if dt>0. and phase>0. and phase<1.: steps[i] += p.distance_to(last_foot[i])
	last_foot[i] = p
	var stride:float = steps[i]*TAU/1.3
	contacts[i].position = p+Vector3.UP*.012
	a.position = p+Vector3.UP*(.041*absf(cos(stride))*amount)
	var facing := side*.27
	if exiting: facing = side*(.56*(1.-apron)*(1.-smoothstep(.31,.51,phase))-.64*aisle)
	else:
		var turn := smoothstep(0.,.319,t.elapsed-(0. if first else 1.12)) if t.phase=="board" else 0.
		facing = side*lerpf(.32,PI+.47*apron-.72*aisle,turn)
	a.rotation.y = facing
	a.set_walk_pose(stride,amount)
	for joint in ["ArmL","ArmR"]: a.bear.rig.set_bone_pose_scale(a.bear.rig.find_bone(joint),Vector3.ONE)
	a.bear.turn_joint("Head",-side*(1.-amount)*(26.+10.*sin(age*2.1+i)))
	for leg in ["L","R"]:
		var swing := sin(stride)*amount*(1. if leg=="L" else -1.)
		a.bear.bend_leg(leg,swing*26.,maxf(-swing,0.)*16.)

func _sit(i:int,sway:float) -> void:
	var a := actors[i]
	var b := a.bear
	var side := i*2.-1.
	var beat := age*2.45+.43*i
	var reach := smoothstep(0.,1.,grip)
	a.position = Vector3(side*(1.168-.101*reach),.57+.013*sin(beat),.094)
	a.rotation.y = 0.
	contacts[i].position = Vector3(a.position.x,.783,.124)
	b.rotate_joint("Spine",Vector3(1.+sin(beat),0.,sway*46.))
	b.turn_joint("Head",-side*(11.+11.*sin(1.65*age)+reach*12.))
	for leg in ["L","R"]:
		b.bend_leg(leg,92.+4.*sin(beat),35.+7.*cos(beat)*(1. if leg=="R" else -1.))
		var joint:String = "Arm"+leg
		b.rig.set_bone_pose_scale(b.rig.find_bone(joint),Vector3.ONE)
		b.rotate_joint(joint,Vector3(-21.+sin(beat)*2.,0.,0.))
	if reach>0.:
		var inner := "L" if i==0 else "R"
		hands._reach(a,"Arm"+inner,"Grip"+inner,Vector3(side*Duet.PAD,1.46+.027*sin(age*3.),.38),reach)
