@abstract
extends Node3D
## Both vehicles face local +Z. Grip and seat markers drive the actual rigs.
const Motion = preload("res://scripts/bear3d_lab/vehicle_drive.gd")
var driver_seat: Marker3D
var passenger_seat: Marker3D
var grips: Array[Marker3D] = []

@abstract func build() -> void
@abstract func animate(drive: Motion, height: float) -> void

func _paint(hex: String, roughness := 0.65, metallic := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.roughness = roughness
	mat.metallic = metallic
	return mat

func _marker(parent: Node3D, label: String, at: Vector3) -> Marker3D:
	var point := Marker3D.new()
	point.name = label
	point.position = at
	parent.add_child(point)
	return point

func _part(parent: Node3D, mesh: Mesh, mat: Material, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = at
	parent.add_child(node)
	return node

func _oval(parent: Node3D, at: Vector3, size: Vector3, mat: Material) -> void:
	_oval_named(parent, "", at, size, mat)

func _oval_named(parent: Node3D, label: String, at: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 24
	mesh.rings = 12
	var part := _part(parent, mesh, mat, at)
	part.scale = size
	if not label.is_empty():
		part.name = label
	return part

func _rod(parent: Node3D, a: Vector3, b: Vector3, radius: float, mat: Material) -> void:
	_rod_named(parent, "", a, b, radius, mat)

func _rod_named(parent: Node3D, label: String, a: Vector3, b: Vector3, radius: float, mat: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = a.distance_to(b)
	mesh.radial_segments = 24
	var part := _part(parent, mesh, mat, (a + b) / 2)
	part.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	if not label.is_empty():
		part.name = label
	return part

func _emit(mat: StandardMaterial3D, color: Color, energy: float) -> void:
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy

# Each cross-section is (height, half width, half length, longitudinal center).
# A rounded rectangular section keeps the silhouette soft.
func _shell(parent: Node3D, mat: Material, rows: Array[Vector4], exponent := 0.72) -> void:
	const N := 40
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in rows:
		for i in N:
			var a := TAU * i / N
			var x := signf(cos(a)) * pow(absf(cos(a)), exponent)
			var z := signf(sin(a)) * pow(absf(sin(a)), exponent)
			st.add_vertex(Vector3(x * row.y, row.x, row.w + z * row.z))
	for j in rows.size() - 1:
		for i in N:
			var a := j * N + i
			var b := j * N + (i + 1) % N
			for index in [a, b, a + N, b, b + N, a + N]:
				st.add_index(index)
	st.generate_normals()
	_part(parent, st.commit(), mat, Vector3.ZERO)
