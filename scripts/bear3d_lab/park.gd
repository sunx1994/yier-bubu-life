extends Node3D
## Small park: grass, path, trees, bench and a studio floor that can hide it.
const GROUND := preload("res://scripts/bear3d_lab/ground.gdshader")
const BACKDROP := preload("res://scripts/bear3d_core/backdrop.gdshader")

var grass_mat: ShaderMaterial
var studio_mat: ShaderMaterial
var park_root: Node3D
var studio_floor: MeshInstance3D
var bench: Node3D
var sit_left := Vector3(2.55, 0.44, 0.12)
var sit_right := Vector3(4.79, 0.44, 0.12)
var sit_yaw := -PI * 0.5

func build() -> void:
	park_root = Node3D.new()
	park_root.name = "Park"
	add_child(park_root)
	_make_ground()
	_make_trees()
	_make_bench()
	_make_studio()

func _make_ground() -> void:
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(28, 28)
	mesh.subdivide_width = 20
	mesh.subdivide_depth = 20
	grass_mat = ShaderMaterial.new()
	grass_mat.shader = GROUND
	var node := MeshInstance3D.new()
	node.name = "Grass"
	node.mesh = mesh
	node.material_override = grass_mat
	park_root.add_child(node)
	var curb := BoxMesh.new()
	curb.size = Vector3(2.46, 0.03, 18.0)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("c4b49a")
	stone.roughness = 0.78
	var path := MeshInstance3D.new()
	path.name = "PathEdge"
	path.mesh = curb
	path.position = Vector3(0, 0.01, 0)
	path.material_override = stone
	park_root.add_child(path)

func _make_trees() -> void:
	var spots := [
		Vector3(-6.2, 0, 4.4), Vector3(6.8, 0, 5.1), Vector3(-7.1, 0, -4.8),
		Vector3(7.4, 0, -3.2), Vector3(-4.4, 0, 8.2), Vector3(5.2, 0, 8.6),
		Vector3(-8.0, 0, 1.2),
	]
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color("6a4a32")
	bark.roughness = 0.9
	var leaf_a := StandardMaterial3D.new()
	leaf_a.albedo_color = Color("4f7a3d")
	leaf_a.roughness = 0.86
	var leaf_b := StandardMaterial3D.new()
	leaf_b.albedo_color = Color("6a9450")
	leaf_b.roughness = 0.84
	for i in spots.size():
		var root := Node3D.new()
		root.position = spots[i]
		root.rotation.y = i * 0.7
		park_root.add_child(root)
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.16
		trunk_mesh.bottom_radius = 0.22
		trunk_mesh.height = 1.55
		var trunk := MeshInstance3D.new()
		trunk.mesh = trunk_mesh
		trunk.position.y = 0.78
		trunk.material_override = bark
		root.add_child(trunk)
		var scale := 1.0 + 0.12 * (i % 3)
		for k in 3:
			var ball := SphereMesh.new()
			ball.radius = 0.72 * scale * (1.0 - k * 0.08)
			ball.height = ball.radius * 2.0
			var foliage := MeshInstance3D.new()
			foliage.mesh = ball
			foliage.material_override = leaf_a if k != 1 else leaf_b
			foliage.position = Vector3((k - 1) * 0.28, 1.72 + k * 0.22, (k % 2) * 0.18 - 0.08)
			root.add_child(foliage)

func _make_bench() -> void:
	bench = Node3D.new()
	bench.name = "Bench"
	bench.position = Vector3(3.55, 0, 0.35)
	bench.rotation.y = -PI * 0.5
	park_root.add_child(bench)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("8a5a38")
	wood.roughness = 0.72
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color("4a433c")
	iron.roughness = 0.55
	# Head AABB is ~2.18 m. Allow 2.24 m between seated bears
	# so ears do not intersect.
	var seat := BoxMesh.new()
	seat.size = Vector3(3.55, 0.08, 1.05)
	_box(bench, seat, Vector3(0, 0.42, 0.08), wood)
	var back := BoxMesh.new()
	back.size = Vector3(3.55, 0.58, 0.08)
	_box(bench, back, Vector3(0, 0.74, -0.405), wood)
	for x in [-1.55, 1.55]:
		var leg := BoxMesh.new()
		leg.size = Vector3(0.08, 0.42, 0.08)
		_box(bench, leg, Vector3(x, 0.21, 0.44), iron)
		_box(bench, leg, Vector3(x, 0.21, -0.34), iron)
	# Forward on the seat so packs clear the backrest and thighs rest on wood.
	sit_left = bench.to_global(Vector3(-1.12, 0.445, 0.59))
	sit_right = bench.to_global(Vector3(1.12, 0.445, 0.59))
	var facing := bench.global_transform.basis.z
	sit_yaw = atan2(facing.x, facing.z)

func _box(parent: Node, mesh: BoxMesh, offset: Vector3, mat: Material) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = offset
	node.material_override = mat
	parent.add_child(node)

func _make_studio() -> void:
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(180, 180)
	studio_mat = ShaderMaterial.new()
	studio_mat.shader = BACKDROP
	studio_floor = MeshInstance3D.new()
	studio_floor.name = "StudioFloor"
	studio_floor.mesh = floor_mesh
	studio_floor.material_override = studio_mat
	studio_floor.visible = false
	add_child(studio_floor)

func set_studio(enabled: bool) -> void:
	park_root.visible = not enabled
	studio_floor.visible = enabled

func sync_shadows(left: Vector2, right: Vector2) -> void:
	if grass_mat:
		grass_mat.set_shader_parameter("left_center", left)
		grass_mat.set_shader_parameter("right_center", right)
	if studio_mat:
		studio_mat.set_shader_parameter("left_center", left)
		studio_mat.set_shader_parameter("right_center", right)
