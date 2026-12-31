extends Node3D
## The harbour is a detour inside the original arrival stop. Keep the return flight.
const Pair = preload("res://scripts/morning/stroll/pair.gd")
const Book = preload("res://scripts/morning/islet/passport.gd")
const MapUI = preload("res://scripts/morning/islet/panel.gd")
const Pier = preload("res://scripts/morning/islet/pier.gd")
const Scoops = preload("res://scripts/morning/islet/scoops.gd")
const Reef = preload("res://scripts/morning/islet/reef.gd")
const Beacon = preload("res://scripts/morning/islet/beacon.gd")
const Sparks = preload("res://scripts/morning/islet/sparks.gd")
const AREAS := ["ice","reef","light"]
const SPOTS := [-14.,0.,14.]
const PHOTOS := {"walk":"pier","ice":"sundae","reef":"reef","light":"beacon"}
const SUNSET := 17*60+30
const SIGNAL := [0,1,0]
const SWIM := 4.2
var scene := "walk"
var s
var pier := Pier.new()
var cones := Scoops.new()
var boat := Reef.new()
var tower := Beacon.new()
var sky_show := Sparks.new()
var festival := -1.
var pair := Pair.new()
var at := Vector2(0.,.46)
var goal := Vector2.INF
var facing := 0.
var age := 0.
var tip := ""
var delay := 0.
var orders := [0,1]
var portions := 0
var share := -1.
var exchanged := false
var flipped := false
var watching := false
var zoom := 0.
var swim := 0.
var species := 0
var pause := 0.
var sunset := 0.
var pulse := 0.
var replies := 0
var hand := true
var marks := 0
var found := 0
var auto_stop := -1

func build(c) -> void:
	s = c.skyride
	for item in [pier,cones,boat,tower]: add_child(item)
	pier.make(c.face)
	cones.make()
	boat.make(c.face)
	tower.make(c.face)
	tower.add_child(sky_show)
	pair.reach = 1.
	pair.together = 1.
	var data := Book.read(c.life)
	found = 3-data.fish.count(0)
	marks = 3-data.marks.count(0)
	sunset = 1. if c.life.minutes>=SUNSET else 0.

func enter(c,where:String) -> void:
	age = 0.
	scene = where
	goal = Vector2.INF
	auto_stop = -1
	facing = 0.
	delay = 0.
	s.world.palm.hide()
	s.world.bag.hide()
	s.world.sea.visible = where!="reef"
	s.world.sea.position.y = -14. if where=="light" else -.65
	pier.visible = where in ["walk","ice"]
	boat.visible = where=="reef"
	tower.visible = where=="light"
	cones.visible = where=="ice"
	share = -1.
	watching = false
	zoom = 0.
	pause = 0.
	swim = 0.
	s.grip = 0.
	pulse = 0.
	festival = -1.
	for actor in s.actors:
		actor.rotation = Vector3.ZERO
		actor.reset_joints()
		for arm in ["ArmL","ArmR"]:
			actor.bear.rig.set_bone_pose_scale(actor.bear.rig.find_bone(arm),Vector3.ONE)
	if where=="reef":
		var missing:int = Book.read(c.life).fish.find(0)
		species = maxi(0,missing)
	visible = true
	advance(c,0.)

func leave(c) -> void:
	visible = false
	s.world.sea.show()
	s.world.water.set_shader_parameter("night",0.)
	s.world.sky_paint.set_shader_parameter("night",0.)
	c.flight.age = 0.
	c.flight.stamp = 0.
	s.refresh(0.)
	c.play_cue("tap")

func tell(words:String) -> void:
	tip = words
	delay = 2.15

func closest() -> int:
	return clampi(roundi(at.x/14.)+1,0,2)

func beside() -> bool:
	return absf(at.x-SPOTS[closest()])<2.1 and goal==Vector2.INF

func walk_to(screen:Vector2) -> void:
	if scene!="walk" or screen.y<86. or screen.y>590.: return
	var p = Plane(Vector3.UP,0.).intersects_ray(s.camera.project_ray_origin(screen),s.camera.project_ray_normal(screen))
	if p is Vector3:
		goal = Vector2(clampf(p.x,-17.,17.),clampf(p.z,-1.94,1.94))
		auto_stop = -1

func _mark(c,index:int,data:Dictionary) -> void:
	if data.marks[index]==0:
		data.marks[index] = c.life.day
		if index==0: data.scoops = orders.duplicate()
		marks += 1
		tell("三枚纪念章集齐啦！按 O 选最爱。" if marks==3 else "盖上了「%s」纪念章"%Book.STOPS[index])
		c.play_cue("bell")
	c.life.souvenirs.cloud_isle = data

func command(id:String,c) -> void:
	if id=="back":
		if scene=="walk": leave(c)
		else: enter(c,"walk")
		return
	if id=="snap":
		if age<.48 or s.flash>0.: return
		s.photo_kind = PHOTOS[scene]
		if not c.testing and s.photo(c,c.life.minutes):
			s.flash = .28
			c.play_cue("bell")
			tell("已存入双熊相册，可以带回家摆相框。")
		else: tell("照片未保存，请检查相册目录。")
		return
	var number := Book.NUM.find(id)
	if scene=="walk":
		if id=="hold": hand = not hand
		elif number>=0:
			goal = Vector2(SPOTS[number],.46)
			auto_stop = number
		elif id=="do":
			if beside(): enter(c,AREAS[closest()])
			else:
				auto_stop = closest()
				goal = Vector2(SPOTS[auto_stop],.46)
	elif scene=="ice" and share<0.:
		if number>=0 and portions<2:
			orders[portions] = number
			portions += 1
		elif id=="view" and not exchanged: portions = 0
		elif id=="do" and portions==2: share = 0.
	elif scene=="reef":
		if id=="view" or (id=="do" and not watching): watching = not watching
		elif id=="do" and watching and pause<=0.: _spot(c)
	elif scene=="light":
		if id=="do" and c.life.minutes<SUNSET:
			var minutes:int = SUNSET-c.life.minutes
			c.flight.stopover += minutes
			c.life.change(0,minutes,[0,0,0,0,0])
			delay = 0.
		elif number in [0,1] and sunset>.98 and pulse<=0. and replies<3:
			pulse = .38 if number==0 else .83
			if number==SIGNAL[replies]:
				replies += 1
				delay = 0.
				if replies==3: _mark(c,2,Book.read(c.life))
			else:
				replies = 0
				tell("再试一次，短、长、短。")
		elif id=="hold" and replies==3 and marks==3 and festival<0.:
			festival = 0.
			delay = 0.
			c.play_cue("bell")
		elif id=="do" and replies==3 and festival<0.: replies = 0
	c.play_cue("tap")

func in_frame() -> bool:
	return watching and zoom>.97 and absf(swim/SWIM-.5)<.175

func _spot(c) -> void:
	if not in_frame():
		tell("再等一下，游到玻璃正中就按 E。")
		return
	pause = 1.1
	var data := Book.read(c.life)
	tell("看见了，"+Book.FISH[species]+"！")
	if data.fish[species]>0: return
	data.fish[species] = c.life.day
	found = 3-data.fish.count(0)
	if found==3: _mark(c,1,data)
	else:
		c.life.souvenirs.cloud_isle = data
		c.play_cue("bell")

func advance(c,dt:float) -> void:
	age += dt
	s.age += dt
	s.frames += 1
	s.flash = maxf(0.,s.flash-dt)
	delay = maxf(0.,delay-dt)
	var w = s.world
	sunset = move_toward(sunset,1. if c.life.minutes>=SUNSET else 0.,dt*.35)
	var dusk := smoothstep(0.,1.,sunset)
	for material in [w.water,w.sky_paint]:
		material.set_shader_parameter("drift",s.age)
		material.set_shader_parameter("dusk",dusk*.97)
	w.sky_paint.set_shader_parameter("sun_direction",Vector3(-.36,.235-.187*dusk,-1.))
	if festival>=0.:
		festival += dt
		if festival>=Sparks.LIFE: festival = -1.
	var twilight := smoothstep(0.,1.37,festival)*(1.-smoothstep(9.3,Sparks.LIFE,festival))
	for material in [w.water,w.sky_paint]: material.set_shader_parameter("night",twilight*.87)
	w.get_node("Key").light_color = Color("fffaf5").lerp(Color("ffac6a"),dusk).lerp(Color("b4a3ff"),twilight)
	w.get_node("Rim").light_color = Color("fff8e9").lerp(Color("ff9965"),dusk)
	match scene:
		"walk": _walk(c,dt)
		"reef": _reef(dt)
		"ice": _ice(c,dt)
		"light": _tower(dt)

func _stand(dt:float,center:Vector3,angle:float,together:bool,photo:bool=false) -> void:
	pair.center = center
	pair.yaw = angle
	pair.clock = s.age
	pair.photo = photo
	pair.pose = 2
	pair.reach = move_toward(pair.reach,1. if together else 0.,dt*1.75)
	pair.together = smoothstep(.32,1.,pair.reach)
	s.hands.sync(pair,s.actors,s.contacts,dt)

func _walk(c,dt:float) -> void:
	var dir:Vector2 = c.axes().normalized()
	if dir!=Vector2.ZERO:
		goal = Vector2.INF
		auto_stop = -1
	if goal!=Vector2.INF:
		dir = at.direction_to(goal)
		at = at.move_toward(goal,4.25*dt)
		if goal==at:
			goal = Vector2.INF
			if auto_stop>=0: c.play_cue("pop")
			auto_stop = -1
	else:
		at = (at+dir*dt*4.25).clamp(Vector2(-17.,-1.94),Vector2(17.,1.94))
	var target := atan2(dir.x,dir.y) if dir.length()>.01 else 0.
	facing = lerp_angle(facing,target,1.-exp(-dt*7.7))
	_stand(dt,Vector3(at.x,0.,at.y),facing,hand)
	var x := clampf(at.x*.94,-14.,14.)
	s._look(Vector3(x+1.3,6.2,12.9+at.y*.63),Vector3(x,2.05,-.75+at.y*.42))

func _ice(c,dt:float) -> void:
	if share>=0.:
		share += dt
		if share>=3.68:
			share = -1.
			exchanged = true
			flipped = not flipped
			_mark(c,0,Book.read(c.life))
	var lift := smoothstep(.0,.91,share)*(1.-smoothstep(2.76,3.64,share))
	for i in 2:
		var side := 2.*i-1.
		var p := Vector3(-14.+side*(1.28-.12*lift),0.,.35)
		s._foot(i,p,-side*(.19+.35*lift),0.,0.)
		var actor = s.actors[i]
		var arm := "L" if i==0 else "R"
		var dir := Vector3(-side*(.63+.44*lift),1.23+.26*lift+.048*sin(s.age*3.+i),.8+.23*lift)
		s.hands._reach(actor,"Arm"+arm,"Grip"+arm,p+dir, .97 if portions>i else .0)
		cones.treats[i].visible = portions>i
		if portions>i:
			var angle := side*(.14+.42*lift)
			var grip:Vector3 = actor.bear.anchor("Grip"+arm).origin
			var to := grip+Vector3(0.,0.,.114)
			if share>=.9 and share<2.95:
				var swap := smoothstep(.9,2.95,share)
				var curve := sin(swap*PI)
				to = to.lerp(Vector3(-28.-to.x,to.y,to.z),swap)+Vector3(0.,.32*curve*side,.31*curve*side)
				angle *= 1.-2.*swap
			var kind:int = orders[1-i] if flipped else orders[i]
			if share>=2.95: kind = orders[i] if flipped else orders[1-i]
			cones.serve(i,kind,to,angle)
	s._look(Vector3(-13.65,3.36,8.6-.46*lift),Vector3(-14.,1.99,0.))

func _reef(dt:float) -> void:
	zoom = move_toward(zoom,1. if watching else 0.,dt*.88)
	if pause>0.:
		pause = maxf(0.,pause-dt)
	elif watching and zoom>.96:
		swim += dt
		if swim>=SWIM:
			swim -= SWIM
			species = (species+1)%3
	boat.drift(s.age)
	boat.discover(species,swim/SWIM)
	var k := smoothstep(0.,1.,zoom)
	s.grip = .94*(1.-k)
	for i in 2:
		s._sit(i,.019*sin(s.age*2.))
		s.actors[i].bear.rotate_joint("Spine",Vector3(2.+k*8.,0,0))
	var from := Vector3(2.3,7.45,11.8).lerp(Vector3(0.,5.32,3.18),k)
	s._look(from,Vector3(0.,.93,1.31).lerp(Vector3(0.,-1.33,2.9),k))

func _tower(dt:float) -> void:
	pulse = maxf(0.,pulse-dt)
	var light := 1. if replies==3 else minf(pulse*5.,1.)
	tower.illuminate(s.age,light)
	sky_show.visible = festival>=0.
	if sky_show.visible: sky_show.show_at(festival)
	_stand(dt,Vector3(0.,0.,.28),0.,true,replies==3)
	var watching_sky := smoothstep(0.,1.37,festival)*(1.-smoothstep(9.3,Sparks.LIFE,festival))
	s._look(Vector3(.68*sin(age*.42),6.36-1.67*watching_sky,15.92),Vector3(0.,2.66,-.4))

func controls(c) -> void:
	MapUI.draw(c,self)
