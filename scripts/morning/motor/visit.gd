extends "res://scripts/morning/park/visit.gd"
const Trip = preload("res://scripts/morning/motor/trip.gd")
const Car = preload("res://scripts/morning/motor/car.gd")
var scenery := preload("res://scripts/morning/motor/world.gd").new()
var chassis := Node3D.new()
var car:Car
var t:Trip
var site
var lakeside
var zoom := 0.
var reverse_view := 0.
var fade := 0.
var swap := 0.

func build(c,model:Trip) -> void:
	t = model
	scenery.lettering = c.face
	setup(c.life,scenery,scenery)
	scenery.add_child(chassis)
	var shade := RideStage.contact(Vector2(5.4,7.41))
	chassis.add_child(shade)
	shade.position.y = .06
	for i in 2:
		actors[i].reparent(chassis,false)
		contacts[i].reparent(chassis,false)
	photo_kind = "drive"
	refresh(0.)

func refresh(dt:float) -> void:
	age += dt
	flash = maxf(0.,flash-dt)
	if not car or car.model!=t.kind or car.tint!=t.color_id:
		if car: car.free()
		car = Car.new()
		chassis.add_child(car)
		car.lettering = scenery.lettering
		car.make(t.kind,t.color_id)
		car.label("松果 · 520",0,.98,-2.609,.211,"254a4b",PI)
	if t.mode=="camp":
		if not site:
			site = preload("res://scripts/morning/camp/site.gd").new()
			scenery.add_child(site)
			site.position = Vector3(-360,0,220)
			site.make(scenery.lettering)
			site.settle(self)
		site.play(self,t.camp,dt)
		return
	if t.camp and not lakeside:
		lakeside = preload("res://scripts/morning/camp/road.gd").new()
		scenery.add_child(lakeside)
		lakeside.position.x = -360.
		lakeside.make(scenery.lettering)
	var showroom := t.mode in ["shop","pay","ready","finish"] or (t.mode=="board" and not t.homeward and not t.camp)
	var travel := t.mode=="drive"
	var z := t.z_pos()
	var yaw := Trip.bearing(z)+(PI if t.homeward else 0.)
	var frame := Basis(Vector3.UP,yaw)
	scenery.hall.visible = showroom
	scenery.rotor.rotation.z = age*.56
	scenery.water.set_shader_parameter("drift",age)
	chassis.position = scenery.HALL if showroom else Trip.point(z,-t.offset if t.homeward else t.offset)
	if t.camp:
		chassis.position = Trip.point(Trip.END,Trip.BAY) if not travel else lakeside.position+Trip.point(z,t.offset)
	chassis.rotation.y = yaw-t.heading if travel else 0.
	car.animate(t,not travel)
	var seat := 0.
	if travel: seat = 1.
	elif t.mode=="board": seat = smoothstep(.06,1.26,t.clock)
	elif t.mode in ["lake","finish"]: seat = 1.-smoothstep(.1,1.12,t.clock)
	swap = move_toward(swap,1. if t.brown else 0.,dt*.84)
	for i in 2: _bear(i,seat)
	fade = 0.
	if t.mode=="board": fade = smoothstep(1.22,1.51,t.clock)
	if t.mode in ["drive","finish"]: fade = 1.-smoothstep(0.,.42,t.clock)
	zoom = move_toward(zoom,1. if t.close else 0.,dt*2.)
	if travel:
		_driving_camera(frame,dt)
	else:
		reverse_view = 0.
		var a := smoothstep(0.,1.,zoom)
		camera.fov = lerpf(33.,31.,a)
		var eye := Vector3(2.62+sin(age*.46)*.84,3.54,12.86).lerp(Vector3(-3.8,2.52,11.12),a)
		var target := Vector3(0,1.1+.19*a,0)
		if not showroom:
			eye = Vector3(-2.26+.29*sin(age*.36),2.83,13.71).lerp(Vector3(1.05,2.11,12.19),a)
			target.y = 1.21+.08*a
		eye.z += 3.78*sin(swap*PI)
		camera.look_at_from_position(chassis.position+eye,chassis.position+target)

func _driving_camera(frame:Basis,dt:float) -> void:
	# Fade between the two tracking angles without sweeping through trees or bridge towers.
	var park := 1.-smoothstep(8.,29.,t.remaining())
	reverse_view = move_toward(reverse_view,1. if t.close and park<.01 else 0.,dt*2.85)
	fade = maxf(fade,1.-absf(2.*reverse_view-1.))
	var front := reverse_view>.5
	var eye := Vector3(.64,3.46,10.46) if front else Vector3(0,5.35,-10.86)
	var look := Vector3(0,1.33,0) if front else Vector3(0,.25,3.3)
	var center := t.offset*.22
	eye = eye.lerp(Vector3(center,14.11,-3.7),park)
	look = look.lerp(Vector3(center,0,-.28),park)
	camera.fov = 37. if front else 48.
	camera.look_at_from_position(chassis.position+frame*eye,chassis.position+frame*look)

func _bear(i:int,seat:float) -> void:
	var a := actors[i]
	var b := a.bear
	var driver := bool(i)==t.brown
	var side := 1. if driver else -1.
	var beat := age*2.58+i*.68
	var joy := sin(PI*clampf(t.celebrate/2.,0.,1.))
	var hop := sin(PI*seat)
	var h := .021+.012*sin(beat)+.144*joy*absf(sin(age*8.))
	# Walk around opposite ends when trading seats. Leave the near mirror clear of both faces.
	var crossing := sin(swap*PI)
	var step := sin(age*17.)*crossing
	var start := 1. if i==0 else -1.
	var at := Vector3(start*2.84*cos(swap*PI),h+.085*absf(step),1.49+crossing*(2.67 if i==0 else -5.63))
	var seated := Vector3(side*.741,.873+.019*sin(beat)+.01*sin(t.roll*2.),-.23)
	a.position = at.lerp(seated,seat)+Vector3.UP*1.31*hop
	a.rotation.y = lerpf(-.24*start*cos(swap*PI)+side*.97*crossing,0.,seat)
	a.scale = Vector3.ONE*lerpf(.853,.679,seat)
	contacts[i].position = Vector3(at.x,.026,at.z)
	contacts[i].visible = seat<.28
	a.reset_joints()
	b.rotate_joint("Spine",Vector3(1.72*sin(beat),0,1.72*sin(beat+.53)+3.*t.steer*seat))
	var glance := -side*(6.+12.*maxf(0.,sin(age*1.86)))
	if driver and seat>.5: glance = -18.*t.steer
	b.turn_joint("Head",glance+sin(beat)*3.)
	for limb in ["L","R"]:
		var arm:String = "Arm"+limb
		var dir := 1. if limb=="L" else -1.
		b.bend_leg(limb,seat*91.+hop*36.+dir*step*27.,seat*42.+hop*28.)
		b.rig.set_bone_pose_scale(b.rig.find_bone(arm),Vector3.ONE)
		b.rotate_joint(arm,Vector3(-18.-2.*sin(beat),0,0))
		var p := Vector3(side*1.61,1.42+.127*sin(beat),1.07)
		var strength := .84 if dir==-side else 0.
		if t.mode=="lake" or joy>.1:
			strength = .96 if dir==side else .32
			p = Vector3(side*(3.61+.12*sin(age*8.)),1.63+.18*sin(age*6.),1.8)
		if seat>.38:
			var goal := car.wheel.to_global(Vector3(.231*dir,.106,0))
			if not driver:
				goal = chassis.to_global(Vector3(side*.74+dir*.41,1.57+.08*sin(beat),.25))
				if dir==side: goal += Vector3(-.23, .29+.25*sin(age*4.),-.19)
			hands._reach(a,arm,"Grip"+limb,goal,smoothstep(.38,.97,seat))
		elif strength>0.:
			hands._reach(a,arm,"Grip"+limb,chassis.to_global(p),strength*(1.-smoothstep(0.,.38,seat))*(1.-crossing))
