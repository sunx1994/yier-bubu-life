extends "res://scripts/morning/park/visit.gd"
const Kit = preload("res://scripts/morning/villa/model.gd")
const CREAM := "fff6da"
const RED := "d95041"
const MINT := "4fa18c"
const HONEY := "ffb443"
const BROWN := "83492f"
var scene := Kit.new()
var model:Kit
var weather := 0
var dusk := false
var floor_id := -1
var p
var target := Vector3.ZERO
var parcel := Kit.new()
var van := Kit.new()
var mug := Kit.new()
var book := Kit.new()
var can := Kit.new()
var key := Kit.new()
var drops := []
var tires := []
var last_room := -1
var climbing := false
var fade := 0.

# build(lighting) is called on the supplied landscape by Park.setup.
class Garden:
	extends Node3D
	var weather := 0
	var lights
	func build(at_dusk:bool) -> void:
		lights = preload("res://scripts/bear3d_lab/lighting.gd").new()
		add_child(lights)
		lights.build(self)
		lights.env.ambient_light_color = Color("ffe9db")
		lights.env.ambient_light_energy = .28
		lights.env.tonemap_white = 1.68
		lights.env.tonemap_exposure = .79
		lights.env.background_color = Color("5e6f9b" if at_dusk else "9cd8f1")
		lights.key.directional_shadow_max_distance = 31.
		lights.key.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		lights.key.shadow_opacity = .46
		lights.key.light_energy = .33
		lights.key.look_at_from_position(Vector3(-4.,6.,4.),Vector3.ZERO)
		if at_dusk:
			lights.key.light_color = Color("ffbf8a")
			lights.rim.light_color = Color("ffa674")
			lights.env.ambient_light_color = Color("c9c9fc")
			lights.key.light_energy = .25
			lights.lamp.visible = true
			lights.lamp.light_color = Color("ffe1ad")
			lights.lamp.light_energy = .65

func build(c,event) -> void:
	p = event
	var garden := Garden.new()
	setup(c.life,garden,garden)
	weather = garden.weather
	dusk = c.life.minutes>=990
	photo_kind = "villa"
	for unit in [scene,van,parcel,can,mug,book,key]: add_child(unit)
	props()
	camera.fov = 32.
	camera.near = .09
	refresh(0.)

func props() -> void:
	for i in 2:
		var side := i*2-1
		var x := side*.94
		parcel.pad(x,0,0,1.28,.83,.81,.06,"cf9057")
		parcel.pad(x,.36,0,1.33,.17,.84,.044,"efb874")
		parcel.pad(x,0,0,.154,.925,.86,.015,CREAM)
		parcel.paw(x+.32,-.084,.423,.51,BROWN)
		mug.rod(Vector3(side*.58,-.16,0),Vector3(side*.58,.17,0),.195,RED if i else MINT)
		mug.rod(Vector3(side*.58,.174,0),Vector3(side*.58,.188,0),.163,BROWN)
		for j in 3: mug.pad(side*.58+.087*cos(j*2.),.196,.071*sin(j*2.),.107,.095,.1,.025,CREAM)
		book.pad(side*.44,0,0,.93,.155,.84,.04,MINT).rotation.z = side*.17
		book.pad(side*.44,.093,0,.889,.088,.79,.032,CREAM).rotation.z = side*.17
		for j in 4: book.pad(side*.44,.145,j*.124-.184,.52,.019,.026,.008,OAK_COLOR).rotation.z = side*.17
	parcel._batch()
	can.rod(Vector3(0,-.23,0),Vector3(0,.24,0),.32,MINT)
	can.rod(Vector3(-.19,.01,0),Vector3(-.8,.41,0),.087,MINT)
	can.rod(Vector3(-.77,.39,0),Vector3(-.86,.44,0),.14,HONEY)
	can.pad(.36,.024,0,.27,.38,.09,.044,MINT)
	for j in 18:
		var drop := scene.surface(SphereMesh.new(),Vector3.ZERO,"78dbff")
		drop.scale = Vector3(.071,.156,.071)
		drops.append(drop)
	for i in 2:
		var x := (i*2-1)*.62
		key.rod(Vector3(x,-.28,0),Vector3(x,.203,0),.048,HONEY)
		key.pad(x+.065,-.247,0,.21,.083,.103,.02,HONEY)
		var ring := TorusMesh.new()
		ring.inner_radius = .088
		ring.outer_radius = .172
		key.surface(ring,Vector3(x,.238,0),HONEY).rotation.x = PI*.5
	# Little moving truck with matching taped cartons, cab and four wheels.
	van.pad(.65,1.35,0,3.79,1.92,1.89,.13,CREAM)
	van.pad(-1.95,1.07,0,1.61,1.56,1.82,.21,MINT)
	van.pad(-2.63,.78,0,.76,.79,1.81,.152,MINT)
	van.pad(-1.94,1.42,0,1.153,.62,1.86,.11,"396379")
	van.pad(.63,.72,0,3.92,.28,1.94,.046,HONEY)
	van.pad(-.19,.426,0,5.74,.27,1.83,.09,BROWN)
	van.paw(.65,1.37,.961,1.58,RED)
	van._batch()
	for x in [-2.1,1.62]:
		for s in [-1,1]:
			var wheel := van.rod(Vector3(x,.43,s*.72),Vector3(x,.43,s*1.056),.45,"433731")
			var hub := van.pad(x,.43,s*1.059,.411,.41,.061,.129,CREAM)
			hub.reparent(wheel)
			tires.append(wheel)

const OAK_COLOR := "bf7c51"
func rebuild() -> void:
	if model: model.free()
	model = Kit.new()
	scene.add_child(model)
	model.build_model(p.room,p.pick,dusk,weather==3)
	floor_id = p.room+3*p.pick
	if last_room>=0: fade = .28
	last_room = p.room

func refresh(dt:float) -> void:
	age += dt
	flash = maxf(0.,flash-dt)
	fade = maxf(0.,fade-dt)
	var changed:bool = floor_id!=p.room+3*p.pick
	if changed: rebuild()
	var outside:bool = p.room==0
	var moving:bool = p.mode=="truck"
	var packed:bool = p.mode=="boxes"
	var action:bool = p.doing>0.
	van.visible = moving
	var drive := smoothstep(0.,3.37,p.age)
	van.position = Vector3(10.-drive*20.,.02,5.92)
	if moving:
		for wheel in tires: wheel.rotate_y(dt*14.)
	parcel.visible = packed
	key.visible = p.mode=="pack"
	can.visible = action and outside
	mug.visible = action and p.room==1
	book.visible = action and p.room==2
	var t:float = 3.6-p.doing
	var at := Vector3(p.offset.x,.059,p.offset.y+(3.08 if outside else .71))
	if action and outside: at.x = -1.03
	if book.visible: at.z = -.89
	var yaw:float = p.face
	for i in 2:
		var a:Actor = actors[i]
		var side := i*2-1
		var loc := at+Vector3(side*.94,0,0)
		var stair_t:float = p.age if p.stairs==1 else 3.1-p.age
		if p.stairs:
			var progress := clampf((stair_t-(1-i)*.25)*.352,0.,1.)
			var tread := smoothstep(.48,1.,progress)
			var landing := Vector3(4.56+side*.735,.068,2.39)
			loc.x = lerpf(loc.x,landing.x,smoothstep(0.,.48,progress))
			loc.z = lerpf(loc.z,landing.z,smoothstep(0.,.27,progress))
			loc.z -= 5.10*tread
			loc.y += .44*clampf(9.27*tread,0.,9.)
			yaw = lerp_angle(PI*.5,PI,smoothstep(.37,.55,progress))+(PI if p.stairs<0 else 0.)
			loc.y += .058*absf(sin(progress*TAU*9.))
		a.scale = Vector3.ONE*(.59 if p.stairs else .73)
		a.position = loc
		a.rotation.y = yaw-side*(.08 if p.walking else .235)
		contacts[i].position = loc+Vector3(0,.012,0)
		contacts[i].visible = not book.visible
		for bone in ["ArmL","ArmR"]: a.bear.rig.set_bone_pose_scale(a.bear.rig.find_bone(bone),Vector3.ONE)
		if p.stairs: a.set_walk_pose(age*14.+i,1.)
		elif p.walking: a.set_walk_pose(p.stride,1.)
		elif book.visible:
			a.set_pose("sit")
			a.seat_to(Vector3(side*.93,.636,-.9),-side*.34)
			a.bear.rotate_joint("Head",Vector3(13.+3.*sin(4.*t+i),0,0))
		else:
			a.set_pose("rest")
			a.bear.rotate_joint("Spine",Vector3(2.*sin(age*2.8+i),0.,2.*side))
			if moving: a.bear.set_hello(true)
			elif packed or key.visible or action:
				a.bear.rotate_joint("Head",Vector3(6.,0.,0.))
				if can.visible: a.rotation.y = -.62
				for arm in ["R","L"]:
					var dest := loc+Vector3(.48 if arm=="L" else -.48,.79,.56)
					if key.visible or mug.visible:
						if (i==0)!=(arm=="L"): continue
						dest = loc+Vector3(-side*.41,.891+.088*sin(t*4.),.58)
					if can.visible: dest += Vector3(-.42,.04,.03)
					hands._reach(a,"Arm"+arm,"Grip"+arm,dest,.93)
			else: a.bear.turn_joint("Head",side*5.*sin(age*2.))
	parcel.scale = Vector3(.86,.68,.78)
	parcel.position = at+Vector3(0,.676+.105*(1.-smoothstep(0.,.55,p.age)),.66)
	key.position = at+Vector3(0,.918+.042*sin(age*4.),.69)
	mug.position = at+Vector3(0,.855+.097*sin(t*4.),.73)
	book.position = at+Vector3(0,.97,.91)
	book.rotation.x = .36+.063*sin(t*3.)
	can.position = at+Vector3(-1.533,.804,.67)
	can.rotation.z = .78*sin(PI*t/3.6)
	for j in drops.size():
		var drop = drops[j]
		drop.visible = can.visible and t>.42 and t<3.21
		if drop.visible:
			var r := fmod(t*1.91+j*.13,1.)
			drop.position = Vector3(-3.35+.16*sin(j*2.)-.16*r,.929-.49*r*r,3.81+.23*r+.15*cos(j))
	for i in model.flowers.size():
		var flower = model.flowers[i]
		flower.visible = p.data.flowers>i
		flower.scale = Vector3.ONE*(.1+.9*smoothstep(.35,2.6,t) if can.visible and i==p.data.flowers-1 else 1.)
	var close:bool = (p.near or action or packed or key.visible) and not moving
	var focus := Vector3(0,3.03,0) if outside else Vector3(0,1.85,-.42)
	var eye := Vector3(4.62+sin(age*.39)*.8,6.92,23.62) if outside else Vector3(.82,4.56,12.58)
	if close:
		focus = at+Vector3(-.59 if can.visible else 0.,1.37,0)
		eye = focus+Vector3(1.02,1.52,6.76 if not can.visible else 8.19)
	if moving: eye.z += 1.25
	if p.stairs:
		var climb:float = smoothstep(.9,3.1,p.age if p.stairs==1 else 3.1-p.age)
		focus = Vector3(2.53+1.58*climb,1.29+2.98*climb,1.56-3.65*climb)
		eye = focus+Vector3(-3.,1.68,11.01-climb*2.)
	if climbing!=(p.stairs!=0):
		changed = true
		climbing = not climbing
		fade = .28
	var weight := 1. if changed or dt==0. else 1.-exp(-dt*4.7)
	target = target.lerp(focus,weight)
	camera.look_at_from_position(camera.position.lerp(eye,weight),target)
