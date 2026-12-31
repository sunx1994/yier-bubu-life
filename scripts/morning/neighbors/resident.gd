extends "res://scripts/morning/park/parts.gd"
## Local +Z faces the player. Props and expressions live on moving pivots.
const SKIN := ["fff3e7","f5a14d","c68754"]
const CLOTH := ["57b497","426d9e","fff3ce"]
const DARK := "392323"
const PINK := "fd8b83"
const CREAM := "fff3d6"
const GOLD := "ffb323"
const RED := "db5541"
const Plush = preload("res://scripts/bear3d_lab/actor.gd")
var fabrics := {}
var meshes := {}
var species:int
var body := Node3D.new()
var face := Node3D.new()
var eyes := []
var ears := []
var arms := []
var shoes := []
var work := Node3D.new()
var shadow:MeshInstance3D
var stride := 0.
var speed := 0.
var skin:String
var shirt:String

func pivot(parent:Node3D,p:Vector3) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

func oval(parent:Node3D,p:Vector3,d:Vector3,col:String,tilt:=0.) -> MeshInstance3D:
	var n:MeshInstance3D
	if col in [skin,shirt]:
		if not meshes.has(col):
			var sphere := SphereMesh.new()
			sphere.radial_segments = 24
			sphere.rings = 14
			meshes[col] = _velour(sphere.get_mesh_arrays(),col)
		n = piece(parent,meshes[col],p,d,col)
		n.material_override = fabrics[col]
	else: n = round_part(parent,p,d,col)
	n.rotation.z = tilt
	return n

func bead(parent:Node3D,p:Vector3,d:float,col:String) -> MeshInstance3D:
	return oval(parent,p,Vector3.ONE*d,col)

func bar(parent:Node3D,a:Vector3,b:Vector3,w:float,col:String) -> void:
	var n := oval(parent,(a+b)*.5,Vector3(w,(a-b).length()+w*.78,w),col)
	n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func flower(parent:Node3D,p:Vector3,s:float,col:String) -> void:
	for j in 6:
		var t := j*TAU/6.
		oval(parent,p+Vector3(-sin(t),cos(t),0)*s*.31,Vector3(.33,.47,.17)*s,col,t)
	bead(parent,p+Vector3.BACK*.065*s,.36*s,GOLD)

func bell(parent:Node3D) -> void:
	oval(parent,Vector3.UP*.21,Vector3(.18,.19,.09),"aa6321")
	bead(parent,Vector3.ZERO,.42,GOLD)
	oval(parent,Vector3.DOWN*.08,Vector3(.45,.07,.45),"f28c1a")
	bead(parent,Vector3(0,-.074,.196),.074,DARK)
	oval(parent,Vector3(-.069,.08,.18),Vector3(.093,.044,.034),CREAM,.53)
	for side in [-1,1]:
		oval(parent,Vector3(side*.137,.22,.07),Vector3(.3,.16,.1),RED,side*.4)
	bead(parent,Vector3(0,.206,.09),.136,"ff8063")

func bouquet(parent:Node3D) -> void:
	var wrap := CylinderMesh.new()
	wrap.top_radius = .29
	wrap.bottom_radius = .08
	wrap.height = .58
	piece(parent,wrap,Vector3.ZERO,Vector3.ONE,"80c9b5")
	for j in 5:
		var t := TAU*j/5.
		oval(parent,Vector3(sin(t)*.27,.32,cos(t)*.22),Vector3(.15,.46,.14),"418e58",-sin(t)*.73)
		flower(parent,Vector3(sin(t)*.21,.37+.056*cos(j*9.),cos(t)*.2),.31,PINK if j%2 else CREAM)
	flower(parent,Vector3(0,.55,.06),.36,"ffe163")
	oval(parent,Vector3(0,-.06,0),Vector3(.414,.073,.414),RED)

func loaf(parent:Node3D) -> void:
	oval(parent,Vector3.ZERO,Vector3(.36,.82,.35),"db813c")
	for j in 3:
		oval(parent,Vector3(0,.19*(j-1),.17-.019*absf(j-1)),Vector3(.24,.06,.037),"ffce75",-.38)

# Use the same fabric response as the bears, including compression on cream fur.
func _velour(data:Array,col:String) -> ArrayMesh:
	var colors := PackedColorArray()
	colors.resize(data[Mesh.ARRAY_VERTEX].size())
	colors.fill(Color(col).srgb_to_linear())
	data[Mesh.ARRAY_COLOR] = colors
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	if not fabrics.has(col):
		var mat := ShaderMaterial.new()
		mat.shader = Plush.VELOUR_LAB
		mat.set_shader_parameter("nap",Plush.NAP_1024 if col==skin else Plush.NAP_COTTON)
		mat.set_shader_parameter("peak_compress",.79)
		mat.set_shader_parameter("highlight_keep",.86)
		mat.set_shader_parameter("scale_uv",1.6)
		mat.set_shader_parameter("wrap_mix",.2)
		fabrics[col] = mat
	return result

func token(parent:Node3D,taste:int) -> void:
	match species:
		0:
			bar(parent,Vector3.DOWN*.22,Vector3.UP*.264,.046,"499143")
			oval(parent,Vector3(.107,.095,0),Vector3(.323,.131,.061),"71b753",.53)
			flower(parent,Vector3(0,.349,.066),.694,GOLD if taste==0 else PINK)
			if taste==0: bead(parent,Vector3(0,.349,.168),.231,"8c4427")
		1:
			piece(parent,BoxMesh.new(),Vector3.ZERO,Vector3(.616,.433,.071),CREAM)
			piece(parent,BoxMesh.new(),Vector3(.172,.104,.04),Vector3(.118,.131,.022),RED)
			for k in 3: bar(parent,Vector3(-.226,.091-k*.076,.045),Vector3(.062,.091-k*.076,.045),.017,"597786")
			if taste==0: piece(parent,BoxMesh.new(),Vector3(0,-.114,.04),Vector3(.558,.131,.025),"68bcc9")
		2:
			if taste: loaf(parent)
			else:
				bead(parent,Vector3.UP*.098,.517,"d37930")
				for j in 12:
					var a := PI*j/6.
					bead(parent,Vector3(.151*cos(a),.104+.152*sin(a),.219),.088,CREAM)

func build(id:int,period:int) -> void:
	species = id
	skin = SKIN[id]
	shirt = CLOTH[id]
	add_child(body)
	body.add_child(face)
	face.position.y = 1.99
	oval(body,Vector3(0,.86,0),Vector3(1.1,1.26,.92),shirt)
	oval(body,Vector3(0,1.31,0),Vector3(1.09,.24,.94),["ffbd68","fff9e3",RED][id])
	oval(body,Vector3(0,.49,0),Vector3(1.07,.32,.92),["34766d","293c68","9b532e"][id])
	for d in [-1.,1.]:
		var foot := pivot(self,Vector3(d*.282,.39,0))
		oval(foot,Vector3(0,-.116,0),Vector3(.342,.38,.32),skin)
		oval(foot,Vector3(0,-.24,.065),Vector3(.43,.32,.56),["dc6c56","4f3832","995736"][id])
		shoes.append(foot)
		var arm := pivot(body,Vector3(d*.47,1.137,.043))
		oval(arm,Vector3(0,-.203,0),Vector3(.334,.55,.36),shirt)
		oval(arm,Vector3(0,-.379,0),Vector3(.319,.149,.34),CREAM)
		bead(arm,Vector3(0,-.49,0),.31,skin)
		arms.append(arm)
	# A rounded, slightly pear-shaped head, with room below the eyes for cheeks.
	var ball := SphereMesh.new()
	ball.radial_segments = 48
	ball.rings = 28
	var data := ball.get_mesh_arrays()
	var v:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	for j in v.size():
		var q := v[j]*2.
		var radius := 1. - .099*q.y
		v[j] = Vector3(q.x*radius*.92,signf(q.y)*pow(absf(q.y),.89)*.752,q.z*radius*.782)
		normals[j] = Vector3(q.x/.92,q.y/.752+.13,q.z/.782).normalized()
	data[Mesh.ARRAY_VERTEX] = v
	data[Mesh.ARRAY_NORMAL] = normals
	piece(face,_velour(data,skin),Vector3.ZERO,Vector3.ONE,skin).material_override = fabrics[skin]
	for d in [-1.,1.]:
		var ear := pivot(face,Vector3(d*.46,.479,0))
		ears.append(ear)
		match id:
			0:
				oval(ear,Vector3(0,.346,0),Vector3(.388,1.02,.35),skin)
				oval(ear,Vector3(0,.39,.071),Vector3(.235,.755,.24),"ffafa4")
				if d>0: flower(ear,Vector3(.02,.14,.291),.448,"ffd653")
			1:
				for j in 8:
					var s := 1.-j*.096
					oval(ear,Vector3(.16*d,.057*j,0),Vector3(.559*s,.298*s+.11,.469*s),skin)
					if j<6: oval(ear,Vector3(.16*d,.057*j,.122),Vector3(.32*s,.22*s,.291*s),PINK)
				for j in 2:
					oval(face,Vector3(d*.769,.123*j,.401),Vector3(.226,.056,.148),"c26329",d*.24)
			2:
				oval(ear,Vector3(.266*d,-.344,0),Vector3(.54,.99,.62),"734332",d*.23)
				oval(face,Vector3(.352*d,.149,.687),Vector3(.19,.094,.076),CREAM,-d*.17)
		var eye := pivot(face,Vector3(.354*d,-.09,.725))
		eye.rotation.y = d*.285
		oval(eye,Vector3.ZERO,Vector3(.15,.192,.086),DARK)
		bead(eye,Vector3(-.023,.031,.042),.044,"fffbe7")
		eyes.append(eye)
		var blush := oval(face,Vector3(.537*d,-.25,.607),Vector3(.29,.15,.053),PINK if id!=1 else "ffcb76")
		blush.rotation.y = d*.687
		blush.rotation.x = .254
		if id==1:
			for j in 2:
				bar(face,Vector3(d*.659,-.22-j*.055,.53),Vector3(d*.989,-.167-j*.158,.469),.018,"8b4e30")
	if id!=0: oval(face,Vector3(0,-.202,.747),Vector3(.479,.286,.182),"ffedc9")
	var z := .843 if id!=0 else .778
	oval(face,Vector3(0,-.154,z),Vector3(.138,.085,.078) if id!=2 else Vector3(.212,.134,.112),DARK if id!=0 else "c85953")
	for d in [-1.,1.]:
		for j in 5:
			var t := (j-2)*PI*.21
			bar(face,Vector3(d*(.067+.067*sin(t)),-.194-.059*cos(t),z),Vector3(d*(.067+.067*sin(t+.66)),-.194-.059*cos(t+.66),z),.029,DARK)
	match id:
		0:
			oval(body,Vector3(0,.809,.302),Vector3(.792,.916,.372),"f8c286")
			flower(body,Vector3(0,.84,.513),.298,CREAM)
		1:
			oval(face,Vector3(0,.637,.195),Vector3(1.25,.393,1.19),shirt)
			oval(face,Vector3(0,.564,.531),Vector3(1.257,.104,.813),"254366")
			bead(face,Vector3(0,.677,.765),.155,GOLD)
			bar(body,Vector3(-.367,1.319,.376),Vector3(.42,.689,.456),.122,"753e2a")
			piece(body,BoxMesh.new(),Vector3(.442,.664,.363),Vector3(.561,.362,.25),"b06737")
			oval(body,Vector3(.442,.773,.449),Vector3(.643,.279,.19),"df8c46")
			bead(body,Vector3(.44,.717,.531),.093,GOLD)
		2:
			oval(face,Vector3(0,.694,0),Vector3(1.206,.481,1.07),"ffeace")
			for j in 5:
				oval(face,Vector3(.346*sin(j*TAU/5.),.89,.311*cos(j*TAU/5.)),Vector3(.738,.567,.623),"fffbee")
			for j in 3:
				bead(body,Vector3(.138,.711+j*.186,.438),.068,"854731")
			oval(body,Vector3(.247,1.174,.416),Vector3(.212,.452,.117),RED,.679)
	arms[0].add_child(work)
	work.position = Vector3(-.075,-.634,.089)
	work.rotation.x = 1.38
	if period==1 and id!=1:
		cylinder(work,.035,.356,.393,"679fa4" if id==0 else "f5af60")
		cylinder(work,.231,.373,.036,CREAM)
		cylinder(work,.252,.32,.012,"814623")
	elif id==0 and period==0:
		cylinder(work,.061,.385,.351,"42abab")
		bar(work,Vector3(-.1,0,0),Vector3(-.51,.269,0),.088,"318c8f")
		bead(work,Vector3(-.505,.269,0),.14,GOLD)
	elif id==0: bouquet(work)
	elif id==1:
		piece(work,BoxMesh.new(),Vector3.ZERO,Vector3(.59,.389,.07),CREAM)
		for d in [-1.,1.]: bar(work,Vector3(0,-.023,.044),Vector3(d*.286,.17,.044),.022,"d39c65")
		bead(work,Vector3(0,-.015,.05),.104,RED)
	elif period==3:
		piece(work,BoxMesh.new(),Vector3.ZERO,Vector3(.489,.529,.361),"cf8756")
		bar(work,Vector3(0,-.269,.189),Vector3(0,.269,.189),.044,CREAM)
	else: loaf(work)

func animate(t:float,dt:float,target:Vector3,facing:float,attention:float,wave:float,pose:bool) -> void:
	var step := position.distance_to(target)
	if dt<=0.:
		position = target
		rotation.y = facing
		step = 0.
	else:
		position = position.move_toward(target,dt*4.8)
		rotation.y = lerp_angle(rotation.y,facing,1.-exp(-dt*6.))
	speed = move_toward(speed,clampf(step*4.,0.,1.),dt*6.)
	stride += speed*dt*10.
	var breath := sin(t*2.66+species*1.8)
	var busy := (1.-attention)*(.5+.5*sin(t*3.+species))
	body.position.y = .022*breath+.058*absf(sin(stride))*speed
	face.rotation = Vector3(.036*breath+.183*busy,-attention*.091,.045*sin(t*2.03)+.113*wave)
	var blink := smoothstep(.0,.108,absf(fposmod(t+species*.519,3.64)-1.23))
	for i in 2:
		var d := 2.*i-1.
		ears[i].rotation.z = -d*(.246+.084*breath+.13*wave)
		eyes[i].scale.y = .088+.912*blink
		shoes[i].rotation.x = d*sin(stride)*.65*speed
		arms[i].rotation = Vector3(-.167+sin(stride)*d*speed*.51,0,d*.28)
	work.visible = attention<.4 and not pose
	if work.visible:
		arms[0].rotation = Vector3(-1.2-.27*busy,0,-.369-.217*busy)
	elif wave>0.:
		arms[0].rotation = Vector3(-1.59*wave,0,-.3-wave*(1.09+.31*sin(t*14.)))
	if pose: arms[1].rotation = Vector3(-1.247,0,1.07+.3*sin(t*5.4+species))
	shadow.position = position+Vector3.UP*.017
