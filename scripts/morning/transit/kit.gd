extends "res://scripts/morning/ride/riverside.gd"
## Toy-scale trim with a constant bevel radius. Bulk scenery uses the street batches.
var paint := {}
var forms := {}
var lettering:Font

func surface(mesh:Mesh,p:Vector3,tint:String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	if not paint.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tint)
		mat.roughness = .57
		paint[tint] = mat
	node.material_override = paint[tint]
	node.position = p
	add_child(node)
	return node

func pad(x:float,y:float,z:float,w:float,h:float,d:float,r:float,col:String) -> MeshInstance3D:
	var dims := Vector3(w,h,d)
	var key := Vector4(w,h,d,r)
	if not forms.has(key):
		# Remap a subdivided box onto six planes joined by cylindrical edges.
		var cube := BoxMesh.new()
		cube.subdivide_width = 4
		cube.subdivide_depth = 4
		cube.subdivide_height = 4
		var data := cube.surface_get_arrays(0)
		var v:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var n:PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		var radius := minf(r,minf(w,minf(h,d))*.498)
		var core := dims*.5-Vector3.ONE*radius
		for i in v.size():
			var offset := (v[i].abs()-Vector3.ONE*.101).max(Vector3.ZERO)*v[i].sign()
			var normal := offset.normalized()
			v[i] = v[i].sign()*core+normal*radius
			n[i] = normal
		data[Mesh.ARRAY_VERTEX] = v
		data[Mesh.ARRAY_NORMAL] = n
		data[Mesh.ARRAY_TANGENT] = null
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		forms[key] = mesh
	return surface(forms[key],Vector3(x,y,z),col)

func rod(a:Vector3,b:Vector3,r:float,col:String) -> MeshInstance3D:
	var tube := CylinderMesh.new()
	tube.radial_segments = 24
	tube.top_radius = r
	tube.bottom_radius = r
	tube.height = a.distance_to(b)
	var node := surface(tube,a.lerp(b,.5),col)
	node.basis = Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	return node

func label(words:String,x:float,y:float,z:float,height:float,color:String,yaw:=0.) -> Label3D:
	var tag := Label3D.new()
	tag.font = lettering
	tag.text = words
	tag.font_size = 80
	tag.outline_size = 0
	tag.pixel_size = height/80.
	tag.modulate = Color(color)
	tag.position = Vector3(x,y,z)
	tag.rotation.y = yaw
	tag.double_sided = false
	tag.shaded = false
	add_child(tag)
	return tag

func paw(x:float,y:float,z:float,s:float,col:String) -> void:
	_part(1,Vector3(x,y,z),Vector3(.47,.32,.06)*s,col)
	for i in 3:
		_part(1,Vector3(x+(i-1)*s*.22,y+s*(.3-abs(i-1)*.07),z),Vector3(.165,.18,.055)*s,col)

func shine(x:float,y:float,z:float,w:float,h:float) -> void:
	pad(x,y,z,w,h,.16,.077,"173545")
	pad(x,y,z+.045,w-.14,h-.14,.14,.065,"355564")
	_box(x,y+.26*h,z+.119,w-.29,h*.36,.012,"446577")
	for j in 2:
		_part(0,Vector3(x-w*.17+.31*j,y,z+.131),Vector3(.11+.104*j,h*.81,.013),"698796",-.39)
