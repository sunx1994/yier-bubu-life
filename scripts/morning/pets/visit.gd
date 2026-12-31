extends "res://scripts/morning/park/visit.gd"
const Family = preload("res://scripts/morning/pets/family.gd")
const Pet = preload("res://scripts/morning/pets/pet.gd")
var room := preload("res://scripts/morning/pets/room.gd").new()
var parts := preload("res://scripts/morning/park/parts.gd").new()
var pet:Pet
var family:Family
var bowl := Node3D.new()
var ball := Node3D.new()
var kibble := Node3D.new()
var close := false
var lens := 0.
var pat := 0.
var cuddle := 0.
var ready_time := 0.

func build(c,model:Family) -> void:
	family = model
	setup(c.life,room,room)
	room.add_child(parts)
	parts.add_child(bowl)
	bowl.add_child(kibble)
	parts.cylinder(bowl,.05,.48,.09,"ee7754")
	parts.cylinder(bowl,.115,.54,.09,"ff9866")
	parts.cylinder(bowl,.157,.555,.04,"fff3cf")
	parts.cylinder(bowl,.18,.467,.01,"ad6145")
	for i in 19:
		var r := .043*sqrt(i)
		parts.round_part(kibble,Vector3(r*cos(i*2.4),.184+(.18-r)*.37,r*sin(i*2.4)),
			Vector3(.089,.058,.088),["e59e44","87432a","fbcd80"][i%3])
	parts.add_child(ball)
	parts.round_part(ball,Vector3.ZERO,Vector3.ONE*.29,"fa554c")
	parts.round_part(ball,Vector3.ZERO,Vector3(.303,.147,.302),"ffcc54")
	parts.round_part(ball,Vector3(0,0,.134),Vector3(.088,.086,.035),"fff3cb")
	camera.fov = 36.
	refresh(0.)

func _sit(i:int) -> void:
	var a := actors[i]
	var b := a.bear
	var side := i*2-1
	var beat := age*2.4+.8*i
	var stroke := pat if family.owner==i else 0.
	var lean := .16*stroke+.055*cuddle
	a.reset_joints()
	a.position = Vector3(side*(1.2-lean),-.205,-.12)
	a.rotation.y = -.31*side
	b.rotate_joint("Spine",Vector3(4.+1.4*sin(beat)+12.*lean,0.,side*lean*24.))
	b.turn_joint("Head",-side*(7.+4.*sin(beat*.6)))
	var h := b.rig.find_bone("Head")
	var nod := .14+.036*sin(beat)+.071*cuddle
	if family.action=="play": nod -= .14*sin(family.t*PI/.85)
	b.rig.set_bone_pose_rotation(h,b.rig.get_bone_pose_rotation(h)*Quaternion(Vector3.RIGHT,nod)*Quaternion(Vector3.BACK,side*(.05+lean*.39)))
	for leg in ["L","R"]:
		b.bend_leg(leg,94.,44.+sin(beat)*4.)
		b.rig.set_bone_pose_scale(b.rig.find_bone("Arm"+leg),Vector3.ONE)
		b.rotate_joint("Arm"+leg,Vector3(-27.,0.,0.))
	var limb := "L" if i==0 else "R"
	var goal := Vector3(side*.55,.64,.5)
	var amount := .23
	if stroke>0.:
		goal = pet.to_global(Vector3(side*.29,.77+.036*sin(age*9.),.24+.125*cos(age*7.)))
		amount = stroke
	elif ball.visible:
		goal = Vector3(side*.57,.86+.13*sin(family.t*TAU/.85),.44)
		amount = 1.
	elif bowl.visible or cuddle>0.:
		goal = Vector3(side*.35,.24,.65)
		amount = .88
	elif family.action=="hello":
		goal = Vector3(side*.55,.92+.12*cos(age*8.),.42)
		amount = sin(PI*minf(1.,family.t/1.65))
	hands._reach(a,"Arm"+limb,"Grip"+limb,goal,amount)
	contacts[i].position = Vector3(a.position.x,.007,.13)

func refresh(dt:float) -> void:
	age += dt
	flash = maxf(0.,flash-dt)
	if not pet or pet.cat!=(family.kind=="cat"):
		if pet: pet.free()
		pet = Pet.new()
		room.add_child(pet)
		pet.build(family.kind)
		photo_kind = "kitten" if pet.cat else "puppy"
		ready_time = age+.2
	var t := family.t
	var action := family.action
	var envelope := smoothstep(0.,.45,t)*(1.-smoothstep(2.29,2.8,t))
	pat = move_toward(pat,envelope if action=="pet" else 0.,dt*4.)
	cuddle = move_toward(cuddle,1. if action=="sleep" else 0.,dt*2.)
	var side := family.owner*2-1
	var size_now := Family.size_for(family.data)
	pet.scale = Vector3.ONE*size_now
	pet.position = Vector3(side*pat*.305,0,.53+.045*pat)
	pet.rotation.y = .14*sin(age*1.7) if action=="idle" else side*pat*.25
	pet.pose(action,age,t)
	bowl.visible = action=="eat"
	ball.visible = action=="play"
	if bowl.visible:
		bowl.position = Vector3(0.,0.,pet.position.z+.6*size_now)
		bowl.scale = Vector3.ONE*maxf(.01,smoothstep(0.,.27,t)*(1.-smoothstep(2.84,3.2,t)))
		kibble.scale.y = 1.-.5*smoothstep(.44,2.83,t)
	for i in 2: _sit(i)
	if ball.visible:
		var phase := fposmod(t/.85,2.)
		var u := 1.-absf(phase-1.)
		var left := actors[0].bear.anchor("GripL").origin
		var right := actors[1].bear.anchor("GripR").origin
		ball.position = left.lerp(right,u)+Vector3(0,.09+2.51*u*(1.-u),.12+.97*u*(1.-u))
		ball.rotation.z = -u*TAU
		pet.rotation.y = (u-.5)*.98
	lens = move_toward(lens,1. if close else 0.,dt*1.4)
	var zoom := smoothstep(0.,1.,lens)
	camera.look_at_from_position(Vector3(.12*sin(age*.39),2.7-1.08*zoom,7.52-.94*zoom),
		Vector3(0,1.01+.055*zoom,.35))
