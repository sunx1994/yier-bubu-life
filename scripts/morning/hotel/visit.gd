extends Node3D
const Eyelids = preload("res://scripts/morning/rail/eyelids.gd")
const Suite = preload("res://scripts/morning/hotel/suite.gd")
var desk := preload("res://scripts/morning/hotel/inn.gd").new()
var deck := preload("res://scripts/morning/hotel/deck.gd").new()
var rooms := {}
var white:Eyelids
var ocean := ShaderMaterial.new()
var lamps:Array[OmniLight3D] = []
var wardrobe:Array[Node3D] = []
var key:DirectionalLight3D
var daylight:Color
var energy:float
var turn := 0.
var embrace := 0.
var last := ""

func setup(s) -> void:
	add_child(desk)
	desk.make(s.world.font)
	add_child(deck)
	deck.make(s.world.font)
	key = s.world.get_node("Key")
	daylight = key.light_color
	energy = key.light_energy
	white = Eyelids.new(s.actors[0])
	for a in s.actors:
		for hook in a.bear.rig.get_children():
			if hook is BoneAttachment3D and hook.bone_name=="Head" and hook.visible:
				wardrobe.append(hook)
		if a.bear.parts.has("Pack") and a.bear.parts.Pack.visible:
			wardrobe.append(a.bear.parts.Pack)
	for side in [-1.,1.]:
		var lamp := OmniLight3D.new()
		add_child(lamp)
		lamps.append(lamp)
		lamp.light_color = Color("ffb061")
		lamp.omni_range = 5.4
		lamp.position = Vector3(3.46*side,2.12,-1.78)
	var backdrop := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(130,94)
	backdrop.mesh = quad
	backdrop.position = Vector3(0,2.22,-31)
	backdrop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ocean.shader = preload("res://scripts/morning/hotel/horizon.gdshader")
	backdrop.material_override = ocean
	add_child(backdrop)

func leave(s) -> void:
	visible = false
	key.light_color = daylight
	key.light_energy = energy
	white.close(false)
	for item in wardrobe: item.visible = true
	for a in s.actors:
		a.rotation = Vector3.ZERO
		a.apply_light_response(.042,.205,.83,.82)
		for arm in ["ArmL","ArmR"]:
			a.bear.rig.set_bone_pose_scale(a.bear.rig.find_bone(arm),Vector3.ONE)
	last = ""

func _bed(s,r,room) -> void:
	var waking:bool = r.mode=="dawn"
	var e:float = r.elapsed
	var pull := 1.-smoothstep(1.,3.,e)*.38 if waking else smoothstep(.32,2.18,e)
	room.tuck(pull,true)
	white.close(e<.86 if waking else e>2.38)
	s.brown_eyes.close(e<1.54 if waking else e>1.77)
	for i in 2:
		var a = s.actors[i]
		var side := 2.*i-1.
		var breath := sin(2.38*s.age+i*.81)
		s.contacts[i].visible = false
		a.set_walk_pose(0.,0.)
		a.rotation = Vector3(-1.20+.14*(1.-pull),0.,side*.028)
		a.position = Vector3(side*1.11,1.01+.023*breath,.07)
		a.bear.turn_joint("Head",-side*(10.+6.*(1.-pull)+1.42*breath))
		for hand in ["L","R"]:
			var arm:String = "Arm"+hand
			a.bear.rig.set_bone_pose_scale(a.bear.rig.find_bone(arm),Vector3.ONE)
			a.bear.rotate_joint(arm,Vector3(-8.-36.*(1.-pull),0,0))
	var dolly := smoothstep(0.,6.8,e)
	s._look(Vector3(.48-.48*dolly,8.22-.63*dolly,4.21-.39*dolly),Vector3(0,1.43,-1.11))

func _pair(s,r,dt:float) -> void:
	var balcony:bool = deck.visible
	var toward:float = float(balcony and r.seaward)
	var linked:float = float(balcony and r.hold)
	if r.mode!=last:
		turn = toward
		embrace = linked
	turn = move_toward(turn,toward,dt*1.36)
	embrace = move_toward(embrace,linked,dt*1.9)
	var face := smoothstep(0.,1.,turn)
	var hug := smoothstep(0.,1.,embrace)
	for i in 2:
		var a = s.actors[i]
		var side := 2.*i-1.
		var z := .49 if desk.visible else (0. if balcony else 2.24)
		var gap := 1.22-.141*hug if desk.visible or balcony else 1.68
		var spin := 1.-absf(2.*turn-1.)
		var angle := lerpf(.21,PI-.1,face)
		a.rotation = Vector3.ZERO
		s._foot(i,Vector3(side*gap,0,z),-side*angle,turn*1.7,spin)
		a.bear.rotate_joint("Spine",Vector3(0,0,side*hug*4.4*(1.-face*2.)))
		a.bear.turn_joint("Head",-side*(9.+6.*sin(s.age*1.6+i)+hug*4.)*(1.-face*2.))
		for arm in ["ArmL","ArmR"]:
			a.bear.rig.set_bone_pose_scale(a.bear.rig.find_bone(arm),Vector3.ONE)
		if hug>0. and spin<.88:
			var hand := "L" if (i==0)==(face<.5) else "R"
			var goal := Vector3(side*.048,.91+.033*sin(s.age*3.3),.18*(1.-face*2.))
			s.hands._reach(a,"Arm"+hand,"Grip"+hand,goal,hug*(1.-smoothstep(.03,.88,spin)))
	if desk.visible: s._look(Vector3(1.53,3.81,10.73),Vector3(0,2.04,.09))
	elif balcony:
		var dx := .74*sin(.21*minf(r.elapsed,15.))
		s._look(Vector3(dx,2.72,8.92-.43*hug),Vector3(.07,1.68,0.))
	else: s._look(Vector3(1.33,4.32,10.52),Vector3(0,1.54,.62))

func advance(s,dt:float) -> void:
	visible = true
	var r = s.t.stay
	if r.mode in ["dawn","morning"]:
		daylight = Color("fff8f2")
		energy = .31
	s.world.coast.visible = false
	s.world.sea.visible = false
	desk.visible = r.mode=="desk"
	deck.visible = r.mode in ["sunset","morning"]
	var inside := not (desk.visible or deck.visible)
	if inside and not rooms.has(r.room):
		var suite := Suite.new()
		add_child(suite)
		suite.make(s.world.font,r.room)
		rooms[r.room] = suite
	for id in rooms: rooms[id].visible = inside and id==r.room
	var bed:bool = r.mode in ["sleep","dawn"]
	var sunset:float = minf(1.,r.elapsed/r.DUSK) if r.mode=="sunset" else 0.
	var dark := 0.
	if r.mode=="night": dark = .68
	if r.mode=="sleep": dark = .68+.32*smoothstep(.56,3.35,r.elapsed)
	if r.mode=="dawn": dark = .5*(1.-smoothstep(0.,1.83,r.elapsed))
	var warm := float(r.mode in ["sunset","room","night","sleep"])
	ocean.set_shader_parameter("drift",s.age)
	ocean.set_shader_parameter("dusk",warm)
	ocean.set_shader_parameter("night",dark)
	ocean.set_shader_parameter("sun_height",lerpf(6.12,-1.87,sunset))
	key.light_color = daylight.lerp(Color("ffab69"),warm*.74).lerp(Color("aebaff"),dark)
	key.light_energy = energy*(1.-.73*dark)
	for lamp in lamps: lamp.light_energy = dark*.99 if inside else 0.
	for item in wardrobe: item.visible = not bed
	if bed: _bed(s,r,rooms[r.room])
	else:
		white.close(false)
		s.brown_eyes.close(false)
		if inside: rooms[r.room].tuck(.3)
		_pair(s,r,dt)
	last = r.mode
