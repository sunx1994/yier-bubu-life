extends "res://scripts/morning/park/parts.gd"
## Feet on Y=0, nose toward +Z. All posing is local to the actor.
const Plush = preload("res://scripts/bear3d_lab/actor.gd")
const Stage = preload("res://scripts/morning/ride/stage.gd")
const MILK := "fff4dd"
const INK := "372127"
const PINK := "ff9991"
const TOAST := "bd6031"
const GOLD := "ffb630"
var cat:bool
var coat:String
var fabric := ShaderMaterial.new()
var balls := {}
var trunk:Node3D
var head:Node3D
var bib:Node3D
var tongue:Node3D
var shade:MeshInstance3D
var ears:Array[Node3D] = []
var eyes:Array[Node3D] = []
var lids:Array[Node3D] = []
var legs:Array[Node3D] = []
var paws:Array[Node3D] = []
var tail:Array[MeshInstance3D] = []

func pivot(parent:Node3D,p:Vector3) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = p
	return node

# Dye the fleece itself so markings follow the curved surface even in profile.
func fleece(col:String,shape:="") -> ArrayMesh:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 72 if shape=="head" else 32
	sphere.rings = 48 if shape=="head" else 18
	var data := sphere.get_mesh_arrays()
	var v:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var colors := PackedColorArray()
	var base := Color(col).srgb_to_linear()
	var white := Color(MILK).srgb_to_linear()
	var stripe := Color("ce6229").srgb_to_linear()
	for i in v.size():
		var q := v[i]*2.
		var x := absf(q.x)
		var dye := base
		var taper := 0.
		match shape:
			"head":
				taper = .112
				var ridge := .058 if cat else .021
				var mask := ridge-(.55 if cat else .30)*smoothstep(.01,.84,x)
				if cat:
					var bars := minf(x+maxf(.45-q.y,0.),absf(x-.266+.118*q.y)+maxf(.54-q.y,0.))
					var cheeks := absf(absf(q.y-.39*(x-.82))-.115)+maxf(.82-x,0.)
					dye = dye.lerp(stripe,1.-smoothstep(.036,.092,minf(bars,cheeks)))
				var blaze := smoothstep(-.06,.035,mask-q.y)*smoothstep(-.12,.46,q.z)
				dye = dye.lerp(white,maxf(blaze,smoothstep(.53,.68,-q.y)))
			"body":
				if cat:
					var bands := absf(fposmod(q.z+.045*q.y+.2,.4)-.2)
					dye = dye.lerp(stripe,(1.-smoothstep(.048,.118,bands))*smoothstep(-.04,.49,q.y))
				dye = dye.lerp(white,smoothstep(.22,.35,-q.y+.54*q.z))
			"ear": taper = .68 if cat else .25
			"nose": taper = -.34
		v[i] *= Vector3(1.-taper*q.y,1.,1.-taper*q.y)
		normals[i] = (q+Vector3.UP*taper*(1.-q.y*q.y)).normalized()
		colors.append(dye)
	data[Mesh.ARRAY_VERTEX] = v
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return mesh

func fur(parent:Node3D,p:Vector3,d:Vector3,col:String,shape:="",tilt:=0.) -> MeshInstance3D:
	var key := col+shape
	if not balls.has(key): balls[key] = fleece(col,shape)
	var n := piece(parent,balls[key],p,d,col)
	n.material_override = fabric
	n.rotation.z = tilt
	return n

func stitch(parent:Node3D,a:Vector3,b:Vector3,w:float,col:String) -> void:
	var n := round_part(parent,a.lerp(b,.5),Vector3(w,a.distance_to(b)+w*.85,w),col)
	n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func build(kind:String) -> void:
	cat = kind=="cat"
	coat = "f59b45" if cat else "efb664"
	fabric.shader = Plush.VELOUR_LAB
	fabric.set_shader_parameter("nap",Plush.NAP_1024)
	fabric.set_shader_parameter("peak_compress",.76)
	fabric.set_shader_parameter("highlight_keep",.83)
	fabric.set_shader_parameter("scale_uv",.86)
	fabric.set_shader_parameter("wrap_mix",.26)
	shade = Stage.contact(Vector2(1.13,1.52))
	shade.position = Vector3(0,.012,-.045)
	add_child(shade)
	trunk = pivot(self,Vector3.ZERO)
	fur(trunk,Vector3(0,.331,-.101),Vector3(.58,.533,.803),coat,"body")
	fur(trunk,Vector3(0,.362,.129),Vector3(.483,.49,.435),MILK)
	head = pivot(trunk,Vector3.ZERO)
	fur(head,Vector3.ZERO,Vector3(.785,.63,.646),coat,"head")
	for side in [-1.,1.]:
		_side(side)
		_leg(side,true)
		_leg(side,false)
	_muzzle()
	_collar()
	for i in 9:
		var col := MILK if i>=7 else TOAST if cat and i%3==2 else coat
		var size := .134 if cat else .133+.058*sin(i*.38)
		tail.append(fur(trunk,Vector3.ZERO,Vector3(size,size+.082,size),col))
	pose("idle",0.,0.)

func _side(s:float) -> void:
	var ear := pivot(head,Vector3(s*.211,.133,.006))
	ears.append(ear)
	if cat:
		fur(ear,Vector3(0,.099,0),Vector3(.24,.362,.18),coat,"ear")
		fur(ear,Vector3(0,.109,.045),Vector3(.148,.253,.112),PINK,"ear")
		for k in 2:
			stitch(head,Vector3(.247*s,-.103-.036*k,.239),Vector3(.481*s,-.083-.093*k,.216),.01,"85452d")
	else:
		fur(ear,Vector3(.141*s,-.111,.015),Vector3(.222,.464,.347),"ae5b32","ear")
		fur(head,Vector3(s*.14,.087,.283),Vector3(.087,.041,.04),MILK,"",-.21*s).rotation.y = s*.32
		fur(head,Vector3(s*.035,.298,-.008),Vector3(.085,.124,.097),coat,"",-.67*s)
	var cheek := fur(head,Vector3(.23*s,-.094,.257),Vector3(.137,.071,.041),PINK)
	cheek.rotation = Vector3(.235,.52*s,.08*s)
	var orbit := pivot(head,Vector3(.149*s,-.025,.303))
	orbit.rotation.y = .327*s
	var eye := pivot(orbit,Vector3.ZERO)
	eyes.append(eye)
	round_part(eye,Vector3.ZERO,Vector3(.096,.116,.049),INK)
	round_part(eye,Vector3(0,-.028,.018),Vector3(.061,.042,.013),"87502e")
	round_part(eye,Vector3(-.014,.019,.022),Vector3.ONE*.029,"fffff8")
	round_part(eye,Vector3(.017,-.026,.026),Vector3.ONE*.013,MILK)
	var lid := pivot(orbit,Vector3.ZERO)
	lids.append(lid)
	for i in 4:
		var x := (i-2)*.021
		stitch(lid,Vector3(x,.006-8.*x*x,.01),Vector3(x+.021,.006-8.*(x+.021)*(x+.021),.01),.014,INK)

func _muzzle() -> void:
	var snout := pivot(head,Vector3(0,-.078,.305 if cat else .32))
	if not cat: snout.scale *= 1.23
	for side in [-1.,1.]:
		fur(snout,Vector3(.042*side,-.019,0),Vector3(.16,.112,.107),MILK)
		for i in 4:
			var a := -1.36+i*.647
			var start := Vector3(side*.036*(1.+sin(a)),-.017-.027*cos(a),.054)
			var end := Vector3(side*.036*(1.+sin(a+.647)),-.017-.027*cos(a+.647),.054)
			stitch(snout,start,end,.013,INK)
	fur(snout,Vector3(0,.001,.058),Vector3(.071,.052,.045),"bc4f45" if cat else INK,"nose")
	round_part(snout,Vector3(-.008,.009,.079),Vector3(.019,.009,.006),"ffdebc")
	tongue = pivot(snout,Vector3(0,-.035,.048))
	round_part(tongue,Vector3(0,-.02,0),Vector3(.055,.073,.021),"fa696b")

func _collar() -> void:
	bib = pivot(trunk,Vector3(0,.322,.124))
	fur(bib,Vector3.ZERO,Vector3(.509,.118,.488),"dc4943" if cat else "208e92")
	round_part(bib,Vector3(0,-.028,.249),Vector3(.032,.067,.028),GOLD)
	if cat:
		round_part(bib,Vector3(0,-.078,.261),Vector3.ONE*.112,GOLD)
		round_part(bib,Vector3(0,-.087,.315),Vector3.ONE*.024,INK)
		round_part(bib,Vector3(-.02,-.054,.309),Vector3(.025,.013,.012),MILK)
	else:
		stitch(bib,Vector3(-.056,-.075,.262),Vector3(.056,-.075,.262),.052,GOLD)
		for x in [-.052,.052]:
			for y in [-.096,-.054]:
				round_part(bib,Vector3(x,y,.264),Vector3.ONE*.055,GOLD)

func _leg(s:float,front:bool) -> void:
	var leg := pivot(self,Vector3(.153*s,.302,.183 if front else -.329))
	legs.append(leg)
	fur(leg,Vector3(0,-.085,0),Vector3(.205,.329,.208),coat)
	var paw := pivot(leg,Vector3(0,-.221,.038))
	paws.append(paw)
	fur(paw,Vector3.ZERO,Vector3(.219,.166,.239),MILK)
	fur(paw,Vector3(0,-.079,-.023),Vector3(.109,.026,.082),PINK)
	for i in 3:
		var d := i-1
		fur(paw,Vector3(d*.05,-.065,.056-.015*absf(d)),Vector3(.042,.03,.048),PINK)

func pose(action:String,age:float,t:float) -> void:
	var nap := smoothstep(.0,1.12,t) if action=="sleep" else 0.
	var pat := smoothstep(0.,.28,t) if action=="pet" else 0.
	var greet := smoothstep(0.,.31,t) if action=="hello" else 0.
	var walk := 1. if action=="walk" else 0.
	var eat := smoothstep(0.,.41,t) if action=="eat" else 0.
	var nibble := eat*sin(10.9*t)
	var beat := fposmod(t,.85)
	var leap := clampf((beat-.138)/.544,0.,1.) if action=="play" else 0.
	var jump := 4.*leap*(1.-leap)
	var crouch := maxf(0.,sin(beat*PI/.138)) if action=="play" and beat<.138 else 0.
	var stride := age*11.3
	var breath := lerpf(sin(age*3.04),sin(age*1.93),nap)
	var bounce := .014*absf(cos(stride))*walk+.008*breath
	var lift := .322*jump
	var height := lift+bounce-.052*crouch-.071*nap-.023*eat
	trunk.position = Vector3(.067*nap,height,0)
	trunk.rotation.y = -.42*nap
	trunk.scale.y = 1.-.11*nap-.042*crouch
	shade.scale = Vector3.ONE*(1.-.22*jump+.12*nap)
	head.position = Vector3(-.085*nap+.051*pat,.664-.203*nap-.169*eat+.022*nibble-.033*pat,.205+.15*eat+.045*nap)
	var perk := (1.-nap)*(1.-eat)
	head.rotation = Vector3(-.094-.024*breath+.9*eat-.074*nibble-.137*jump-.093*pat,
		.139*sin(age*1.58)*perk-.21*pat+.331*nap,
		.058*sin(age*2.37)*perk-.26*pat+.224*greet-.138*nap)
	bib.rotation.z = .028*breath+.13*walk*sin(stride)+.116*jump
	bib.visible = nap<.6
	tongue.visible = nap<.1 and pat<.2 and eat<.08 and (not cat or jump>.2)
	tongue.scale.y = 1.+.107*sin(age*10.)
	var blink := smoothstep(0.,.105,absf(fposmod(age,3.48)-1.51))
	var smile := maxf(pat,maxf(nap,jump))
	for i in 2:
		var side := 2.*i-1.
		var flick := pow(maxf(0.,sin(2.6*age+side)),18.)
		ears[i].rotation.z = side*(-.32+.101*flick-.14*nap if cat else .16+.37*jump+.085*walk*sin(stride))
		ears[i].rotation.x = .12*flick-.124*jump-.21*eat
		eyes[i].visible = smile<.53
		eyes[i].scale.y = maxf(.08,blink*(1.-smile))
		lids[i].visible = smile>=.53
	for i in 4:
		var front := i%2==0
		# Diagonally opposite feet share a beat. Lift only on the return stroke.
		var phase := stride if i==0 or i==3 else stride+PI
		var step := .45*sin(phase)*walk
		var sole := .221*(cos(step)-1.)+.038*sin(step)+.062*maxf(-cos(phase),0.)*walk
		var wave := greet if i==0 else 0.
		legs[i].position.y = .302+lift-.038*nap+sole
		legs[i].rotation.x = step+(-.76 if front else .49)*jump-1.54*wave-.48*nap
		legs[i].rotation.z = -wave*(.83+.164*sin(t*9.))
		paws[i].rotation.x = -step-.59*jump-.58*wave+.49*nap
	_wag(age,nap,greet+jump+pat)

func _wag(age:float,nap:float,excited:float) -> void:
	var p := Vector3(0,.384-.143*nap,-.41)
	for i in tail.size():
		var u := i*.125
		var sway := sin(age*(3.14 if cat else 7.6)-u*.85)
		var yaw := lerpf(1.03+sway*((.47 if cat else .93)+excited*.39),1.73+u*1.88,nap)
		var curve := .29+u*.97+(.94*pow(u,5.) if cat else .0)
		var rise := lerpf(curve+.12*sway,-.26+.24*u,nap)
		var dir := Vector3(sin(yaw)*cos(rise),sin(rise),-cos(yaw)*cos(rise))
		tail[i].position = p+.038*dir
		tail[i].quaternion = Quaternion(Vector3.UP,dir)
		p += .076*dir
