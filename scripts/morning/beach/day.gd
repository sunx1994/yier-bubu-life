extends "res://scripts/morning/beach/strand.gd"
## Only first finds enter the pair save. The sand and picnic live on the viewport.
const Book = preload("res://scripts/morning/gifts/book.gd")
const Props = preload("res://scripts/morning/beach/props.gd")
const BeachPanel = preload("res://scripts/morning/beach/panel.gd")
const FINDS := [Vector2(-7.45,.04),Vector2(-3.65,-1.24),Vector2(.15,.03)]
const FORT := Vector2(4.66,.05)
const BREAK := Vector2(.44,-2.24)
const MAT := Vector2(11.65,.32)
const PLACES := {"castle":FORT,"splash":BREAK,"picnic":MAT}
const DURATIONS := {"shell":1.87,"castle":1.31,"splash":1.14,"picnic":3.05}
var pos:Vector2 = FINDS[0]
var destination := pos
var input_dir := Vector2.ZERO
var moving := false
var pace := 0.
var yaw := 0.
var walked := 0.
var stride := 0.
var last_step := 0.
var holding := true
var wide := false
var zoom := 0.
var grip := 0.
var seat := 0.
var clock := 0.
var crest := 0.
var act := ""
var elapsed := 0.
var picked := -1
var found := [false,false,false]
var level := 0
var high := false
var wins := 0
var jumps := 0
var bites := 0
var shells:Array[Node3D] = []
var tower:Node3D
var mat:Node3D
var slices:Array[Node3D] = []
var plates:Array[Node3D] = []

func setup() -> void:
	build_sand()
	mat = Props.picnic()
	mat.position = _at(MAT)
	add_child(mat)
	plates = [mat.get_node("LeftSlice"),mat.get_node("RightSlice")]
	for i in 2:
		var wedge := Props.slice()
		add_child(wedge)
		slices.append(wedge)
	for i in FINDS.size():
		var shell := Props.shell(i)
		add_child(shell)
		shells.append(shell)
		shell.position = _at(FINDS[i])+Vector3(0,0,1.16)
	_castle()

func _at(v:Vector2) -> Vector3:
	return Vector3(v.x,0.,v.y)

func _castle() -> void:
	if tower: tower.free()
	tower = Props.castle(level)
	add_child(tower)
	tower.position = _at(FORT)+Vector3.BACK*1.53

func nearest(p:Vector2) -> int:
	var best := -1
	for i in FINDS.size():
		if not found[i] and (best<0 or p.distance_squared_to(FINDS[i])<p.distance_squared_to(FINDS[best])): best = i
	return best

func spot() -> String:
	if pos.distance_to(MAT)<.36: return "picnic"
	if pos.distance_to(FORT)<.65: return "castle"
	var n := nearest(pos)
	if n>=0 and pos.distance_to(FINDS[n])<.81: return "shell"
	if pos.y<=-1.87: return "splash"
	return ""

func route(place:String) -> void:
	if place=="shell":
		var n := nearest(pos)
		if n==-1: return
		destination = FINDS[n]
	elif PLACES.has(place): destination = PLACES[place]
	moving = destination.distance_to(pos)>.001

func command(action:String,c) -> void:
	if action=="view": wide = not wide
	elif action=="hand": holding = not holding
	elif act!="": return
	elif action=="go":
		if moving or input_dir!=Vector2.ZERO: return
		var here := spot()
		if here=="" or (here=="castle" and level==3):
			route("shell" if here=="" and nearest(pos)>=0 else ("castle" if level<3 else "picnic"))
			return
		act = here
		elapsed = 0.
		match act:
			"shell":
				picked = nearest(pos)
				found[picked] = true
				Book.collect(c.life,picked)
				var keepsake := Props.shell(picked)
				keepsake.position = Vector3(1.57+.46*picked,.048,.64+.14*(picked%2))
				keepsake.scale = Vector3.ONE*.64
				mat.add_child(keepsake)
			"splash":
				high = crest>=-1.81
				jump_origin = _at(pos)
				jumps += 1
				if high: wins += 1
			"picnic": bites += 1
	else: route(action)
	c.play_cue("bell" if act=="shell" else "tap")

func _limit(p:Vector2) -> Vector2:
	# Keep the pair behind the towers and the lunch tray.
	p = p.clamp(Vector2(-9.,-2.78),Vector2(12.39,3.35))
	if p.x>1.65: p.y = minf(p.y,.32+maxf(0.,3.36-p.x))
	return p

func point(cam:Camera3D,screen:Vector2) -> void:
	if act!="" or screen.y<85 or screen.y>599: return
	var hit = Plane(Vector3.UP,0.).intersects_ray(cam.project_ray_origin(screen),cam.project_ray_normal(screen))
	if hit==null: return
	var target := Vector2(hit.x,hit.z)
	destination = _limit(target)
	for i in FINDS.size():
		if not found[i] and target.distance_to(FINDS[i]+Vector2.DOWN*1.16)<.92:
			destination = FINDS[i]
	if target.distance_to(FORT+Vector2.DOWN*1.4)<1.68: destination = FORT
	if target.distance_to(MAT)<2.06: destination = MAT
	moving = destination.distance_to(pos)>.001

func _walk(dt:float) -> void:
	var prior := pos
	if act=="":
		if input_dir!=Vector2.ZERO:
			destination = _limit(pos+input_dir.normalized()*dt*3.9)
		pos = _limit(pos.move_toward(destination,dt*3.9))
	var diff := pos-prior
	moving = pos.distance_to(destination)>.001
	pace = move_toward(pace,1. if diff.length()>.001 else 0.,dt*6.)
	if diff.length()>.001:
		# Face three quarters down the beach so the far bear stays in view.
		# Back into the shallows without swapping sides or crossing the castle.
		var turn := atan2(diff.x,absf(diff.y))*.65
		yaw = lerpf(yaw,turn,1.-exp(-dt*10.))
		walked += diff.length()
		stride += diff.length()*(-1. if diff.y < -absf(diff.x) else 1.)
		if walked-last_step>.62:
			last_step = walked
			tracks(pos,yaw)
	else: yaw = lerp_angle(yaw,0.,1.-exp(-dt*8.))
	seat = move_toward(seat,1. if spot()=="picnic" and not moving else 0.,dt*2.4)
	grip = move_toward(grip,1. if holding and act in ["","splash"] else 0.,dt*5.)

func _pose(s,i:int) -> void:
	var side := 2.*i-1.
	var a = s.actors[i]
	var b = a.bear
	var arm := "L" if i==0 else "R"
	var jump := sin(PI*clampf((elapsed-.04)/.46,0.,1.)) if act=="splash" else 0.
	var h := jump*(.81 if high else .49)
	var across := Basis(Vector3.UP,yaw*.43).x
	var base := _at(pos)+across*side*(1.2-.098*grip)
	var work := 0.
	if act=="castle": work = sin(PI*clampf((elapsed-i*.13)/.87,0.,1.))
	if act=="shell" and picked%2==i: work = sin(PI*clampf(elapsed/.81,0.,1.))
	var lean := smoothstep(0.,1.,seat)
	var foot := base+Vector3.UP*(h-.22*work-.18*lean)
	s._foot(i,foot,yaw-side*(.12+.24*work)*(1.-pace),stride+i*.13,pace)
	s.contacts[i].position = base+Vector3.UP*(.015+.036*lean)
	for hand in ["L","R"]:
		b.rig.set_bone_pose_scale(b.rig.find_bone("Arm"+hand),Vector3.ONE)
		if lean+jump+work>0.:
			b.bend_leg(hand,lean*91.+work*41.+jump*32.,lean*36.+work*48.+jump*41.)
			b.rotate_joint("Arm"+hand,Vector3(-18.*lean,-side*jump*8.,jump*(57. if hand=="L" else -57.)))
	if work>0.: b.rotate_joint("Spine",Vector3(32.*work,0.,-side*7.*work))
	if act=="picnic": b.rotate_joint("Spine",Vector3(4.+3.*sin(11.*elapsed+i),0.,-side*3.))
	if grip>0.:
		var goal := _at(pos)+across*side*.048+Vector3.UP*(.91+h+.032*sin(clock*3.7)-lean*.17)+across.cross(Vector3.UP)*.17
		s.hands._reach(a,"Arm"+arm,"Grip"+arm,goal,grip)
	if act=="castle":
		s.hands._reach(a,"Arm"+arm,"Grip"+arm,base+Vector3(-side*.48,.21,.99),work)
	if act=="shell" and picked%2==i:
		var lift := smoothstep(.32,.86,elapsed)
		var strength := smoothstep(.04,.27,elapsed)*(1.-smoothstep(1.58,1.87,elapsed))
		s.hands._reach(a,"Arm"+arm,"Grip"+arm,base+Vector3(-side*.68,.18+lift*1.05,.86),strength)
		var item := shells[picked]
		var start:Vector3 = _at(FINDS[picked])+Vector3.BACK*1.16
		var palm:Vector3 = b.anchor("Grip"+arm).origin+Vector3(-side*.14,-.085,.18)
		item.position = start.lerp(palm,smoothstep(.22,.48,elapsed))
		item.rotation.x = .56*lift
		item.scale = Vector3.ONE*(1.+.34*lift)*(1.-.97*smoothstep(1.61,1.87,elapsed))
	var taking := act=="picnic"
	slices[i].visible = taking
	plates[i].visible = not taking
	if taking:
		var u := elapsed-.17*i
		var toast := smoothstep(0.,.69,u)
		var bite := smoothstep(.98,1.54,u)*(1.-smoothstep(2.29,2.67,u))
		var goal := base+Vector3(-side*(.79-.37*bite),.34+toast*.44+bite*.32,.93)
		s.hands._reach(a,"Arm"+arm,"Grip"+arm,goal,toast)
		var palm:Vector3 = b.anchor("Grip"+arm).origin+Vector3(-side*.07,.12,.19+.38*bite)
		slices[i].position = plates[i].global_position.lerp(palm,toast)
		slices[i].rotation.z = side*.18*sin(u*5.)
		slices[i].scale = Vector3.ONE*(1.-.98*smoothstep(2.,2.8,u))

func advance(s,dt:float) -> void:
	clock += dt
	crest = -2.18+.67*cos(clock*2.62)
	tide.set_shader_parameter("clock",clock)
	tide.set_shader_parameter("crest",crest)
	if act!="":
		var prev := elapsed
		elapsed += dt
		if act=="castle" and prev<.51 and elapsed>=.51:
			level += 1
			_castle()
		if elapsed>=DURATIONS[act]: act = ""
	_walk(dt)
	if act=="castle" and elapsed>=.51:
		tower.scale.y = .08+.92*smoothstep(.51,.92,elapsed)+.072*sin(PI*clampf((elapsed-.89)/.36,0.,1.))
	for i in shells.size(): shells[i].visible = not found[i] or (act=="shell" and picked==i)
	spray(elapsed if act=="splash" else -1.,high)
	for i in 2: _pose(s,i)
	zoom = move_toward(zoom,1. if wide else 0.,dt*1.5)
	var fort := 1.-smoothstep(.68,2.91,pos.distance_to(FORT))
	var surf := 1.-smoothstep(-2.16,-1.38,pos.y)
	var focus := _at(pos)+Vector3(0,1.39-.22*seat-.19*fort+.41*surf,.54)
	var near := Vector3(.68,2.42+.52*seat+.31*surf,8.22+1.56*fort+.36*seat+.66*surf)
	var offset := near.lerp(Vector3(1.82,4.47,12.67),smoothstep(0.,1.,zoom))
	s._look(focus+offset,focus)

func controls(c,s) -> void:
	BeachPanel.draw(c,s,self)
