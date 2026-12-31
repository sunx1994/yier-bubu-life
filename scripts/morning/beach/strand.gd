extends "res://scripts/morning/transit/kit.gd"
## Local coordinates are shared with the harbor. Negative Z points out to sea.
var tide := ShaderMaterial.new()
var footprints := MultiMesh.new()
var drops := MultiMesh.new()
var stamp := 0
var jump_origin := Vector3.ZERO

func _canopy(x:float,z:float,col:String) -> void:
	rod(Vector3(x,0,z),Vector3(x,3.98,z),.07,"c58a57")
	_part(1,Vector3(x,4.05,z),Vector3.ONE*.235,"ffcf5b")
	var fabric := SurfaceTool.new()
	fabric.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var a := TAU*i/14.
		var b := TAU*(i+1)/14.
		var center := Vector3(x,4.,z)
		var left := Vector3(cos(a),0,sin(a))
		var right := Vector3(cos(b),0,sin(b))
		var l := center+left*1.32-Vector3.UP*.29
		var r := center+right*1.32-Vector3.UP*.29
		var u := center+left*2.18-Vector3.UP*.84
		var v := center+right*2.18-Vector3.UP*.84
		fabric.set_color(Color("fff4d5" if i%2 else col))
		for pt in [center,l,r,l,u,v,l,v,r,u,(u+v)*.5-Vector3.UP*.21,v]:
			fabric.add_vertex(pt)
	fabric.generate_normals()
	var cap := MeshInstance3D.new()
	cap.mesh = fabric.commit()
	var fabric_mat := StandardMaterial3D.new()
	fabric_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	fabric_mat.vertex_color_use_as_albedo = true
	cap.material_override = fabric_mat
	add_child(cap)
	for dir in [-1.,1.]:
		var chair:float = x+dir*.9
		for i in 9:
			var tint:String = "edb673" if i in [0,8] else (col if i%2 else "fff4d5")
			var sx:float = chair+(i-4)*.137
			_box(sx,.52,z+1.06,.138,.102,1.23,tint)
			batches[0].append([Transform3D(Basis(Vector3.RIGHT,-.38).scaled_local(Vector3(.138,1.59,.09)),Vector3(sx,1.22,z+.22)),Color(tint)])
		for side in [-.56,.56]:
			for dz in [.67,1.57]: _box(chair+side,.23,z+dz,.087,.51,.09,"c68b50")

func _pool(mm:MultiMesh,count:int,color:String) -> void:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 8
	sphere.rings = 4
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	sphere.material = mat
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = sphere
	mm.instance_count = count
	mm.visible_instance_count = 0
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)

func build_sand() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(170,150)
	plane.center_offset = Vector3(0,0,-52)
	plane.subdivide_depth = 149
	var ground := MeshInstance3D.new()
	ground.mesh = plane
	tide.shader = preload("res://scripts/morning/beach/tide.gdshader")
	ground.material_override = tide
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ground)
	_canopy(-12.45,-.35,"f65c44")
	_canopy(16.1,-.26,"29bcae")
	for i in 160:
		var x := 16.*sin(i*5.91)
		var z := 2.2+3.8*cos(i*4.1)
		var size := .06+.06*(1.+sin(i*7.3))
		_part(1,Vector3(x,.002,z),Vector3(1.,.29,.71)*size,["eab679","ffecbd","dba267","fff6d1"][i%4])
	_batch()
	_pool(footprints,32,"d8a06a")
	_pool(drops,36,"b9fffa")

func tracks(p:Vector2,heading:float) -> void:
	if p.y<-.85 or p.x>8.: return
	var axis := Basis(Vector3.UP,heading)
	var offset := .18 if stamp%4==0 else -.18
	for side in [-1.,1.]:
		var pos := Vector3(p.x+side*1.1,.003,p.y)+axis.x*offset
		footprints.set_instance_transform(stamp%32,Transform3D(axis.scaled_local(Vector3(.255,.012,.331)),pos))
		stamp += 1
	footprints.visible_instance_count = mini(stamp,32)

func spray(elapsed:float,big:bool) -> void:
	var u := (elapsed-.43)/.67
	if u<0. or u>1.:
		drops.visible_instance_count = 0
		return
	drops.visible_instance_count = 36
	for i in 36:
		var radius := (.35+.87*u)*(1.+.2*sin(i*2.1))
		var arc := (1.88 if big else .92)*4.*u*(1.-u)*(.76+.24*cos(i*3.4))
		var offset := Vector3((1.1 if i%2 else -1.1)+radius*cos(i*2.4),arc,radius*sin(i*2.4))
		drops.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(.158,.236,.158)*(1.3-.98*u)),jump_origin+offset))
