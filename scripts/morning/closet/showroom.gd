extends "res://scripts/morning/closet/studio.gd"
const Duet = preload("res://scripts/morning/stroll/duet.gd")
var hands := Duet.new()
var box:Node3D

func build(s) -> void:
	room.boutique = true
	super.build(s)
	box = room.parcel()
	box.visible = false

func dress(s) -> void:
	super.dress(s)
	camera.size = 5.01
	camera.position.y = 3.445

func refresh(s) -> void:
	for i in actors.size():
		var rig:Skeleton3D = actors[i].bear.rig
		for arm in ["ArmL","ArmR"]: rig.set_bone_pose_scale(rig.find_bone(arm),Vector3.ONE)
	super.refresh(s)
	if not box: return
	box.visible = s.phase=="present"
	if not box.visible:
		if s.pose==0 and absf(sin(s.angle*.5))<.04:
			var peer = actors[1-s.who]
			peer.bear.rotate_joint("Head",Vector3(-2.,(1. if s.who==1 else -1.)*10.,4.*sin(s.age*2.)))
		return
	var t:float = s.elapsed
	var sender := -1. if s.bill.payer==0 else 1.
	var gift:bool = s.bill.gift
	var pass_to := smoothstep(.43,1.66,t) if gift else 0.
	var reveal := smoothstep(.01,.4,t)*(1.-smoothstep(2.66,3.28,t))
	var x := sender*lerpf(.64,-.64,pass_to)
	box.scale = Vector3.ONE*maxf(.002,reveal)
	box.position = Vector3(x,.74+.11*sin(PI*pass_to)+.04*sin(t*4.),.67-.262*sin(PI*pass_to))
	box.rotation = Vector3(.08,sender*(pass_to-.5)*.52,.04*sin(t*5.))
	for i in 2:
		var a = actors[i]
		var side := -1. if i==0 else 1.
		var receiving:bool = s.who==i
		var reach := smoothstep(.54,1.12,t) if receiving and gift else 1.-smoothstep(1.06,1.69,t) if gift else float(receiving)
		var turn := smoothstep(0.,.52,t)*(1.-smoothstep(2.42,3.35,t))
		a.rotation.y = -side*(.117+.466*turn)
		a.bear.rotate_joint("Head",Vector3((14.+5.*sin(5.*t))*turn,0.,side*turn*6.))
		var inner := "L" if i==0 else "R"
		var target := box.position+Vector3(side*.327,-.05,.008)
		hands._reach(a,"Arm"+inner,"Grip"+inner,target,reach*reveal)
		if receiving:
			var thank := smoothstep(1.55,2.,t)*(1.-smoothstep(2.46,3.2,t))
			a.bear.rotate_joint("Arm"+("R" if i==0 else "L"),Vector3(-32.,-side*59.,0.)*thank)

