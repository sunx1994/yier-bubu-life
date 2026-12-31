extends "res://scripts/morning/transit/kit.gd"
## Three independent window boxes. The little ceramic badges use the harvest models.
const Kit = preload("res://scripts/morning/transit/kit.gd")
const SIDES := [-1.,1.]
const GLAZE := ["4ab8a6","f6b44e","ed809d"]
const LIP := ["91dfc1","ffda82","ffb4bd"]
const CREAM := "fff3ce"
const LEAF := "4caa5d"
const LIME := "97d952"
const STEM := "358558"
const SOIL := 1.07
const DEPTH := .86
var _plants:Array[Node3D] = [null,null,null]
var _levels := [0,0,0]

func build(_home:=false) -> void:
	for s:float in SIDES:
		for z:float in [.54,1.18]:
			pad(s*1.96,.35,z,.19,.7,.19,.042,"ba7147")
			pad(s*1.96,.065,z,.205,.13,.205,.034,"975239")
		_box(1.96*s,.247,DEPTH,.14,.107,.65,"d08a4d")
		_part(0,Vector3(1.74*s,.485,1.179),Vector3(.108,.49,.126),"ba7147",-.89*s)
		_part(1,Vector3(1.96*s,.564,1.296),Vector3(.068,.068,.025),"ffcf73")
	pad(0,.568,1.193,4.127,.177,.18,.034,"cb824d")
	pad(0,.71,DEPTH,4.46,.14,.99,.055,"efad64")
	for i in 3:
		_trough(i,(i-1)*1.43)
	_batch()

func _trough(i:int,x:float) -> void:
	pad(x,.911,DEPTH,1.232,.262,.706,.091,GLAZE[i])
	pad(x,1.039,DEPTH,1.304,.084,.781,.041,LIP[i])
	pad(x,1.062,DEPTH,1.175,.044,.653,.022,"764539")
	for j in 18:
		var p := Vector3(x-.506+.202*(j%6)+.038*sin(j*7.),SOIL,.646+.207*floorf(j/6.)+.041*cos(j))
		_part(1,p,Vector3(.093,.027,.072),"a56947" if j%3 else "5c372f")
	pad(x,.904,1.22,.343,.169,.048,.024,CREAM)
	for s:float in SIDES:
		_part(1,Vector3(x+.131*s,.904,1.246),Vector3(.028,.028,.014),"d4904a")
		for j in 3:
			_part(1,Vector3(x+s*(.26+.117*j),.901,1.21),Vector3(.042,.043,.018),LIP[i])
	var badge := fruit(i)
	add_child(badge)
	badge.position = Vector3(x,.904,1.25)
	badge.scale = Vector3(.38,.38,.14) if i==1 else Vector3(.51,.51,.17)
	badge.rotation.z = -.29 if i==1 else .13

func stage(i:int,level:int) -> void:
	if _levels[i]==level: return
	_levels[i] = level
	if _plants[i]:
		_plants[i].free()
		_plants[i] = null
	if level==0: return
	var crop := Kit.new()
	_plants[i] = crop
	add_child(crop)
	crop.position = Vector3((i-1)*1.43,SOIL,DEPTH)
	for j in range(-1,2):
		var base := Vector3(.354*j,0.,.083 if j==0 else -.036)
		if level==1:
			crop._part(1,base,Vector3(.226,.076,.183),"955438")
			crop._part(1,base+Vector3.UP*.065,Vector3(.025,.095,.024),STEM)
			for s:float in SIDES:
				crop._part(1,base+Vector3(.061*s,.112+.013*j*s,0),Vector3(.08,.167,.076),
					LIME if s>0 else LEAF,s*(.98+.15*j))
		else:
			_foliage(crop,i,base,j,level==3)
	crop._batch()

func _foliage(crop:Kit,i:int,base:Vector3,j:int,ripe:bool) -> void:
	var h := (.47 if ripe else .273)-.047*absi(j)
	var stem := base+Vector3.FORWARD*.066
	crop._part(1,stem+Vector3.UP*h*.49,Vector3(.04,h*1.1,.039),STEM)
	for k in range(-2,3):
		var a := k*(.367 if i==1 else .615)+.113*j
		var p := stem+Vector3(.107*sin(a),h*(.73+.23*cos(a)),-.026*cos(k*2.))
		var width:float = [.126,.076,.185][i]
		crop._part(1,p,Vector3(width,.243 if ripe else .203,.098),[LEAF,LIME,STEM,LIME,LEAF][k+2],a)
	for s:float in SIDES:
		crop._part(1,base+Vector3(s*.088,.078,.048),Vector3(.126,.246,.123),LEAF if s<0 else LIME,s*1.14)
	if ripe:
		var pick := fruit(i)
		crop.add_child(pick)
		pick.position = base+Vector3(0,.126 if i==1 else .243+.069*cos(j*2.),.103)
		pick.rotation.z = -.23*j
		pick.scale = Vector3.ONE*(1.37 if i==1 else 1.19)
		if i!=1:
			crop._part(1,base+Vector3(0,pick.position.y+.10,.01),Vector3(.034,.106,.211),STEM)
	if i!=1 and j!=0:
		var center := stem+Vector3(-j*.131,h-.038,.091)
		for k in 5:
			var a := k*TAU/5.
			crop._part(1,center+Vector3(.037*sin(a),.037*cos(a),0),Vector3(.043,.079,.038),
				"ffe36a" if i==0 else CREAM,a)
		crop._part(1,center+Vector3.BACK*.022,Vector3.ONE*.046,"ffab30")

func fruit(i:int) -> Node3D:
	var piece := Kit.new()
	piece.paint = paint
	if i==1:
		piece.surface(_taper(i),Vector3(0,-.041,0),"ff8724")
		for k in range(-1,2):
			piece._part(1,Vector3(k*.032,.124,0),Vector3(.046,.129,.044),LIME if k==0 else LEAF,k*.631)
		for k in 3:
			var z:float = [.096,.083,.057][k]
			piece._part(1,Vector3(.022*cos(k*PI),.025-.049*k,z),Vector3(.054,.013,.013),"ffc563")
	else:
		if i==0:
			piece._part(1,Vector3.ZERO,Vector3(.238,.213,.234),"f6402d")
			piece._part(1,Vector3(-.054,.043,.094),Vector3(.043,.024,.013),"ffb78d",.68)
		else:
			piece.surface(_taper(i),Vector3.ZERO,"ee345b")
			for row in 3:
				for j in range(3-row):
					var a := (j-1.+.5*row)*.844
					var r:float = [.109,.094,.06][row]
					piece._part(1,Vector3(r*sin(a),.045-row*.057,r*cos(a)),Vector3(.017,.027,.017),"ffe392")
		for k in 5:
			var a := k*TAU/5.
			var rot := Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,.26)
			var p := Vector3(.041*sin(a),.103+.011*i,.041*cos(a))
			piece.batches[1].append([Transform3D(rot.scaled_local(Vector3(.052,.024,.106)),p),Color(LEAF)])
		piece._part(1,Vector3(.005,.126,0),Vector3(.029,.073,.028),STEM,.22)
	piece._batch()
	return piece

# Taper a sphere towards its south pole, adjusting the normals with the slope.
# A planter badge, a ripe plant and a picked fruit all share the same mesh.
func _taper(i:int) -> Mesh:
	if not forms.has(i):
		var shape := SphereMesh.new()
		shape.radial_segments = 20
		shape.rings = 14
		var data := shape.surface_get_arrays(0)
		var v:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var n:PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		var width := .157 if i==1 else .199
		var height := .284 if i==1 else .24
		var slope := 1.79 if i==1 else .964
		for k in v.size():
			var p := v[k]
			var r := width*(1.+p.y*slope)
			v[k] = Vector3(p.x*r,p.y*height,p.z*r)
			n[k] = Vector3(p.x*height,p.y*r-width*slope*(p.x*p.x+p.z*p.z),p.z*height).normalized()
		data[Mesh.ARRAY_VERTEX] = v
		data[Mesh.ARRAY_NORMAL] = n
		data[Mesh.ARRAY_TANGENT] = null
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		forms[i] = mesh
	return forms[i]
