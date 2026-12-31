extends "res://scripts/morning/park/visit.gd"
const Garden = preload("res://scripts/morning/farm/garden.gd")
var room := preload("res://scripts/morning/farm/balcony.gd").new()
var beds := preload("res://scripts/morning/farm/produce.gd").new()
var props := preload("res://scripts/morning/farm/props.gd").new()
var g:Garden
var close := false
var lens := 0.
var focus := 0.
var drift := 0.
var tilt := 0.
var paws := [Vector3.ZERO,Vector3.ZERO]

func build(c,model:Garden) -> void:
	g = model
	setup(c.life,room,room)
	room.add_child(beds)
	beds.build()
	room.add_child(props)
	props.build(beds)
	photo_kind = "garden"
	camera.fov = 33.
	refresh(0.)

func _pose(i:int,u:float,ease:float) -> void:
	var a := actors[i]
	var side := i*2-1
	var b := a.bear
	var beat := age*2.19+i*.63
	var x := side*1.09+drift*.13
	var at := Vector3(x,.018*sin(beat)+.105*ease,-.29+ease*.09)
	a.position = at
	a.rotation.y = -.16*side+.14*drift
	contacts[i].position = Vector3(x,.006,at.z)
	a.reset_joints()
	b.rotate_joint("Spine",Vector3(1.7*sin(beat)+3.*ease,0.,1.64*sin(beat+.35)+drift*2.8))
	b.turn_joint("Head",-side*6.+drift*12.+sin(beat*.6)*3.8)
	var h := b.rig.find_bone("Head")
	var nod := .022+.026*sin(beat)+.052*ease
	if g.action=="eat": nod -= .21*ease
	b.rig.set_bone_pose_rotation(h,b.rig.get_bone_pose_rotation(h)*Quaternion(Vector3.RIGHT,nod))
	for limb in ["L","R"]:
		b.rig.set_bone_pose_scale(b.rig.find_bone("Arm"+limb),Vector3.ONE)
		b.rotate_joint("Arm"+limb,Vector3(-19.-3.*sin(beat),0,0))
	var arm := "L" if i==0 else "R"
	var goal := Vector3(side*.57,1.11+.09*sin(age*4.),.62)
	var amount := ease
	if g.kitchen!="":
		if i==0 and g.action=="chop":
			goal = props.knife.global_position+Vector3(0,.01,-.36)
		elif i==1 and g.action=="stir":
			goal = props.spoon.to_global(Vector3(0,.66,0))
		elif g.action=="eat":
			var bowl:Node3D = props.bowls[i]
			var lift := smoothstep(0.,.43,u)*(1.-smoothstep(.7,1.,u))
			bowl.position = Vector3(side*1.06,.916+.48*lift,1.04-.216*lift)
			bowl.rotation.x = -.29*lift
			goal = bowl.position+Vector3(-side*.21,.07,-.08)
			hands._reach(a,"Arm"+("R" if i==0 else "L"),"Grip"+("R" if i==0 else "L"),bowl.position+Vector3(side*.21,.07,-.08),ease)
		else:
			goal.y += .2+.13*sin(age*8.+i)
			amount *= .63
	elif g.action=="send":
		goal = Vector3(.39*side,1.21+.21*ease,.65)
	else:
		if i*2==g.selected and g.action!="water": arm = "R" if i==0 else "L"
		if g.action=="water" and (i==0 if g.selected==0 else i==1):
			goal = Vector3(side*.65,1.445+.038*sin(age*5.),.68)
		elif g.selected==1 or g.selected==i*2:
			goal.x = (g.selected-1)*1.43+.17*sin(u*TAU)
			goal.y = 1.21+.47*sin(u*PI) if g.action=="pick" else 1.19+.09*sin(u*TAU*2.)
		else:
			goal.y += .26+.11*sin(6.*age)
	hands._reach(a,"Arm"+arm,"Grip"+arm,goal,amount)
	paws[i] = b.anchor("Grip"+arm).origin

func _tools(u:float,ease:float) -> void:
	var x := 1.43*(g.selected-1)
	var watering := g.action=="water"
	var sow := g.action=="sow"
	var picking := g.action=="pick"
	var can := props.can
	can.visible = watering
	var flip := -1. if g.selected==2 else 1.
	var owner := 0 if g.selected==0 else 1
	if watering:
		can.rotation = Vector3(0,PI if flip<0. else 0.,.52*ease)
		can.scale = Vector3.ONE*maxf(.001,ease)
		var pour := Vector3(x+flip*(.52+.059*sin(9.*u)),1.465+.027*sin(6.*u),.878)
		can.position = (paws[owner]-can.basis*Vector3(.296,0,0)).lerp(pour,ease)
		# The rear grip meets the actual paw, including when an outfit changes the reach.
		var grip := Vector3(.296,0,0)
		var arm := can.to_local(paws[owner])-grip
		props.handle.visible = arm.length()>.025
		if props.handle.visible:
			props.handle.position = grip+.5*arm
			props.handle.basis = Basis(Quaternion(Vector3.UP,arm.normalized())).scaled_local(Vector3(1.,arm.length(),1.))
	var from:Vector3 = can.to_global(Vector3(-.50,.14,0)) if watering else paws[0 if g.selected<2 else 1]
	for j in props.drops.size():
		var d:Node3D = props.drops[j]
		var v := fposmod(g.t*2.32+j*.154,1.)
		d.visible = (watering or (sow and j<6)) and u>.16 and u<.82
		if d.visible:
			d.material_override = props.mats["ffdc77" if sow else "8defff" if j%2 else "e1ffff"]
			var to := Vector3(x+.41*sin(j*1.9+u*5.2),1.09,.86+.16*cos(j))
			d.position = from.lerp(to,v)+Vector3.UP*(.8 if sow else .46)*v*(1.-v)
			if watering: d.scale = Vector3(.041,.085,.041)
			else: d.scale = Vector3(.046,.045,.046)
	for j in 3:
		var n:Node3D = props.produce[j]
		n.visible = picking and j==g.selected
		if n.visible:
			var v := smoothstep(.05,.94,u)
			n.position = Vector3(x,1.26,.86).lerp(Vector3(-x*.43,1.12,.65),v)+Vector3.UP*3.13*v*(1.-v)
			n.rotation.z = v*TAU
			n.scale = Vector3.ONE*maxf(.001,1.31*ease)
	props.crate.visible = g.action=="send"
	props.crate.position = Vector3(0,1.+.19*ease,.82)
	props.crate.scale = Vector3.ONE*maxf(.001,ease)

func refresh(dt:float) -> void:
	age += dt
	flash = maxf(0.,flash-dt)
	var u:float = minf(1.,g.t/g.TIMES[g.action]) if g.action!="" else 1.
	var ease := smoothstep(0.,.21,u)*(1.-smoothstep(.74,1.,u))
	beds.visible = g.kitchen==""
	props.kitchen.visible = not beds.visible
	if beds.visible:
		for i in 3:
			var stage := g.level(i)
			if i==g.selected:
				if g.action=="sow" and u<.56: stage = 0
				if g.action=="water" and u<.67: stage = 1
				if g.action=="pick" and u<.44: stage = 3
			beds.stage(i,stage)
	else: props.prepare(g,u,age)
	var active := beds.visible and g.action!="send"
	drift = move_toward(drift,g.selected-1. if active else 0.,dt*2.7)
	for i in 2: _pose(i,u,ease)
	_tools(u,ease)
	lens = move_toward(lens,1. if close else 0.,dt*1.43)
	focus = lerpf(focus,drift*.31*ease,1.-exp(-dt*5.))
	tilt = lerpf(tilt,ease if g.action in ["chop","stir"] else 0.,1.-exp(-dt*5.))
	var z := smoothstep(0.,1.,lens)
	camera.look_at_from_position(Vector3(.082*sin(age*.4)+focus,3.54+.97*tilt-.32*z,7.72-1.04*z-.77*tilt),
		Vector3(focus,1.42-.13*tilt,.25))
