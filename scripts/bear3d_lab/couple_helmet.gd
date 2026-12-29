extends Node3D
## Open couple helmet on HatAnchor. Bone +Z is world up, +Y is world back.
## The shell sits on the crown and rear, leaving ears, forehead and eyes open.

func configure(kind: String) -> void:
	name = "Shell"
	var mint := _mat("7ee0c2", 0.42)
	var honey := _mat("f3c56a", 0.44)
	var cream := _mat("fff4dc", 0.48)
	var shell: StandardMaterial3D = mint if kind == "yier" else honey
	var accent: StandardMaterial3D = honey if kind == "yier" else mint
	# HatAnchor is the crown. Bone +Z is world up, +Y is world back.
	# Keep the bowl on top and behind so ears, forehead and eyes stay open.
	_ball(shell, Vector3(0.0, 0.20, 0.07), Vector3(1.28, 1.38, 0.78), 0.40)
	_ball(cream, Vector3(0.0, 0.18, 0.06), Vector3(1.05, 1.14, 0.48), 0.33)
	_ball(cream, Vector3(0.0, -0.22, 0.05), Vector3(1.10, 0.28, 0.20), 0.32)
	_ball(accent, Vector3(0.0, -0.24, 0.07), Vector3(0.90, 0.15, 0.11), 0.27)
	for s in [-1.0, 1.0]:
		var hoop := TorusMesh.new()
		hoop.inner_radius = 0.12
		hoop.outer_radius = 0.18
		hoop.rings = 14
		hoop.ring_segments = 18
		var ring := _mesh(hoop, cream, Vector3(s * 0.40, 0.04, 0.06))
		ring.rotation.z = PI * 0.5
		ring.rotation.y = s * 0.22
	if kind == "yier":
		_flower(accent, cream)
	else:
		_star(accent)

func _flower(petal: Material, center: Material) -> void:
	_ball(center, Vector3(0.36, 0.16, 0.18), Vector3.ONE, 0.07)
	for i in 5:
		var a := TAU * float(i) / 5.0
		_ball(petal, Vector3(0.36 + cos(a) * 0.09, 0.16 + sin(a) * 0.09, 0.18), Vector3(1.2, 0.7, 0.5), 0.055)

func _star(mat: Material) -> void:
	for i in 5:
		var a := TAU * float(i) / 5.0 - PI * 0.5
		_ball(mat, Vector3(-0.36 + cos(a) * 0.08, 0.16 + sin(a) * 0.08, 0.18), Vector3(0.45, 1.1, 0.35), 0.06)
	_ball(mat, Vector3(-0.36, 0.16, 0.18), Vector3.ONE, 0.06)

func _ball(mat: Material, at: Vector3, size: Vector3, radius: float) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 10
	var node := _mesh(mesh, mat, at)
	node.scale = size
	return node

func _mesh(mesh: Mesh, mat: Material, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = at
	add_child(node)
	return node

func _mat(hex: String, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.roughness = roughness
	return mat
