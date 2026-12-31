extends "res://scripts/morning/transit/kit.gd"
const Kit = preload("res://scripts/morning/transit/kit.gd")
const IVORY := "fff2ce"
const WOOD := "834530"
const ORANGE := "fa8541"
var canvas := Kit.new()
var flame := Kit.new()
var stove := Kit.new()
var skewers := []
var sky := ShaderMaterial.new()
var light := OmniLight3D.new()
var bulbs := StandardMaterial3D.new()
var sparks := []
var strings := Kit.new()
var seats := Kit.new()
var food_corn := true
var hammer := Kit.new()
var peg:MeshInstance3D
var turn := 0.

func pine(x:float,z:float,s:float) -> void:
	_box(x,s,z,.36*s,2.*s,.36*s,WOOD)
	for i in 3:
		var w := (3.26-i*.63)*s
		_part(1,Vector3(x,(1.86+i*1.06)*s,z),Vector3(w,s*2.47,w),["176052","237a61","539e62"][i])

func orb(parent,p:Vector3,r:float,col:String,glow:=false) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = 2.*r
	mesh.radial_segments = 12
	mesh.rings = 6
	var n:MeshInstance3D = parent.surface(mesh,p,col)
	if glow: n.material_override = bulbs
	return n

func make(font:Font) -> void:
	lettering = font
	bulbs.albedo_color = Color("fff8c2")
	bulbs.emission_enabled = true
	bulbs.emission = Color("ffbd56")
	bulbs.emission_energy_multiplier = 1.4
	var backdrop := QuadMesh.new()
	backdrop.size = Vector2(145,96)
	sky.shader = preload("res://scripts/morning/camp/horizon.gdshader")
	var distant := surface(backdrop,Vector3(0,2.18,-34),"ffffff")
	distant.material_override = sky
	distant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_box(0,-.26,4.,35,.47,19.,"97bc64")
	for j in 9:
		_box(0,-.045,j*.82-3.4,12,.088,.809,"cc8952" if j%2==0 else "d79660")
	for side in [-1.,1.]:
		for j in 4:
			pine(side*(6.88+j*1.76),-3.3+.63*j,1.26+sin(j)*.43)
		for j in 45:
			var p := Vector3(side*(4.98+sin(j*4.1)*.91),.11,-4.+j*.16)
			_part(1,p,Vector3(.97,.53,.89),"669949")
			_part(1,p+Vector3(.1,.25,.08),Vector3(.17,.16,.19),[IVORY,"ed8981","ffd849"][j%3])
	# Red checked blanket with a woven fringe.
	pad(0,.03,.25,5.86,.051,3.82,.022,IVORY)
	for j in range(-7,8):
		for i in range(-4,6):
			_box(j*.38,.06,.055+i*.38,.38,.008,.38,["fff5d1","fbab7f","e06c56"][abs(j%2)+abs(i%2)])
	add_child(canvas)
	canvas.position = Vector3(-2.78,.01,-2.6)
	canvas.rotation.y = .24
	add_child(hammer)
	hammer.rod(Vector3(0,-.1,0),Vector3(0,.52,0),.049,"bc753a")
	hammer.pad(0,.51,0,.47,.22,.22,.04,"545b69")
	peg = rod(Vector3(-2.8,0,.8),Vector3(-2.8,.57,.8),.056,"744338")
	tent()
	add_child(strings)
	for side in [-1.,1.]:
		rod(Vector3(side*5.,0,-1.3),Vector3(side*5.,4.74,-1.3),.065,WOOD)
	for j in 20:
		var x := j*.5-5.
		var a := Vector3(x,3.49+.047*x*x,-1.3)
		var b := Vector3(x+.5,3.49+.047*(x+.5)*(x+.5),-1.3)
		strings.rod(a,b,.019,WOOD)
		strings.rod(a,a-Vector3.UP*.13,.025,WOOD)
		orb(strings,a-Vector3.UP*.2,.096,"fff7d2",true)
	# Packed cooler, enamel mugs and two low log seats.
	pad(3.38,.41,-.42,1.21,.82,.89,.13,"398e86")
	pad(3.38,.87,-.42,1.31,.18,.98,.072,IVORY)
	pad(3.38,.71,.042,.26,.27,.075,.03,"edb445")
	for i in 2:
		var x := 3.14+.48*i
		rod(Vector3(x,.97,-.34),Vector3(x,1.28,-.34),.155,["f37752",IVORY][i])
		rod(Vector3(x,1.28,-.34),Vector3(x,1.29,-.34),.119,"793e27")
	add_child(seats)
	for s in [-1.,1.]:
		seats.rod(Vector3(s*.17,.31,0),Vector3(s*2.2,.31,0),.29,WOOD)
		seats.rod(Vector3(s*2.2,.31,0),Vector3(s*2.22,.31,0),.235,"eead74")
	add_child(stove)
	add_child(flame)
	stove.position = Vector3(0,.07,1.14)
	flame.position = stove.position
	for i in 12:
		var a := TAU*i/12.
		_part(1,Vector3(.85*cos(a),.16,1.14+.68*sin(a)),Vector3(.51,.35,.41),["989298","787d8a","b3a7a0"][i%3])
	for s in [-1.,1.]:
		rod(Vector3(-.59,.19,1.14+s*.4),Vector3(.59,.32,1.14-s*.4),.12,WOOD)
		stove.rod(Vector3(.64*s,0,0),Vector3(.64*s,.78,0),.06,"444353")
	stove.pad(0,.76,0,1.89,.14,1.05,.06,"333240")
	for j in range(-7,8): stove.pad(.115*j,.84,0,.044,.046,1.,.014,"9995a1")
	for i in 9:
		var tongue := CylinderMesh.new()
		tongue.top_radius = .018
		tongue.bottom_radius = .225 if i>0 else .32
		tongue.height = .48 if i>0 else .71
		var fire := flame.surface(tongue,Vector3(.29*sin(3.9*i),.43,.23*cos(3.9*i)),["ffb316","ff6415","fff599"][i%3])
		fire.material_override.emission_enabled = true
		fire.material_override.emission = Color(["ff7d08","ff3006","ffb623"][i%3])
	for i in 18: sparks.append(orb(flame,Vector3.ZERO,.025,IVORY,true))
	add_child(light)
	light.position = Vector3(0,1.36,1.95)
	light.light_color = Color("ff9a48")
	light.omni_range = 5.7
	food(true)
	_batch()

func tent() -> void:
	canvas.pad(0,.12,0,4.86,.21,3.53,.09,"235c64")
	for side in [-1.,1.]:
		var roof := canvas.pad(1.19*side,1.68,0,4.08,.135,3.88,.06,ORANGE)
		roof.rotation.z = -side*.92
		for z in [-1.92,1.92]:
			canvas.rod(Vector3(0,3.28,z),Vector3(side*2.52,.04,z),.059,IVORY)
		# One continuous triangular flysheet per side, with a rolled-back entrance.
		for face in [true,false]:
			var z := 1.76 if face else -1.72
			var cloth := SurfaceTool.new()
			cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
			for point in [Vector3(0,3.24,z),Vector3(side*2.42,.13,z),Vector3(side*1.24 if face else 0.,.13,z)]:
				cloth.set_normal(Vector3.BACK)
				cloth.add_vertex(point)
			var flap := canvas.surface(cloth.commit(),Vector3.ZERO,"ffb953" if face else "ce6936")
			flap.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
		canvas.rod(Vector3(0,3.24,1.79),Vector3(side*1.24,.13,1.79),.034,"ffde8d")
		canvas.pad(side*.73,.39,.91,1.35,.33,1.12,.16,"ffdf95")
		canvas.rod(Vector3(side*1.73,1.03,1.68),Vector3(side*2.78,.065,2.34),.02,IVORY)
	canvas.rod(Vector3(0,3.28,-2.),Vector3(0,3.28,2.06),.092,"ae4f36")
	orb(canvas,Vector3(0,2.47,1.71),.17,IVORY,true)
	canvas.rod(Vector3(0,2.47,1.71),Vector3(0,3.32,1.71),.023,WOOD)
	canvas.paw(0,2.83,1.82,.45,IVORY)
	canvas._batch()

func food(corn:bool) -> void:
	for sk in skewers: sk.free()
	skewers.clear()
	food_corn = corn
	for i in 2:
		var sk := Kit.new()
		add_child(sk)
		skewers.append(sk)
		sk.rod(Vector3(-.73,0,0),Vector3(.73,0,0),.023,"c99652")
		for j in 5:
			var x := (j-2)*.156
			if corn:
				for k in 7:
					sk._part(1,Vector3(x,.093*cos(k*.898),.093*sin(k*.898)),Vector3.ONE*.149,"ffcb29" if (j+k)%2 else "ffeb74")
			else:
				sk.pad(x,0,0,.163,.29,.26,.065,["ed5032","a5ce40","f09836"][j%3]).rotation.x = j*.5
		if corn: sk._batch()

func glow(time:float) -> void:
	for j in 9:
		var f := flame.get_child(j)
		f.scale.y = 1.72+.51*sin(time*8.+j*4.)+.33*sin(time*13.+j)
		f.position.y = .23+f.scale.y*.22
		f.rotation.z = .21*sin(j+time*4.)
	for i in sparks.size():
		var t := fposmod(.57*time+i*.371,1.)
		sparks[i].position = Vector3(sin(i*31.+t*7.)*(.16+.34*t),.63+t*(1.86+.62*cos(i)),.26*cos(i*2.+t*3.))
		sparks[i].scale = Vector3.ONE*(1.-t)

const Lids = preload("res://scripts/morning/rail/eyelids.gd")
var eyes := []
var quilt := preload("res://scripts/morning/hotel/suite.gd").new()
var hats := []
var lens_amount := 0.
var tent_side := Kit.new()

func settle(s) -> void:
	add_child(quilt)
	quilt._bed(0)
	quilt._batch()
	quilt.visible = false
	add_child(tent_side)
	for side in [-1.,1.]:
		var wall := tent_side.pad(3.63*side,1.6,-1.,.22,5.88,7.,.086,"ed9048")
		wall.rotation.z = .49*side
		wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tent_side.pad(5.*side,.72,-1.,3.6,.12,8.,.05,"b46940")
		tent_side.pad(side*3.,.45,-1.3,.93,.75,4.74,.29,"f3bb6b")
		tent_side.rod(Vector3(side*2.9,1.2,-3.),Vector3(side*2.9,1.68,-3.),.17,IVORY)
		orb(tent_side,Vector3(side*2.9,1.51,-3.),.23,IVORY,true)
	tent_side.pad(0,1.3,-4.08,8.,4.,.1,.04,"e68c49")
	tent_side.visible = false
	for i in 2:
		var a = s.actors[i]
		a.reparent(self,false)
		s.contacts[i].reparent(self,false)
		eyes.append(Lids.new(a))
		for hook in a.bear.rig.get_children():
			if hook is BoneAttachment3D and hook.bone_name=="Head" and hook.visible: hats.append(hook)
		if a.bear.parts.has("Pack") and a.bear.parts.Pack.visible: hats.append(a.bear.parts.Pack)
	s.chassis.position = position+Vector3(5.74,0,-3.9)
	s.chassis.rotation.y = -.57
	s.chassis.scale = Vector3.ONE*.79

func play(s,n,dt:float) -> void:
	var e:float = n.elapsed
	var time:float = s.age
	var k:String = n.phase
	var building := k in ["pitch","lift","peg","lights"]
	var meal := k in ["grill","cook","share"]
	var sleep := k=="sleep"
	var sunrise := k=="dawn"
	var facing := k in ["wish","stars","dawn"]
	var dark := 0.05 if building else (.38 if meal else 1.)
	var rise := smoothstep(.0,6.,e) if sunrise else 0.
	s.chassis.visible = not sleep

	if sunrise: dark = 1.-rise
	if k=="share": dark = lerpf(.38,1.,smoothstep(1.9,3.8,e))
	var key:DirectionalLight3D = s.scenery.get_node("Key")
	key.shadow_enabled = not sleep
	key.light_color = Color("ffebca").lerp(Color("a2acff"),dark)
	key.light_energy = .39-.25*dark
	s.scenery.get_node("Fill").light_energy = .124-.08*dark
	sky.set_shader_parameter("clock",time)
	sky.set_shader_parameter("night",dark)
	sky.set_shader_parameter("dawn",rise)
	sky.set_shader_parameter("wish",e if k in ["wish","stars"] else 0.)
	quilt.visible = sleep
	tent_side.visible = sleep
	canvas.visible = not sleep
	var stretch := smoothstep(.14,2.46,e) if k=="lift" else (0. if k=="pitch" else 1.)
	canvas.scale.y = .083+.917*stretch
	canvas.position.x = 0. if building else -3.78
	canvas.position.z = -1.58 if building else -2.84
	canvas.rotation.y = 0. if building else .28
	strings.visible = not building or (k=="lights" and e>1.19)
	strings.visible = strings.visible and not sleep and not facing
	seats.visible = k=="fire" or facing
	stove.visible = meal
	flame.visible = not building and not sleep and not sunrise
	flame.scale.y = .44 if meal else .98
	flame.position.z = 2.32 if facing else 1.14
	light.light_energy = (.92+.076*sin(time*10.)) if flame.visible else (.52 if sleep else .24)
	if food_corn!=n.corn: food(n.corn)
	glow(time)
	for item in hats: item.visible = not sleep
	hammer.visible = k=="lights" and e<1.88
	peg.visible = building
	peg.position.y = .31-.37*(smoothstep(.1,1.58,e) if k=="lights" else 0.)
	turn = move_toward(turn,1. if facing and s.t.close else 0.,dt*1.3)
	for i in 2:
		var a = s.actors[i]
		var side := i*2.-1.
		var beat := time*2.4+i
		var body := .019*sin(beat)
		var helper := smoothstep(.13,1.44,e) if k=="share" else 0.
		var seated:bool = seats.visible
		var pose := Vector3(side*(1.09 if seated else (1.96 if building else 1.14)),(.38 if seated else .07)+body,.19 if building else -.04)
		s.contacts[i].visible = not seated and not sleep
		s.contacts[i].position = Vector3(pose.x,.072,pose.z)
		a.position = pose
		a.rotation = Vector3(0.,lerpf(PI,TAU-side*.19,smoothstep(0.,1.,turn)) if facing else -side*(.57 if building else .29),0.)
		if facing:
			a.position.x -= side*.094
			a.rotation.z = side*.059
		if k=="lights" and i==0:
			a.rotation.y = -.64
			a.position.y -= .11
			a.rotation.z = .17
		a.scale = Vector3.ONE*(1. if sleep else .88)
		a.reset_joints()
		eyes[i].close(sleep and e>1.54+.39*i)
		var b = a.bear
		b.rotate_joint("Spine",Vector3(2.*sin(beat),0,side*(2.6 if facing else 1.)))
		b.turn_joint("Head",-side*(9.+6.*cos(beat*.64)))
		var sk = skewers[i]
		sk.visible = meal
		sk.position = Vector3(side*.51,1.011+.012*sin(beat),1.16)
		sk.rotation = Vector3(smoothstep(.04,.53,e)*PI if n.flipped else 0.,side*(1.42-.85*helper),side*.43*helper)
		if sleep:
			a.rotation = Vector3(-1.2,0,side*.028)
			a.position = Vector3(side*1.11,1.01+body,.07)
		for limb in ["L","R"]:
			var arm:String = "Arm"+limb
			var sign_side := 1. if limb=="L" else -1.
			b.rig.set_bone_pose_scale(b.rig.find_bone(arm),Vector3.ONE)
			b.bend_leg(limb,84. if seated else 0.,44. if seated else 0.)
			b.rotate_joint(arm,Vector3(-22.,0,0))
			if sleep: continue
			var goal := pose+Vector3(sign_side*.45,.93,.63)
			if building:
				goal = Vector3(side*(1.37+sign_side*.13),.86+stretch*.66+.27*sin(beat),.43)
				if k=="lights":
					goal.y = .64+.33*absf(sin(e*6.))
					if i==0: goal.x = -2.72
			elif meal:
				goal = Vector3(side*.73,.89+.09*helper,.68)
			elif facing: goal = Vector3(side*.21,1.08,-.09)
			if sign_side==-side or building or k=="fire": s.hands._reach(a,arm,"Grip"+limb,to_global(goal),.94)
		if hammer.visible and i==0:
			hammer.position = to_local(b.anchor("GripR").origin)
			hammer.rotation.z = 2.23+.68*sin(e*8.)
		if meal:
			var paw := to_local(b.anchor("GripL" if i==0 else "GripR").origin)
			var axis := Vector3(-side*.22,.91,.21).normalized()
			sk.position = sk.position.lerp(paw+axis*.46,helper)
			if helper>0.: sk.basis = sk.basis.slerp(Basis(Quaternion(Vector3.RIGHT,axis)),helper)

	lens_amount = move_toward(lens_amount,float(s.t.close),dt*1.6)
	var eye := Vector3(.48*sin(.36*time),3.3,10.88)
	var focus := Vector3(0,1.37,0)
	if building: eye = Vector3(.47*sin(time*.54),3.12,11.25)
	elif meal: eye = Vector3(1.14*sin(time*.44),3.06,8.39)
	elif k=="fire": eye = Vector3(.56*sin(.46*time),2.24,9.38)
	elif facing:
		eye = Vector3(.29*sin(.43*time),1.64,9.46)
		focus.y = 2.18 if sunrise else 2.46
		if sunrise: eye.y = 2.13
		focus.y -= .35*turn
	if sleep:
		quilt.tuck(smoothstep(.5,2.18,e),true)
		eye = Vector3(.34,8.31-.1*e,4.33)
		focus = Vector3(0,1.46,-1.14)
	else:
		eye += Vector3(-1.18,.42,-1.55)*lens_amount
	s.camera.fov = 34.
	s.camera.look_at_from_position(to_global(eye),to_global(focus))
	s.fade = maxf(1.-smoothstep(0.,.57,e),smoothstep(5.68,6.48,e) if sleep else 0.) if k in ["pitch","sleep","dawn","fire","grill","wish"] else 0.
