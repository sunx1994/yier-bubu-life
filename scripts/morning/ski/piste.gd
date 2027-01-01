extends "res://scripts/morning/villa/model.gd"
const ICE := "f1faff"
const NAVY := "214762"
const CORAL := "e94c3b"
var lift:Node3D
var firs := []
var fruit := []
var flags := []
var s

func pine(x:float,y:float,z:float,k:float) -> void:
	_box(x,y+.63*k,z,.34*k,1.51*k,.34*k,WOOD)
	for j in 3:
		var r := k*(1.65-.32*j)
		var pos := Vector3(x,y+k*(2.01+j*1.16),z)
		firs.append([pos,Vector3(r,2.62*k,r),"186362" if j!=1 else "286f73"])
		firs.append([pos+Vector3.UP*.34*k,Vector3(.95*r,2.36*k,.95*r),"cee3f1"])

func bake() -> void:
	var cone := CylinderMesh.new()
	cone.radial_segments = 12
	cone.top_radius = 0.
	cone.bottom_radius = 1.
	cone.height = 1.
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = cone
	mm.instance_count = firs.size()
	for j in firs.size():
		var a = firs[j]
		mm.set_instance_transform(j,Transform3D(Basis.IDENTITY.scaled(a[1]),a[0]))
		mm.set_instance_color(j,Color(a[2]))
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	var trees := MultiMeshInstance3D.new()
	trees.multimesh = mm
	trees.material_override = mat
	add_child(trees)
	_batch()

func cabin() -> void:
	pad(0,-.22,0,38,.44,35,.12,ICE)
	for i in 11:
		pine(i*3.-15.,0.,-8.-sin(i)*2.,1.4+.56*cos(i*2.))
	for j in 10:
		pad(0,.24+j*.45,-3.3,12.,.451,3.5,.08,WOOD if j%2 else OAK)
	for side in [-1.,1.]:
		window(side*3.88,2.49,-1.5,2.25,1.91,true)
		pine(side*6.65,0.,-1.9,1.28)
		for j in 3:
			pad(side*(5.26+.23*j),1.23,-.49,.2,2.61,.13,.064,[RED,GOLD,GREEN][j]).rotation.z = -side*.14
	pad(0,4.34,-3.,13.,.48,5.66,.19,NAVY)
	pad(0,4.6,-3.,13.12,.26,5.68,.123,ICE)
	pad(0,3.62,-1.38,4.83,.939,.29,.121,NAVY)
	label("白 杉   ·   滑 雪 学 校",0,3.62,-1.22,.395,WHITE)
	for j in 19:
		var x := (j-9)*.65
		var y := 4.07-.235*absf(sin(j*.7))
		_box(x,y+.18,-.34,.028,.4,.028,WOOD)
		oval(x,y,-.34,.167,.224,.167,[GOLD,CORAL,WHITE][j%3])
	bake()

func strip(mesh:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:String) -> void:
	mesh.set_color(Color(tint).srgb_to_linear())
	for v in [a,c,b,b,c,d]: mesh.add_vertex(v)

func slope(session) -> void:
	s = session
	var len_m:int = int(s.DIST[s.course])
	var w:float = s.WIDTH[s.course]
	var line := SurfaceTool.new()
	line.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last := []
	var xs := [-56.,-w-1.75,-w,-w+.18,-w+.26,w-.26,w-.18,w,w+1.75,56.]
	var ys := [4.,.67,0.,0.,0.,0.,0.,0.,.67,4.]
	for j in range(-48,2*len_m+81):
		var d := j*.5
		var row := []
		for i in xs.size(): row.append(Vector3(s.center(d)+xs[i],s.height(d)+ys[i],-d))
		var col:String = s.COLOR[s.course]
		var tints := ["c2deee","bedbed",ICE,col,"c7e1f5" if j%6 else "c5dff2",col,ICE,"bedbed","c2deee"]
		if last:
			for i in 9: strip(line,last[i],last[i+1],row[i],row[i+1],tints[i])
		last = row
		if j%10==0:
			for side in [-1.,1.]:
				var x:float = s.center(d)+side*(w+.24)
				var y:float = s.height(d)
				_box(x,y+.57,-d,.137,1.59,.137,NAVY)
				_box(x,y+1.255,-d,.27,.341,.274,col)
				oval(x,y+1.45,-d,.36,.14,.36,ICE)
				pine(x+side*(2.82+1.36*sin(d)),y,-d,1.23+.34*cos(d))
				pine(x+side*(6.12+sin(d)),y+.5,-d+2.,1.66+.44*sin(d*2.))
				oval(x+side*1.65,y+.436,-d+2.,3.6,1.45,6.2,ICE)
		if s.guide and j%6==0 and d>0. and d<len_m:
			oval(s.center(d),s.height(d)+.036,-d,.32,.077,.87,"52c8b4")
	line.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .96
	mat.emission_enabled = true
	mat.emission = Color("789dbb")
	mat.emission_energy_multiplier = .31
	var ground := MeshInstance3D.new()
	ground.mesh = line.commit()
	ground.material_override = mat
	add_child(ground)
	for j in s.gates.size():
		var gate:Vector2 = s.gates[j]
		var y:float = s.height(gate.y)
		# Keep each pair separate so a passing flag cannot cover a close-up.
		var pair := preload("res://scripts/morning/villa/model.gd").new()
		add_child(pair)
		flags.append(pair)
		for side in [-1.,1.]:
			var x:float = gate.x+side*2.62
			var color := CORAL if j%2 else "2189bc"
			pair._box(x,y+1.06,-gate.y,.09,2.58,.096,color)
			pair._box(x+side*.454,y+1.84,-gate.y,.92,.741,.074,color)
			pair._box(x+side*.454,y+1.58,-gate.y,.92,.066,.081,WHITE)
			pair.oval(x,y+2.39,-gate.y,.2,.2,.2,GOLD)
		pair._batch()
	for rock in s.rocks:
		var x:float = s.center(rock.y)+rock.x
		var y:float = s.height(rock.y)
		oval(x,y+.24,-rock.y,2.,1.64,1.74,"63798e")
		oval(x,y+.836,-rock.y,1.84,.685,1.52,ICE)
		_box(x,y+.63,-rock.y+.83,.847,.243,.092,CORAL)
	for end in s.ramps:
		for side in [-1.,1.]:
			_box(s.center(end)+side*w,s.height(end)+.86,-end,.18,1.84,.18,GOLD)
			for j in 3:
				var d:float = end-1.4-j*1.04
				_box(s.center(d)+2.*side,s.height(d)+.026,-d,3.35,.058,.17,"ffac32")
	for nut in s.nuts:
		var item := Node3D.new()
		add_child(item)
		item.position = Vector3(nut.x,s.height(nut.y)+.81,-nut.y)
		fruit.append(item)
		for j in 3:
			var bead := surface(SphereMesh.new(),Vector3.ZERO,"df7c29" if j%2 else "ffb32e")
			bead.scale = Vector3(.56-.066*j,.38,.56-.066*j)
			bead.position.y = j*.16-.17
			bead.reparent(item,false)
		var leaf := pad(.135,.336,0,.284,.125,.154,.056,GREEN)
		leaf.rotation.z = .49
		leaf.reparent(item,false)
	# Cableway over the upper bend, with a moving cabin.
	var span:float = [47.,84.,112.][s.course]
	var cable := Vector3(0,s.height(span)+10.,-span)
	rod(cable+Vector3(-33.,-1.65,0),cable+Vector3(33.,1.65,0),.048,NAVY)
	lift = Node3D.new()
	add_child(lift)
	lift.position = cable
	var gondola := preload("res://scripts/morning/transit/kit.gd").new()
	lift.add_child(gondola)
	gondola.pad(0,-2.35,0,3.7,2.85,2.47,.49,CORAL)
	gondola.pad(0,-1.94,0,3.78,1.39,2.53,.34,"2a6179")
	gondola.pad(0,-.95,0,3.76,.28,2.54,.139,ICE)
	gondola.pad(0,-2.,1.26,.123,1.4,.13,.06,CORAL)
	gondola.rod(Vector3.ZERO,Vector3.DOWN,.096,NAVY)
	gondola.paw(0,-3.21,1.25,.94,WHITE)
	gondola._batch()
	for dir in [-1.,1.]:
		for j in 10:
			var x := (j-4.5)*19.
			var h := (54.+22.*sin(j*2.3)) if dir<0 else 21.+9.*sin(j*2.3)
			var z := 56. if dir>0. else -len_m-54.
			var p := Vector3(x,s.height(-z)+h*.36,z)
			firs.append([p,Vector3(27.,h,27.),"80acc9"])
			firs.append([p+Vector3.UP*h*.36,Vector3(8.15,h*.29,8.15),ICE])
	var at := Vector3(s.center(len_m),s.height(len_m),-len_m)
	for side in [-1.,1.]: pad(at.x+side*6.8,at.y+2.86,at.z,.64,6.5,.69,.18,CORAL)
	pad(at.x,at.y+5.62,at.z,14.4,1.41,.55,.226,CORAL)
	label("白 杉 峰   ·   终 点",at.x,at.y+5.62,at.z+.286,.84,WHITE)
	for j in 24: _box(at.x+(j-11.5)*.55,at.y+.034,at.z,.55,.068,.46,NAVY if j%2 else ICE)
	bake()
