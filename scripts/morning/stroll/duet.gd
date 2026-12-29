extends RefCounted
## Pose the two existing actors in a moving shoulder frame. Grip markers are
## inside the paws, so their centers must stay a pad's width apart.
const Pair = preload("res://scripts/morning/stroll/pair.gd")
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const PAD := .048
var distance := [0.,0.]
var pace := [0.,0.]
var glance_angle := [16.,16.]
var contact_error := 0.
var palm_span := 0.

func _reach(a:Actor,arm:String,grip:String,goal:Vector3,strength:float) -> float:
	var rig := a.bear.rig
	var i := rig.find_bone(arm)
	var start := a.bear.anchor(arm).origin
	var bind := a.bear.anchor(grip).origin-start
	var to := goal-start
	var axis := (rig.global_basis*rig.get_bone_global_pose(i).basis).inverse()
	var turn := Quaternion((axis*bind).normalized(),(axis*to).normalized())
	var base := rig.get_bone_pose_rotation(i)
	rig.set_bone_pose_rotation(i,base*Quaternion.IDENTITY.slerp(turn,strength))
	# Give the softer, shorter arm a little extra reach as the shoulders bob.
	var stretch := clampf(to.length()/bind.length(),.94,1.21)
	rig.set_bone_pose_scale(i,Vector3.ONE*lerpf(1.,stretch,strength))
	return a.bear.anchor(grip).origin.distance_to(goal)

func sync(p:Pair,actors:Array,shadows:Array,dt:float) -> void:
	var across := Vector3(cos(p.yaw),0,-sin(p.yaw))
	var front := Vector3(across.z*-1.,0,across.x)
	var seated := smoothstep(0.,1.,p.sit)
	var clasp := p.center+Vector3.UP*(.91+seated*.424+.025*sin(p.clock*3.2))+front*(.156+.072*seated)
	contact_error = 0.
	for i in 2:
		var a:Actor = actors[i]
		var sign_x := -1. if i==0 else 1.
		var inner := "L" if i==0 else "R"
		var outer := "R" if i==0 else "L"
		var foot := p.center+across*sign_x*p.gap()*.5
		var step := Vector2(foot.x-a.position.x,foot.z-a.position.z)
		if dt<=0.: step = Vector2.ZERO
		var along := step.dot(Vector2(front.x,front.z))
		var stride := step.length()*(1.-seated)
		distance[i] += stride*(-1. if along<-.001 else 1.)
		pace[i] = move_toward(pace[i],clampf(stride/maxf(.001,dt)/1.55,0.,1.),dt*7.)
		var phase:float = distance[i]*TAU/1.23+i*.36
		var swing:float = sin(phase)*pace[i]*(1.-seated)
		var bounce:float = absf(cos(phase))*.039*pace[i]*(1.-seated)
		var b := a.bear
		a.position = foot+Vector3.UP*(bounce+seated*(p.SEAT.y-p.FLOOR_Y-.206)+.16*sin(PI*p.sit))
		a.rotation.y = p.yaw
		shadows[i].position = foot+Vector3.UP*.007
		for arm in ["ArmL","ArmR"]:
			b.rig.set_bone_pose_scale(b.rig.find_bone(arm),Vector3.ONE)
		for leg in ["L","R"]:
			var leg_swing := swing if leg=="L" else -swing
			var kick := sin(p.clock*3.1+i*1.44)*seated*(1. if leg=="L" else -1.)
			b.bend_leg(leg,23.*leg_swing+93.*seated,15.*maxf(0.,-leg_swing)+37.*seated+7.*kick)
		var glance := .5+.5*sin(p.clock*1.65+i*.42)
		var look:float = 6.+(1.-pace[i])*9.+glance*8.+p.together*6.
		if p.photo: look = [2.,32.,4.][p.pose]
		elif p.line_time>0.: look = 32.
		glance_angle[i] = lerpf(glance_angle[i],look,1.-exp(-dt*6.) if dt>0. else 1.)
		b.rotate_joint("Spine",Vector3(2.*seated+1.1*sin(p.clock*2.6+i),0,1.65*swing))
		b.turn_joint("Head",-sign_x*glance_angle[i])
		var head := b.rig.find_bone("Head")
		var nod := 1.5*sin(p.clock*2.7+i)
		if p.line_time>0. and (i==0)==(p.line_time<2.): nod += 3.*sin(p.clock*9.)
		var basis := b.rig.get_bone_global_rest(head).basis.inverse()
		var tilt := sign_x*seated*p.together*(6. if i==0 else 2.)
		var roll := Quaternion((basis*Vector3.BACK).normalized(),deg_to_rad(tilt))
		b.rig.set_bone_pose_rotation(head,b.rig.get_bone_pose_rotation(head)*roll*Quaternion(Vector3.RIGHT,deg_to_rad(nod)))
		b.rotate_joint("Arm"+outer,Vector3(-sign_x*11.*swing-16.*seated,0,0))
		if p.photo and p.pose==2:
			_reach(a,"Arm"+outer,"Grip"+outer,a.position+across*sign_x*.93+front*.4+Vector3.UP*1.18,1.)
		b.rotate_joint("Arm"+inner,Vector3(sign_x*10.*swing-18.*seated,0,0))
		if p.reach>0.:
			var err := _reach(a,"Arm"+inner,"Grip"+inner,clasp+across*sign_x*PAD,p.together)
			contact_error = maxf(contact_error,err)
	palm_span = actors[0].bear.anchor("GripL").origin.distance_to(actors[1].bear.anchor("GripR").origin)
