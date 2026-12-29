extends Node3D
## Small collision world used only by the phase 02 walking sandbox.
## Collision boxes stay exactly where Codex verified them. Visuals on top
## of those boxes, plus off-path trees, lamps and benches, are decoration.

const GROUND := preload("res://scripts/bear3d_lab/ground.gdshader")

var ground: MeshInstance3D
var ground_material: ShaderMaterial
var obstacle_boxes: Array[AABB] = []
var bounds := AABB(Vector3(-12.0, -0.1, -12.0), Vector3(24.0, 0.2, 24.0))
var wood: StandardMaterial3D
var bark: StandardMaterial3D
var brick: StandardMaterial3D
var leaf_a: StandardMaterial3D
var leaf_b: StandardMaterial3D
var iron: StandardMaterial3D
var stone: StandardMaterial3D
var soil: StandardMaterial3D
var flower_a: StandardMaterial3D
var flower_b: StandardMaterial3D

func build() -> void:
	_make_materials()
	_make_ground()
	_make_low_wall()
	_make_tree_block()
	_make_planter()
	_make_path_furniture()
	_make_edge_trees()

func _make_materials() -> void:
	wood = _mat(Color("8a5a38"), 0.72)
	bark = _mat(Color("6a4a32"), 0.90)
	brick = _mat(Color("9a6844"), 0.84)
	leaf_a = _mat(Color("4f7a3d"), 0.86)
	leaf_b = _mat(Color("6a9450"), 0.84)
	iron = _mat(Color("4a433c"), 0.55)
	stone = _mat(Color("c4b49a"), 0.78)
	soil = _mat(Color("5c4634"), 0.92)
	flower_a = _mat(Color("f2d48a"), 0.55)
	flower_b = _mat(Color("e8a0b4"), 0.50)

func _mat(color: Color, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat

func _make_ground() -> void:
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(24.0, 24.0)
	mesh.subdivide_width = 12
	mesh.subdivide_depth = 12
	ground_material = ShaderMaterial.new()
	ground_material.shader = GROUND
	ground = MeshInstance3D.new()
	ground.name = "WalkGround"
	ground.mesh = mesh
	ground.material_override = ground_material
	add_child(ground)
	for x in [-1.24, 1.24]:
		_box(self, Vector3(0.08, 0.04, 24.0), Vector3(x, 0.02, 0.0), stone, "PathCurb")

func _add_obstacle(center: Vector3, size: Vector3) -> void:
	obstacle_boxes.append(AABB(center - size * 0.5, size))

func _make_low_wall() -> void:
	var center := Vector3(0.0, 0.65, -3.8)
	var size := Vector3(3.8, 1.3, 0.55)
	_add_obstacle(center, size)
	var wall := Node3D.new()
	wall.name = "LowWall"
	wall.position = center
	add_child(wall)
	_box(wall, Vector3(3.55, 1.08, 0.38), Vector3(0.0, -0.04, 0.0), brick, "Brick")
	_box(wall, Vector3(3.62, 0.08, 0.48), Vector3(0.0, 0.54, 0.0), stone, "Cap")
	for x in [-1.78, 0.0, 1.78]:
		_box(wall, Vector3(0.16, 1.28, 0.52), Vector3(x, 0.0, 0.0), wood, "Post")

func _make_tree_block() -> void:
	var center := Vector3(-4.2, 1.1, 2.8)
	var size := Vector3(1.2, 2.2, 1.2)
	_add_obstacle(center, size)
	_tree(Vector3(-4.2, 0.0, 2.8), 1.12, "TreeBlock")

func _make_planter() -> void:
	var center := Vector3(5.0, 0.55, 3.4)
	var size := Vector3(2.4, 1.1, 0.8)
	_add_obstacle(center, size)
	var planter := Node3D.new()
	planter.name = "Planter"
	planter.position = center
	add_child(planter)
	_box(planter, Vector3(2.36, 0.92, 0.76), Vector3(0.0, -0.04, 0.0), wood, "Box")
	_box(planter, Vector3(2.12, 0.16, 0.56), Vector3(0.0, 0.42, 0.0), soil, "Soil")
	for i in 5:
		var bloom := SphereMesh.new()
		bloom.radius = 0.11
		bloom.height = 0.22
		var flower := MeshInstance3D.new()
		flower.mesh = bloom
		flower.position = Vector3(-0.82 + i * 0.41, 0.58, 0.08 * (i % 2 - 0.5))
		flower.material_override = flower_a if i % 2 == 0 else flower_b
		planter.add_child(flower)

func _make_path_furniture() -> void:
	_lamp(Vector3(-3.05, 0.0, 6.9), "LampNorthL")
	_lamp(Vector3(3.45, 0.0, 6.9), "LampNorthR")
	_lamp(Vector3(-2.35, 0.0, -6.4), "LampSouthL")
	_lamp(Vector3(2.35, 0.0, -6.4), "LampSouthR")
	_bench(Vector3(-3.35, 0.0, 5.4), PI * 0.5, "BenchWest")
	_bench(Vector3(3.35, 0.0, -6.8), -PI * 0.5, "BenchEast")
	_sign(Vector3(3.15, 0.0, -2.55), "ParkSign")

func _make_edge_trees() -> void:
	var spots := [
		Vector3(-8.4, 0.0, 6.4), Vector3(8.2, 0.0, 5.6), Vector3(-8.8, 0.0, -6.2),
		Vector3(8.6, 0.0, -5.0), Vector3(-7.2, 0.0, 9.0), Vector3(6.6, 0.0, 9.2),
		Vector3(-9.0, 0.0, 1.4), Vector3(9.1, 0.0, -1.2),
	]
	for i in spots.size():
		_tree(spots[i], 0.92 + 0.08 * (i % 3), "ParkTree_%d" % i)

func _tree(at: Vector3, scale: float, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	add_child(root)
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16 * scale
	trunk_mesh.bottom_radius = 0.22 * scale
	trunk_mesh.height = 1.55 * scale
	var trunk := MeshInstance3D.new()
	trunk.mesh = trunk_mesh
	trunk.position.y = 0.78 * scale
	trunk.material_override = bark
	root.add_child(trunk)
	for k in 3:
		var ball := SphereMesh.new()
		ball.radius = 0.72 * scale * (1.0 - k * 0.08)
		ball.height = ball.radius * 2.0
		var foliage := MeshInstance3D.new()
		foliage.mesh = ball
		foliage.material_override = leaf_a if k != 1 else leaf_b
		foliage.position = Vector3((k - 1) * 0.28 * scale, (1.72 + k * 0.22) * scale, (k % 2) * 0.18 - 0.08)
		root.add_child(foliage)

func _lamp(at: Vector3, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	add_child(root)
	var pole := CylinderMesh.new()
	pole.top_radius = 0.04
	pole.bottom_radius = 0.06
	pole.height = 2.15
	var pole_node := MeshInstance3D.new()
	pole_node.mesh = pole
	pole_node.position.y = 1.08
	pole_node.material_override = iron
	root.add_child(pole_node)
	var head := SphereMesh.new()
	head.radius = 0.13
	head.height = 0.26
	var lamp := MeshInstance3D.new()
	lamp.mesh = head
	lamp.position.y = 2.18
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("fff4d2")
	glass.roughness = 0.35
	glass.emission_enabled = true
	glass.emission = Color("ffe7a8")
	glass.emission_energy_multiplier = 0.35
	lamp.material_override = glass
	root.add_child(lamp)

func _bench(at: Vector3, yaw: float, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	root.rotation.y = yaw
	add_child(root)
	_box(root, Vector3(1.55, 0.07, 0.48), Vector3(0.0, 0.42, 0.04), wood, "Seat")
	_box(root, Vector3(1.55, 0.42, 0.07), Vector3(0.0, 0.66, -0.22), wood, "Back")
	for x in [-0.62, 0.62]:
		_box(root, Vector3(0.07, 0.42, 0.07), Vector3(x, 0.21, 0.18), iron, "Leg")
		_box(root, Vector3(0.07, 0.42, 0.07), Vector3(x, 0.21, -0.16), iron, "Leg")

func _sign(at: Vector3, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	add_child(root)
	var pole := CylinderMesh.new()
	pole.top_radius = 0.04
	pole.bottom_radius = 0.05
	pole.height = 1.35
	var pole_node := MeshInstance3D.new()
	pole_node.mesh = pole
	pole_node.position.y = 0.68
	pole_node.material_override = iron
	root.add_child(pole_node)
	_box(root, Vector3(0.72, 0.42, 0.06), Vector3(0.0, 1.28, 0.0), wood, "Board")

func _box(parent: Node, size: Vector3, offset: Vector3, mat: Material, node_name: String) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.position = offset
	node.material_override = mat
	parent.add_child(node)

func set_actor_shadows(left: Vector2, right: Vector2) -> void:
	if ground_material == null:
		return
	ground_material.set_shader_parameter("left_center", left)
	ground_material.set_shader_parameter("right_center", right)

func resolve_actor_position(position: Vector3, radius := 0.62) -> Vector3:
	var result := position
	result.x = clampf(result.x, bounds.position.x + radius, bounds.end.x - radius)
	result.z = clampf(result.z, bounds.position.z + radius, bounds.end.z - radius)
	for box in obstacle_boxes:
		var expanded := box.grow(radius)
		if result.x < expanded.position.x or result.x > expanded.end.x or result.z < expanded.position.z or result.z > expanded.end.z:
			continue
		var left := absf(result.x - expanded.position.x)
		var right := absf(expanded.end.x - result.x)
		var front := absf(result.z - expanded.position.z)
		var back := absf(expanded.end.z - result.z)
		var smallest := minf(minf(left, right), minf(front, back))
		if smallest == left:
			result.x = expanded.position.x
		elif smallest == right:
			result.x = expanded.end.x
		elif smallest == front:
			result.z = expanded.position.z
		else:
			result.z = expanded.end.z
	return result

func resolve_actor_motion(previous: Vector3, desired: Vector3, radius := 0.62) -> Vector3:
	var result := desired
	result.x = clampf(result.x, bounds.position.x + radius, bounds.end.x - radius)
	result.z = clampf(result.z, bounds.position.z + radius, bounds.end.z - radius)
	for box in obstacle_boxes:
		var expanded := box.grow(radius)
		if result.x < expanded.position.x or result.x > expanded.end.x or result.z < expanded.position.z or result.z > expanded.end.z:
			continue
		var movement := desired - previous
		if absf(movement.z) >= absf(movement.x) and absf(movement.z) > 0.001:
			if previous.z >= expanded.end.z and movement.z < 0.0:
				result.z = expanded.end.z
			elif previous.z <= expanded.position.z and movement.z > 0.0:
				result.z = expanded.position.z
			else:
				result.z = expanded.end.z if absf(previous.z - expanded.end.z) < absf(previous.z - expanded.position.z) else expanded.position.z
		else:
			if previous.x >= expanded.end.x and movement.x < 0.0:
				result.x = expanded.end.x
			elif previous.x <= expanded.position.x and movement.x > 0.0:
				result.x = expanded.position.x
			else:
				result.x = expanded.end.x if absf(previous.x - expanded.end.x) < absf(previous.x - expanded.position.x) else expanded.position.x
	return result

func camera_safe_position(pivot: Vector3, desired: Vector3) -> Vector3:
	for i in range(1, 25):
		var t := float(i) / 24.0
		var sample := pivot.lerp(desired, t)
		for box in obstacle_boxes:
			if box.grow(0.28).has_point(sample):
				return pivot.lerp(desired, maxf(0.0, t - 1.0 / 24.0))
	return desired
