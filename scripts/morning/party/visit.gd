extends "res://scripts/morning/park/visit.gd"
const Room = preload("res://scripts/morning/party/room.gd")
const Resident = preload("res://scripts/morning/neighbors/resident.gd")
var room := Room.new()
var p
var visitors := []
var presents := []
var bites := []
var confetti := []
var near_view := false

func build(c,event) -> void:
	p = event
	room.party = p
	setup(c.life,room,room)
	photo_kind = "party"
	for i in p.group:
		var guest := Resident.new()
		room.add_child(guest)
		guest.shadow = RideStage.contact(Vector2(1.3,.7))
		room.add_child(guest.shadow)
		guest.build(i,0)
		guest.scale = Vector3.ONE*.87
		guest.position = Vector3(4.,0.,-3.4)
		visitors.append(guest)
		if p.celebrating() and i==p.recipient:
			var hat := CylinderMesh.new()
			hat.top_radius = .015
			hat.bottom_radius = .29
			hat.height = .59
			guest.piece(guest.face,hat,Vector3(0,1.034,-.04),Vector3.ONE,"ef4853")
			guest.bead(guest.face,Vector3(0,1.36,-.04),.19,"ffca44")
	# Resident creates its rig only in build(). Use an existing guest for props.
	for i in 3:
		var token := Node3D.new()
		room.add_child(token)
		var maker = visitors[0]
		var prev:int = maker.species
		maker.species = i
		maker.token(token,0)
		maker.species = prev
		presents.append(token)
	for i in 2:
		var bite := room.surface(SphereMesh.new(),Vector3.ZERO,"f0953f" if i==0 else "eb5542")
		bite.scale = Vector3(.18,.154,.17)
		bites.append(bite)
	for i in 76:
		var ribbon := room.surface(BoxMesh.new(),Vector3.ZERO,["f3685f","ffbe27","5ac998","d183dd"][i%4])
		ribbon.scale = Vector3(.06,.126,.018)
		confetti.append(ribbon)
	camera.fov = 33.
	refresh(0.)

func refresh(dt:float) -> void:
	age += dt
	flash = maxf(0.,flash-dt)
	var at_table:bool = p.stage=="dinner"
	var bye:bool = p.stage=="farewell"
	var toast:bool = p.stage in ["toast","candles"]
	var arrival:bool = p.stage=="welcome"
	var handover:bool = p.stage in ["gift","offer"]
	var u := smoothstep(.0,.83,p.age) if p.stage=="offer" else 0.
	var goal := Vector3.ZERO
	for j in visitors.size():
		var g = visitors[j]
		var x:float = room.seat_x[j]
		var walk := smoothstep(j*.29,1.02+j*.29,p.age) if arrival else 1.
		if bye: walk = 1.-smoothstep(.18,.96+j*.23,p.age)
		var pos := Vector3(4.,.05,-3.45).lerp(Vector3(x,.31,-.49),walk)
		var wave := (1.-walk) if arrival else (1. if bye or (at_table and p.speaker==g.species) else 0.)
		g.animate(age,dt,pos,-.14*x if walk>.91 else -1.,1.,wave,at_table)
		g.visible = walk>0.
		g.shadow.visible = false
		if walk>=.98:
			for foot in g.shoes: foot.rotation.x = -1.1
		if g.species==p.recipient:
			# Hold the present by the guest’s shoulder, clear of their eyes and the candles.
			var offset := -.81 if x<=0. else .81
			goal = Vector3(x+offset,1.33 if p.gift==0 else 1.48,.33)
			if toast: g.face.rotation.x += .145+.08*sin(age*3.)
			if p.stage=="offer":
				for arm in g.arms: arm.rotation.x = -1.26*u
		if at_table and p.speaker==g.species: g.face.rotation.x += .087*sin(age*6.)
	for i in 2:
		var a := actors[i]
		var side := i*2-1
		var b := a.bear
		a.reset_joints()
		for joint in ["ArmR","ArmL"]:
			b.rig.set_bone_pose_scale(b.rig.find_bone(joint),Vector3.ONE)
		a.position = Vector3(side*3.27,.21,.41)
		a.rotation.y = -side*(.32 if at_table else .78)
		contacts[i].position = Vector3(side*3.27,.067,.41)
		for leg in ["L","R"]: b.bend_leg(leg,88.,65.)
		b.turn_joint("Head",-side*(6. if at_table else 14.))
		b.rotate_joint("Spine",Vector3(3.+sin(age*2.6+i)*1.5+7.*u,0.,side*2.))
		var arm := "L" if i==0 else "R"
		var height := 1.31
		if bye or arrival: height += .53+.22*sin(age*6.+i)
		elif toast: height += .32
		var chew := fposmod(p.age-.4-i*.55,4.6) if at_table else 0.
		var nibble := smoothstep(.35,1.15,chew)*(1.-smoothstep(1.56,2.31,chew))
		var paw := Vector3(side*2.22,height,.91).lerp(Vector3(side*2.96,1.66,1.38),nibble)
		hands._reach(a,"Arm"+arm,"Grip"+arm,paw,.91)
		bites[i].visible = at_table and chew>.31 and chew<1.51
		bites[i].position = b.anchor("Grip"+arm).origin+Vector3(0,.12,.08)
		if i==0 and handover:
			var gift = presents[p.gift]
			gift.position = b.anchor("Grip"+arm).origin.lerp(goal,u)+Vector3(0,.17+.64*sin(PI*u),.12)
			gift.rotation.z = sin(4.*age)*.09+.17*u
			gift.scale = Vector3.ONE*(1.-.2*u)
	for i in 3: presents[i].visible = handover and p.gift==i
	if p.celebrating():
		room.candles.visible = not (at_table or bye)
		for i in 3: room.candles.get_child(i).scale.y = .16+.032*sin(age*14.+i)
	for i in confetti.size():
		var chip = confetti[i]
		chip.visible = at_table and p.age<4.
		if chip.visible:
			chip.rotation = Vector3(age*4.+i,i,age*5.)
			chip.position = Vector3(4.6*sin(i*2.27)+.33*sin(age*3.+i),4.4+i%9*.28-p.age*(2.+.09*(i%7)),sin(i*3.7)*1.43)
	var target := Vector3(0,1.64,.1)
	var eye := Vector3(.25*sin(age*.48),4.06,10.06)
	if near_view: eye = Vector3(0,3.48,9.7)
	elif arrival: eye += Vector3(1.28,.55,1.25)*(1.-smoothstep(.12,2.3,age))
	elif toast: eye = Vector3(0.,3.56,9.52)
	camera.look_at_from_position(eye if dt==0. else camera.position.lerp(eye,1.-exp(-dt*3.6)),target)
