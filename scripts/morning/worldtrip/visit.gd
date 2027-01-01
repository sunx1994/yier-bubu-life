extends "res://scripts/morning/park/visit.gd"
const Scenery = preload("res://scripts/morning/worldtrip/scenery.gd")
const Garden = preload("res://scripts/morning/villa/visit.gd").Garden
var model := Scenery.new()
var s
var towel_ok := []
var target := Vector3.ZERO

func build(c,event) -> void:
	s = event
	var room := Garden.new()
	setup(c.life,room,room)
	if s.index==1:
		# Keep custom hats in place of towels, leave satchels by the bath.
		var looks = Tailor.Looks.read(c.life)
		for i in 2:
			var actor := actors[i]
			actor.bear.set_slot("Pack",false)
			towel_ok.append(looks[i][3]==0)
	add_child(model)
	model.make(c.face,s.index)
	photo_kind = s.PHOTO[s.index]
	camera.fov = 32.
	refresh(0.)

func spring(t:float) -> void:
	for j in model.steam.size():
		var f := fmod(age*.48+j*.37,1.)
		var a := j*2.4
		var puff = model.steam[j]
		puff.position = Vector3(3.29*sin(a)+f*.3,.65+f*1.63,1.73*cos(a) if absf(sin(a))>.73 else -1.7)
		puff.scale = Vector3(.72,.44,.65)*maxf(.01,sin(f*PI))
	for j in model.loose.size():
		var fruit = model.loose[j]
		fruit.visible = s.complete and s.choice==j%2
		var a := j*PI/9.+age*.16
		fruit.position = Vector3(sin(a)*2.93,.627+.02*sin(a*5.+age),cos(a)*1.72)
		fruit.scale = Vector3.ONE*maxf(.01,smoothstep(0.,.78,t))
		fruit.rotation.y = a

func sail(p:float,t:float) -> void:
	model.boat.position = Vector3((p-1.)*11.,.056*sin(age*1.61),0.)
	for j in model.foam.size():
		var f := fmod(age*.41+j*.137,1.)
		var wave = model.foam[j]
		wave.position = model.boat.position+Vector3(6.-f*17.,.047,(j%2*2-1)*(2.86+f*.8+.35*sin(j)))
		wave.scale = Vector3(1.52,.235,.45)*maxf(.01,sin(f*PI))
	for j in 2:
		var d = model.fins[j]
		var side:int = s.dolphin()*2-1
		var f := fmod(t+3.7-j*.54,3.7)/2.65
		d.visible = s.complete and f<1.
		d.position = Vector3(side*(1.4+f*3.1),-.54+sin(f*PI)*(3.53-.35*j),4.+j*.5)
		d.rotation.z = (1.-f*2.)*side*1.17
		d.scale = Vector3(side,1,1)*(.84-j*.19)

func refresh(dt:float) -> void:
	age += dt
	flash = maxf(0.,flash-dt)
	var travel:bool = s.mode=="travel"
	var p := clampf(s.age/s.SPAN[s.index],0.,1.) if travel else 1.
	var t:float = s.action if s.action>=0. else (6.+age if s.complete else 0.)
	var at := Vector3(s.offset,.035,0)
	var focus := Vector3(s.offset*.6,1.29,0)
	var eye := Vector3(.58,1.86,8.55)
	for j in model.flakes.size():
		model.flakes[j].position = Vector3(9.*sin(j*1.71)+.52*sin(age+j),9.-fmod(age*(.95+j%3*.31)+j*.63,9.1),-6.+8.*fmod(j*.618,1.))
	match s.index:
		0:
			model.car.visible = travel
			if travel:
				var x := -6.+p*11.
				model.car.position = Vector3(x,x*.35+3.,-5.)
				at = model.car.position+Vector3.UP*.25
				focus = at+Vector3.UP*1.59
				eye = Vector3(2.-p*3.,1.,10.-p*2.)
			model.pennant.visible = s.complete
			model.pennant.position.y = -.92+.95*smoothstep(0.,.62,t)
			for j in 2:
				var flag = model.pennant.get_child(j+2)
				flag.visible = j==s.choice
				flag.rotation.y = sin(age*4.)*.23
		1:
			spring(t)
			at.y = .08-.385*smoothstep(0.,1.13,t)
			at.x -= (1.-smoothstep(0.,1.,p))*1.62
			focus = Vector3(at.x*.62,1.54,0)
			eye = Vector3(.3,2.46,8.24)+Vector3(-4.,2.1,6.)*(1.-p)
		2:
			sail(p,t)
			at = model.boat.position+Vector3(s.offset,1.427,1.68)
			focus = at+Vector3.UP*1.23
			eye = Vector3(.36,1.75,8.7)
			if travel or s.wide:
				focus = model.boat.position+Vector3.UP*2.47
				eye = Vector3(3.+(1.-p)*11.,5.,20.-2.*p)
			elif s.complete:
				focus += Vector3(.91*(s.choice*2-1),-.3,0)
				eye = Vector3(0,2.16,11.27)
		3:
			at.y = .216
			focus.y = 1.64
			eye.z = 9.55
			model.blades.rotation.z = age*.52
			model.jet.visible = travel
			if travel:
				model.jet.fly(age,0.)
				model.jet.position = Vector3(9.-p*18.,8.6-p*2.,-10.)
				focus = model.jet.position.lerp(focus,smoothstep(.44,1.,p))
				eye = Vector3(-3.6,2.76,13.2).lerp(eye,p)
			model.post.visible = not s.complete or t<1.87
			var f := smoothstep(.1,1.87,t)
			model.post.position = Vector3(at.x,1.19,1.).lerp(Vector3(2.48,1.54,.76),f)+Vector3(0,1.77,1.)*sin(f*PI)
			model.post.rotation.z = .17*sin(age*3.)+.48*sin(f*TAU)
			model.post.scale = Vector3.ONE*(1.-.87*smoothstep(.76,1.,f))
	if s.wide and s.index!=2:
		eye = Vector3(1.1,3.72,13.8)
		if s.index==3: focus.y = 2.19
	for i in 2:
		var side := i*2-1
		var a := actors[i]
		var loc := at+Vector3(side*1.014,0,0)
		a.scale = Vector3.ONE*.73
		a.position = loc
		a.rotation.y = -side*.18
		if s.index==1:
			model.towels[i].visible = towel_ok[i]
			model.towels[i].position = loc+Vector3(0,2.14,0)
		if s.walking:
			a.rotation.y = s.walking*.97
			a.set_walk_pose(s.stride,1.)
		elif s.index==1:
			a.set_pose("rest")
			a.bear.rotate_joint("Head",Vector3(-6.,0.,side*4.))
		elif s.index==3 and model.post.visible:
			a.set_pose("reach")
			a.rotation.y = -side*.48
		else:
			a.set_pose("hello" if s.complete and t<2.5 else "rest")
			a.bear.rotate_joint("Head",Vector3(1.,sin(age*1.95+i)*5.,side*4.))
		contacts[i].visible = s.index!=1
		contacts[i].position = loc+Vector3.UP*.012
	var weight := 1. if dt==0. or (not travel and s.age==0.) else 1.-exp(-dt*6.)
	target = target.lerp(focus,weight)
	camera.look_at_from_position(camera.position.lerp(focus+eye,weight),target)
