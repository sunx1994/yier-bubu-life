extends "res://scripts/morning/park/visit.gd"
const Garden = preload("res://scripts/morning/villa/visit.gd").Garden
const Piste = preload("res://scripts/morning/ski/piste.gd")
const Friend = preload("res://scripts/morning/ski/friend.gd")
const Kit = preload("res://scripts/morning/transit/kit.gd")
const COLORS := ["e55040","1a9b9b","2661ad"]
var s
var lodge := Piste.new()
var hill:Piste
var people := []
var gear := []
var boards := []
var dust := []
var flakes := []
var tracks := []
var stamp := ""
var font:Font
var room := Garden.new()
var focus := Vector3.ZERO
var last_view := -1
var mark := Kit.new()

func build(c,event) -> void:
	s = event
	font = c.face
	setup(c.life,room,room)
	camera.far = 430.
	photo_kind = "ski"
	add_child(lodge)
	lodge.lettering = font
	lodge.cabin()
	for j in 4:
		var npc := Friend.new()
		add_child(npc)
		npc.outfit(j)
		people.append(npc)
	for j in 3:
		var kit := Kit.new()
		add_child(kit)
		gear.append(kit)
		var pair := []
		for side in [-1.,1.]:
			var ski := Kit.new()
			kit.add_child(ski)
			ski.position.x = side*.215
			ski.pad(0,.032,0,.235,.095,2.47,.046,COLORS[j])
			ski.pad(0,.105,1.35,.235,.106,.398,.05,COLORS[j]).rotation.x = -.42
			ski.pad(0,.088,-1.,.237,.021,.122,.009,"ffdd88")
			ski.pad(0,.09,.87,.237,.021,.12,.009,"fff5de")
			ski.pad(0,.12,0,.247,.118,.49,.038,"28435c")
			pair.append(ski)
			kit.rod(Vector3(side*.54,.834,.17),Vector3(side*.84,.03,-1.33),.025,"294665")
			kit.pad(side*.84,.073,-1.25,.18,.059,.175,.027,COLORS[j])
			kit.pad(side*.54,.834,.17,.115,.18,.127,.042,"2a4051")
		boards.append(pair)
		var puffs := []
		for k in 14:
			var dot := kit.surface(SphereMesh.new(),Vector3.ZERO,"f7fcff")
			dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			puffs.append(dot)
		dust.append(puffs)
		var trail := []
		for k in 42:
			var cut := kit.pad(0,0,0,.099,.04,.97,.018,"89bcdc")
			cut.reparent(self,false)
			cut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cut.visible = false
			trail.append(cut)
		tracks.append({"nodes":trail,"sample":-1.,"index":0})
	add_child(mark)
	for side in [-1.,1.]:
		mark.pad(side*.149,0,0,.409,.124,.13,.059,"ffae29").rotation.z = side*.54
	for i in 88:
		var flake := mark.surface(SphereMesh.new(),Vector3.ZERO,"f5ffff")
		flake.scale = Vector3.ONE*(.025+.008*(i%3))
		flake.reparent(self,false)
		flake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flakes.append(flake)
	refresh(0.)

func change() -> void:
	stamp = s.mode
	last_view = -1
	lodge.visible = stamp!="ski"
	if hill:
		hill.free()
		hill = null
	var env = room.lights.env
	env.fog_enabled = not lodge.visible
	env.fog_density = .0039
	env.fog_light_color = Color("c5e4fa")
	env.fog_sky_affect = 0.
	env.background_color = Color("68bcf4")
	for tr in tracks:
		tr.sample = -1.
		for cut in tr.nodes: cut.visible = false
	if not lodge.visible:
		hill = Piste.new()
		add_child(hill)
		hill.lettering = font
		hill.slope(s)
	for j in 3: gear[j].visible = not lodge.visible and j<s.riders.size()
	for i in 4: people[i].visible = lodge.visible or (s.race and i==1)
	mark.visible = not lodge.visible

func lineup() -> void:
	camera.fov = 33.
	var result:bool = stamp=="result"
	camera.look_at_from_position(Vector3(0,2.25,12.35),Vector3(0,1.02 if result else .85,0))
	for i in 2:
		var a := actors[i]
		a.scale = Vector3.ONE*.76
		a.position = Vector3((i*2-1)*1.035,0,.69)
		a.rotation = Vector3(0,-(i*2-1)*.15,0)
		a.set_pose("hello" if result or s.lead==i else "rest")
		a.bear.rotate_joint("Head",Vector3(0,5*sin(age*2.+i),3*sin(age*2.1+i)))
		contacts[i].position = a.position+Vector3.UP*.012
		contacts[i].rotation = Vector3.ZERO
	for i in 4:
		var p = people[i]
		var selected:bool = i==s.guest
		p.scale = Vector3.ONE*(.92 if selected else .808)
		p.position = Vector3([-4.72,-2.94,2.94,4.72][i],0,.45 if selected else -.03)
		p.rotation = Vector3(0,signf(-p.position.x)*.18,0)
		p.wave_at(age+i,selected or result)

func skier(i:int) -> void:
	var r = s.riders[i]
	var a = actors[i] if i<2 else people[1]
	var root3:Node3D = gear[i]
	var slope:float = s.pitch(r.d)
	var ang:float = clampf(atan2(r.vx,maxf(4.,r.speed)),-.71,.71)
	var drop:float = sin(PI*r.down/.81)
	root3.position = Vector3(r.x,r.y,-r.d)
	var tilt:float = atan2(-r.vy,maxf(6.,r.speed)) if r.air else -slope
	root3.rotation = Vector3(tilt,PI-ang,0)
	for j in 2: boards[i][j].rotation.y = (1-j*2)*(.246 if r.brake else .014)
	a.position = root3.position+Vector3.UP*(.143+drop*.44)
	a.scale = Vector3.ONE*(.715 if i<2 else .819)
	a.rotation = Vector3(tilt*.74+.072+(.17 if s.held.has(KEY_SHIFT) and s.lead==i else 0.),PI-ang,r.lean*.28+drop*1.45)
	if i<2:
		a.set_pose("rest")
		a.bear.rotate_joint("ArmL",Vector3(-29,0,28))
		a.bear.rotate_joint("ArmR",Vector3(-29,0,-28))
		a.bear.rotate_joint("Spine",Vector3(5.+r.landing*48.,0,0))
		a.bear.rotate_joint("Head",Vector3(-8.,-ang*16.,-r.lean*7.))
		contacts[i].position = Vector3(r.x,s.height(r.d)+.032,-r.d)
		contacts[i].rotation.x = -slope
	else:
		a.arms[0].rotation.z = -.58
		a.arms[1].rotation.z = .58
		a.face.rotation.z = r.lean*.08
	for j in dust[i].size():
		var dot = dust[i][j]
		dot.visible = r.speed>2. and not r.air
		var u:float = fmod(age*2.81+j*.379,1.)
		dot.position = Vector3((j%2*2-1)*(.22+u*.4)-u*r.lean*.66,.06+u*(.32+r.landing*2.+absf(r.lean)*.44),-.6-u*1.79)
		dot.scale = Vector3.ONE*(.055+.11*u)
	var tr:Dictionary = tracks[i]
	if not r.air and r.d-tr.sample>.37:
		for side in [-1.,1.]:
			var cut = tr.nodes[tr.index]
			tr.index = (tr.index+1)%tr.nodes.size()
			cut.visible = true
			cut.position = Vector3(r.x+side*.218,r.y+.024,-r.d)
			cut.rotation = Vector3(-slope,-ang,0)
		tr.sample = r.d

func chase(dt:float) -> void:
	var x:float = 12.*sin(s.clock*.27-.86)
	hill.lift.get_child(0).position = Vector3(x,x*.05,0)
	var r = s.riders[s.lead]
	var loc := Vector3(r.x,r.y,-r.d)
	mark.position = loc+Vector3.UP*(2.77 if s.lead==0 else 2.88)
	mark.rotation.y = PI if s.view==1 else 0.
	for i in hill.flags.size():
		var gap:float = s.gates[i].y-r.d
		hill.flags[i].visible = not (gap>-.5 and gap<8.) if s.view==1 else gap>-.6
	for i in hill.fruit.size():
		var nut = hill.fruit[i]
		nut.visible = not s.collected.has(i)
		nut.rotation.y = age*3.+i
	for i in s.riders.size(): skier(i)
	var mid:float = s.center(r.d+9.)
	var to := Vector3(lerpf(r.x,mid,.24),r.y+1.04,-r.d-2.)
	var eye := loc+Vector3(-r.vx*.139,4.32,8.27)
	camera.fov = 45.+r.speed*.19
	if s.view==1:
		var other = s.riders[1-s.lead]
		var offset := clampf((other.x-r.x)*.5,-1.32,1.32)
		to = loc+Vector3(offset,1.28,0)
		eye = to+Vector3(.84,.87,-7.52)
		camera.fov = 37.
	elif s.view==2:
		eye = loc+Vector3(-2.,6.84,10.8)
	if not s.race:
		# Pull back smoothly when one skier lands first or brakes into a bend.
		var partner = s.riders[1-s.lead]
		var gap:float = clampf(r.d-partner.d,-7.,7.)
		if s.view==1:
			eye.z -= maxf(0.,-gap)*.92
			to.x = lerpf(r.x,partner.x,.42)
		else:
			eye += Vector3(0,absf(gap)*.54,maxf(0.,gap)*.75)
			to.x = lerpf(to.x,partner.x,.24)
	var k := 1. if s.view!=last_view else 1.-exp(-dt*11.)
	focus = focus.lerp(to,k)
	# Do not let the chase camera lose distance at high speed or low FPS.
	var pos := camera.position.lerp(eye,k)
	pos.z = eye.z
	focus.z = to.z
	pos.y = maxf(pos.y,hill.s.height(-pos.z)+1.31)
	camera.look_at_from_position(pos,focus)
	last_view = s.view

func refresh(dt:float) -> void:
	age += dt
	flash = maxf(0.,flash-dt)
	if stamp!=s.mode: change()
	if hill: chase(dt)
	else: lineup()
	for i in flakes.size():
		var f = flakes[i]
		f.position = Vector3(9.*sin(i*2.33)+sin(age+i)*.49,6.-fmod(age*(1.2+i%3*.32)+i*.83,6.38),-4.+8.*fmod(i*.618,1.))
		if hill: f.position += gear[s.lead].position
