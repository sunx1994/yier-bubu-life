extends Node3D
var mats := {}

func piece(parent:Node3D,mesh:Mesh,pos:Vector3,size:Vector3,color:String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.scale = size
	if not mats.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = .73
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mats[color] = mat
	node.material_override = mats[color]
	parent.add_child(node)
	return node

func round_part(parent:Node3D,pos:Vector3,size:Vector3,color:String) -> MeshInstance3D:
	var ball := SphereMesh.new()
	ball.radial_segments = 16
	ball.rings = 8
	return piece(parent,ball,pos,size,color)

func cylinder(parent:Node3D,y:float,d:float,h:float,color:String) -> MeshInstance3D:
	var cyl := CylinderMesh.new()
	cyl.radial_segments = 36
	cyl.height = h
	cyl.top_radius = d*.5
	cyl.bottom_radius = d*.5
	return piece(parent,cyl,Vector3.UP*y,Vector3.ONE,color)

func strand(mm:MultiMesh,count:int,color:String) -> void:
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = count
	mm.mesh = BoxMesh.new()
	var node := MultiMeshInstance3D.new()
	add_child(node)
	node.multimesh = mm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func segment(mm:MultiMesh,i:int,a:Vector3,b:Vector3,w:float,d:float) -> void:
	var v := b-a
	var rot := Basis(Quaternion(Vector3.UP,v.normalized())) if v.length_squared()>.000001 else Basis.IDENTITY
	mm.set_instance_transform(i,Transform3D(rot.scaled_local(Vector3(w,v.length()+.004,d)),(a+b)*.5))
