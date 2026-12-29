extends Node3D
## Phase 03 route skeleton with procedural placeholders.
## Building and river footprints are shared by both bears.
## Official block-out maps will replace these primitives later in Blender.

const GROUND := preload("res://scripts/bear3d_lab/ground.gdshader")

const Navigation = preload("res://scripts/bear3d_lab/city_navigation.gd")
const RIVER_Z := -3.4
const RIVER_WIDTH := 5.4
const RAIL_X := 2.85
const RAIL_HALF_WIDTH := 0.04
const DOOR_REACH := 1.35
const ROAD_NORTH_END := 14.7
const ROAD_SOUTH_END := -16.2
const ROAD_SEAM := 0.08

var navigation: Navigation
var _banks: Array[AABB] = []
var ground: MeshInstance3D
var ground_material: ShaderMaterial
var obstacle_boxes: Array[AABB] = []
var bounds := AABB(Vector3(-18.0, -0.1, -18.0), Vector3(36.0, 0.2, 36.0))
var locations: Dictionary = {}
var route_order := ["home", "cafe", "bridge", "office"]
var road_material: StandardMaterial3D
var sidewalk_material: StandardMaterial3D
var building_material: StandardMaterial3D
var bridge_material: StandardMaterial3D
var sign_material: StandardMaterial3D
var mark_material: StandardMaterial3D
var home_material: StandardMaterial3D
var roof_material: StandardMaterial3D
var cafe_material: StandardMaterial3D
var office_material: StandardMaterial3D
var glass_material: StandardMaterial3D
var water_material: StandardMaterial3D
var bark: StandardMaterial3D
var leaf_a: StandardMaterial3D
var leaf_b: StandardMaterial3D
var iron: StandardMaterial3D
var awning: StandardMaterial3D
var sign_font: SystemFont

func build() -> void:
	_make_materials()
	_make_ground()
	_make_route()
	_make_river()
	_make_locations()
	_make_home()
	_make_cafe()
	_make_office()
	_make_lamps()
	_make_bridge()
	_make_greenery()
	navigation = Navigation.new(bounds, obstacle_boxes, _banks)

func _make_materials() -> void:
	road_material = _mat(Color("3d474e"), 0.90)
	sidewalk_material = _mat(Color("c8b99e"), 0.82)
	building_material = _mat(Color("d9b58d"), 0.84)
	bridge_material = _mat(Color("8a6448"), 0.80)
	sign_material = _mat(Color("5c4135"), 0.72)
	mark_material = _mat(Color("f3efe6"), 0.55)
	home_material = _mat(Color("f0d4b0"), 0.84)
	roof_material = _mat(Color("c45c48"), 0.78)
	cafe_material = _mat(Color("e0895a"), 0.80)
	office_material = _mat(Color("8b90b8"), 0.72)
	glass_material = _mat(Color("d5e4f2"), 0.22)
	glass_material.metallic = 0.18
	water_material = _mat(Color("4f92b8"), 0.18)
	water_material.metallic = 0.12
	bark = _mat(Color("6a4a32"), 0.90)
	leaf_a = _mat(Color("4f7a3d"), 0.86)
	leaf_b = _mat(Color("6a9450"), 0.84)
	iron = _mat(Color("4a433c"), 0.55)
	awning = _mat(Color("d45c4a"), 0.70)
	sign_font = SystemFont.new()
	sign_font.font_names = PackedStringArray(["PingFang SC", "Hiragino Sans GB", "Heiti SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	sign_font.font_weight = 700

func _mat(color: Color, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat

func _make_ground() -> void:
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(36.0, 36.0)
	mesh.subdivide_width = 18
	mesh.subdivide_depth = 18
	ground_material = ShaderMaterial.new()
	ground_material.shader = GROUND
	ground = MeshInstance3D.new()
	ground.name = "CityGround"
	ground.mesh = mesh
	ground.material_override = ground_material
	add_child(ground)

func river_south() -> float:
	return RIVER_Z - RIVER_WIDTH * 0.5

func river_north() -> float:
	return RIVER_Z + RIVER_WIDTH * 0.5

func _make_route() -> void:
	# Asphalt meets the deck at both banks so the 0.70 m grass seam is gone.
	var north_z0 := river_north() - ROAD_SEAM
	var south_z1 := river_south() + ROAD_SEAM
	_box(self, Vector3(5.4, 0.06, ROAD_NORTH_END - north_z0), Vector3(0.0, 0.03, (north_z0 + ROAD_NORTH_END) * 0.5), road_material, "MainRoadN")
	_box(self, Vector3(5.4, 0.06, south_z1 - ROAD_SOUTH_END), Vector3(0.0, 0.03, (ROAD_SOUTH_END + south_z1) * 0.5), road_material, "MainRoadS")
	_box(self, Vector3(1.25, 0.10, ROAD_NORTH_END - river_north()), Vector3(-3.25, 0.06, (river_north() + ROAD_NORTH_END) * 0.5), sidewalk_material, "SidewalkLN")
	_box(self, Vector3(1.25, 0.10, ROAD_NORTH_END - river_north()), Vector3(3.25, 0.06, (river_north() + ROAD_NORTH_END) * 0.5), sidewalk_material, "SidewalkRN")
	_box(self, Vector3(1.25, 0.10, river_south() - ROAD_SOUTH_END), Vector3(-3.25, 0.06, (ROAD_SOUTH_END + river_south()) * 0.5), sidewalk_material, "SidewalkLS")
	_box(self, Vector3(1.25, 0.10, river_south() - ROAD_SOUTH_END), Vector3(3.25, 0.06, (ROAD_SOUTH_END + river_south()) * 0.5), sidewalk_material, "SidewalkRS")
	for z in range(-14, 16, 2):
		if float(z) > river_south() - 0.4 and float(z) < river_north() + 0.4:
			continue
		_box(self, Vector3(0.14, 0.014, 0.78), Vector3(0.0, 0.07, float(z)), mark_material, "RoadMark_%d" % z)
	_crosswalk(4.2, "CafeCrosswalk")
	_crosswalk(-12.0, "OfficeCrosswalk")

func _crosswalk(z: float, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = Vector3(0.0, 0.075, z)
	add_child(root)
	for i in range(6):
		_box(root, Vector3(0.42, 0.012, 1.15), Vector3(-1.25 + float(i) * 0.50, 0.0, 0.0), mark_material, "Stripe_%d" % i)

func _make_river() -> void:
	# Sit the water on the grass. The ground plane would hide a below-grade strip.
	# One solid bank per side, up to the inside edge of the rail. This also
	# closes the narrow strip between the water mesh and the bridge deck.
	for side in [-1.0, 1.0]:
		var outer: float = bounds.position.x if side < 0 else bounds.end.x
		var inner: float = side * (RAIL_X - RAIL_HALF_WIDTH)
		_banks.append(AABB(Vector3(minf(outer, inner), 0.0, RIVER_Z - RIVER_WIDTH * 0.5),
			Vector3(absf(outer - inner), 1.16, RIVER_WIDTH)))
		_box(self, Vector3(14.8, 0.05, RIVER_WIDTH), Vector3(side * 10.6, 0.03, RIVER_Z),
			water_material, "RiverL" if side < 0 else "RiverR")
	_box(self, Vector3(14.8, 0.18, 0.42), Vector3(-10.6, 0.08, river_north() + 0.21), sidewalk_material, "RiverBankNL")
	_box(self, Vector3(14.8, 0.18, 0.42), Vector3(10.6, 0.08, river_north() + 0.21), sidewalk_material, "RiverBankNR")
	_box(self, Vector3(14.8, 0.18, 0.42), Vector3(-10.6, 0.08, river_south() - 0.21), sidewalk_material, "RiverBankSL")
	_box(self, Vector3(14.8, 0.18, 0.42), Vector3(10.6, 0.08, river_south() - 0.21), sidewalk_material, "RiverBankSR")

func _make_locations() -> void:
	_add_location("home", Vector3(0.0, 0.0, 11.5), "家", Color("e9b773"))
	_add_location("cafe", Vector3(0.0, 0.0, 4.2), "松果咖啡", Color("d9885f"))
	_add_location("bridge", Vector3(0.0, 0.0, RIVER_Z), "滨河大桥", Color("6ea6c2"))
	_add_location("office", Vector3(0.0, 0.0, -12.0), "公司入口", Color("8b85c6"))

func _add_location(id: String, at: Vector3, title: String, color: Color) -> void:
	var root := Node3D.new()
	root.name = "Location_" + id
	root.position = at
	add_child(root)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.90
	ring.outer_radius = 1.08
	ring.rings = 10
	ring.ring_segments = 20
	var ring_node := MeshInstance3D.new()
	ring_node.name = "ArrivalRing"
	ring_node.mesh = ring
	ring_node.position.y = _ring_height(id)
	ring_node.material_override = _mat(color, 0.62)
	root.add_child(ring_node)
	var post := CylinderMesh.new()
	post.top_radius = 0.045
	post.bottom_radius = 0.06
	post.height = 1.28
	var post_node := MeshInstance3D.new()
	post_node.mesh = post
	post_node.position = Vector3(2.48, 0.64, 0.0)
	post_node.material_override = sign_material
	root.add_child(post_node)
	var board := MeshInstance3D.new()
	board.name = "Board"
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(1.22, 0.46, 0.08)
	board.mesh = board_mesh
	board.position = Vector3(2.48, 1.30, 0.0)
	board.material_override = _mat(color.darkened(0.18), 0.76)
	root.add_child(board)
	_sign_label(root, title, Vector3(2.48, 1.30, 0.05), 0.0042, true)
	locations[id] = {"id": id, "title": title, "position": at, "node": root}

func _make_home() -> void:
	var center := Vector3(-6.3, 1.4, 11.5)
	var size := Vector3(4.4, 2.8, 3.8)
	_add_obstacle(center, size)
	_box(self, size, center, home_material, "HomeBlock")
	_box(self, Vector3(size.x + 0.35, 0.16, size.z + 0.35), center + Vector3(0.0, size.y * 0.5 + 0.02, 0.0), roof_material, "HomeEaves")
	var roof := PrismMesh.new()
	roof.size = Vector3(size.z + 0.2, 1.15, size.x + 0.15)
	var roof_node := MeshInstance3D.new()
	roof_node.name = "HomeRoof"
	roof_node.mesh = roof
	roof_node.position = center + Vector3(0.0, size.y * 0.5 + 0.62, 0.0)
	roof_node.rotation.y = PI * 0.5
	roof_node.material_override = roof_material
	add_child(roof_node)
	var door_x := center.x + size.x * 0.5 + 0.04
	locations["home"].entrance = Vector3(door_x + Navigation.RADIUS, 0.0, center.z)
	_box(self, Vector3(0.08, 1.28, 0.72), Vector3(door_x, 0.72, center.z), sign_material, "HomeBlockDoor")
	_box(self, Vector3(0.06, 0.62, 0.62), Vector3(door_x, 1.72, center.z + 1.05), glass_material, "HomeWindowN")
	_box(self, Vector3(0.06, 0.62, 0.62), Vector3(door_x, 1.72, center.z - 1.05), glass_material, "HomeWindowS")
	_box(self, Vector3(0.28, 0.72, 0.28), center + Vector3(-1.4, size.y * 0.5 + 0.85, -0.4), sign_material, "HomeChimney")
	_sign_board(Vector3(door_x + 0.06, 2.22, center.z), "家", Vector3(0.0, PI * 0.5, 0.0), "HomeSign")

func _make_cafe() -> void:
	var center := Vector3(6.2, 1.8, 4.2)
	var size := Vector3(4.6, 3.6, 4.2)
	_add_obstacle(center, size)
	_box(self, size, center, cafe_material, "CafeBlock")
	_box(self, Vector3(size.x + 0.2, 0.14, size.z + 0.2), center + Vector3(0.0, size.y * 0.5 + 0.04, 0.0), sign_material, "CafeCap")
	var door_x := center.x - size.x * 0.5 - 0.04
	locations["cafe"].entrance = Vector3(door_x - Navigation.RADIUS, 0.0, center.z)
	_box(self, Vector3(0.08, 1.42, 0.86), Vector3(door_x, 0.78, center.z), sign_material, "CafeBlockDoor")
	_box(self, Vector3(0.06, 0.78, 0.78), Vector3(door_x, 1.85, center.z + 1.15), glass_material, "CafeWindowN")
	_box(self, Vector3(0.06, 0.78, 0.78), Vector3(door_x, 1.85, center.z - 1.15), glass_material, "CafeWindowS")
	_box(self, Vector3(0.70, 0.08, 2.2), Vector3(door_x - 0.22, 2.88, center.z), awning, "CafeAwning")
	for i in range(3):
		_box(self, Vector3(0.16, 0.08, 0.58), Vector3(door_x - 0.22, 2.94, center.z - 0.70 + float(i) * 0.70), mark_material, "CafeStripe_%d" % i)
	_sign_board(Vector3(door_x - 0.08, 3.42, center.z), "松果咖啡", Vector3(0.0, -PI * 0.5, 0.0), "CafeSign")
	_pinecone(Vector3(door_x + 0.12, 3.72, center.z + 0.72))

func _make_office() -> void:
	var center := Vector3(-6.4, 2.4, -12.0)
	var size := Vector3(4.8, 4.8, 5.0)
	_add_obstacle(center, size)
	_box(self, size, center, office_material, "OfficeBlock")
	_box(self, Vector3(size.x + 0.18, 0.12, size.z + 0.18), center + Vector3(0.0, size.y * 0.5 + 0.04, 0.0), iron, "OfficeCap")
	var door_x := center.x + size.x * 0.5 + 0.04
	locations["office"].entrance = Vector3(door_x + Navigation.RADIUS, 0.0, center.z)
	_box(self, Vector3(0.10, 1.55, 1.15), Vector3(door_x, 0.82, center.z), sign_material, "OfficeBlockDoor")
	_box(self, Vector3(0.72, 0.10, 1.55), Vector3(door_x + 0.28, 2.18, center.z), iron, "OfficeCanopy")
	for row in range(3):
		for col in range(3):
			var wz := center.z - 1.45 + float(col) * 1.45
			var wy := 2.15 + float(row) * 1.05
			if row == 0 and col == 1:
				continue
			_box(self, Vector3(0.06, 0.72, 0.72), Vector3(door_x, wy, wz), glass_material, "OfficeWindow_%d_%d" % [row, col])
	_sign_board(Vector3(door_x + 0.08, 4.05, center.z), "公司入口", Vector3(0.0, PI * 0.5, 0.0), "OfficeSign")

func _sign_board(at: Vector3, title: String, rot: Vector3, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	root.rotation = rot
	add_child(root)
	_box(root, Vector3(1.55, 0.48, 0.08), Vector3.ZERO, sign_material, "Board")
	_sign_label(root, title, Vector3(0.0, 0.0, 0.05), 0.0075, false)

func _sign_label(parent: Node, title: String, at: Vector3, pixel: float, follow_camera: bool) -> void:
	var label := Label3D.new()
	label.name = "Label"
	label.text = title
	label.font = sign_font
	label.font_size = 36
	label.pixel_size = pixel
	label.position = at
	label.modulate = Color("fff6e8")
	label.outline_modulate = Color("3a2418")
	label.outline_size = 8
	if follow_camera:
		label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	parent.add_child(label)

func _pinecone(at: Vector3) -> void:
	var root := Node3D.new()
	root.name = "CafePinecone"
	root.position = at
	add_child(root)
	for i in range(3):
		var ball := SphereMesh.new()
		ball.radius = 0.11 - float(i) * 0.018
		ball.height = ball.radius * 2.0
		var node := MeshInstance3D.new()
		node.mesh = ball
		node.position = Vector3(0.0, float(i) * 0.09, 0.0)
		node.material_override = sign_material
		root.add_child(node)

func _make_lamps() -> void:
	for i in range(7):
		var zr := 10.0 - float(i) * 3.7
		var zl := 8.2 - float(i) * 3.7
		if zr <= river_south() or zr >= river_north():
			_lamp(Vector3(2.35, 0.0, zr), "CityLamp_%d" % i)
		if zl <= river_south() or zl >= river_north():
			_lamp(Vector3(-2.35, 0.0, zl), "CityLampL_%d" % i)

func _lamp(at: Vector3, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	add_child(root)
	var pole := CylinderMesh.new()
	pole.top_radius = 0.035
	pole.bottom_radius = 0.06
	pole.height = 2.05
	var pole_node := MeshInstance3D.new()
	pole_node.mesh = pole
	pole_node.position.y = 1.02
	pole_node.material_override = iron
	root.add_child(pole_node)
	var light := SphereMesh.new()
	light.radius = 0.12
	light.height = 0.24
	var light_node := MeshInstance3D.new()
	light_node.mesh = light
	light_node.position.y = 2.08
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("fff4d2")
	glass.roughness = 0.35
	glass.emission_enabled = true
	glass.emission = Color("ffe7a8")
	glass.emission_energy_multiplier = 0.35
	light_node.material_override = glass
	root.add_child(light_node)

func _make_bridge() -> void:
	_box(self, Vector3(6.0, 0.08, RIVER_WIDTH), Vector3(0.0, 0.07, RIVER_Z), bridge_material, "BridgeDeck")
	_rail(Vector3(-RAIL_X, 0.0, RIVER_Z), "BridgeRailL")
	_rail(Vector3(RAIL_X, 0.0, RIVER_Z), "BridgeRailR")

func _rail(at: Vector3, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	add_child(root)
	_box(root, Vector3(RAIL_HALF_WIDTH * 2.0, 0.08, RIVER_WIDTH), Vector3(0.0, 1.12, 0.0), iron, "Top")
	_box(root, Vector3(0.06, 0.06, RIVER_WIDTH), Vector3(0.0, 0.62, 0.0), iron, "Mid")
	for i in range(7):
		_box(root, Vector3(0.07, 1.12, 0.07), Vector3(0.0, 0.58, -2.4 + float(i) * 0.80), iron, "Post_%d" % i)

func _ring_height(id: String) -> float:
	match id:
		"bridge":
			return 0.14
		"cafe", "office":
			return 0.11
		_:
			return 0.09

func arrival_ring_top(id: String) -> float:
	var loc: Dictionary = locations[id]
	var ring := loc.node.get_node("ArrivalRing") as MeshInstance3D
	return ring.global_position.y + ring.get_aabb().size.y * 0.5

func _make_greenery() -> void:
	var trees := [
		Vector3(-4.55, 0.0, 14.4), Vector3(4.55, 0.0, 13.6),
		Vector3(-4.70, 0.0, 8.2), Vector3(8.85, 0.0, 8.6),
		Vector3(-4.60, 0.0, 1.4), Vector3(8.90, 0.0, 0.2),
		Vector3(-4.75, 0.0, -7.2), Vector3(4.65, 0.0, -8.0),
		Vector3(-4.50, 0.0, -14.6), Vector3(4.55, 0.0, -15.0),
	]
	for i in trees.size():
		_tree(trees[i], 0.90 + 0.08 * float(i % 3), "CityTree_%d" % i)
	_bush(Vector3(-8.6, 0.0, 9.6), "HomeBushA")
	_bush(Vector3(-8.2, 0.0, 13.4), "HomeBushB")
	_bush(Vector3(8.4, 0.0, 6.4), "CafeBushA")
	_bush(Vector3(8.8, 0.0, 2.2), "CafeBushB")
	_bench(Vector3(3.45, 0.0, 6.6), -PI * 0.5, "CafeBench")
	_bench(Vector3(-3.45, 0.0, -10.2), PI * 0.5, "OfficeBench")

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
		ball.radius = 0.72 * scale * (1.0 - float(k) * 0.08)
		ball.height = ball.radius * 2.0
		var foliage := MeshInstance3D.new()
		foliage.mesh = ball
		foliage.material_override = leaf_a if k != 1 else leaf_b
		foliage.position = Vector3((k - 1) * 0.28 * scale, (1.72 + float(k) * 0.22) * scale, (k % 2) * 0.18 - 0.08)
		root.add_child(foliage)

func _bush(at: Vector3, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	add_child(root)
	for i in range(3):
		var ball := SphereMesh.new()
		ball.radius = 0.28 + float(i % 2) * 0.06
		ball.height = ball.radius * 2.0
		var node := MeshInstance3D.new()
		node.mesh = ball
		node.position = Vector3((i - 1) * 0.18, 0.28, (i % 2) * 0.12 - 0.04)
		node.material_override = leaf_b if i == 1 else leaf_a
		root.add_child(node)

func _bench(at: Vector3, yaw: float, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	root.rotation.y = yaw
	add_child(root)
	_box(root, Vector3(1.55, 0.07, 0.48), Vector3(0.0, 0.42, 0.04), sign_material, "Seat")
	_box(root, Vector3(1.55, 0.42, 0.07), Vector3(0.0, 0.66, -0.22), sign_material, "Back")
	for x in [-0.62, 0.62]:
		_box(root, Vector3(0.07, 0.42, 0.07), Vector3(x, 0.21, 0.18), iron, "Leg")
		_box(root, Vector3(0.07, 0.42, 0.07), Vector3(x, 0.21, -0.16), iron, "Leg")

func _add_obstacle(center: Vector3, size: Vector3) -> void:
	obstacle_boxes.append(AABB(center - size * 0.5, size))

func _box(parent: Node, size: Vector3, at: Vector3, mat: Material, node_name: String) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.position = at
	node.material_override = mat
	parent.add_child(node)

func get_location(id: String) -> Dictionary:
	return locations.get(id, {})

func nearest_location(position: Vector3, max_distance := 2.2) -> String:
	var best := ""
	var best_distance := max_distance
	for id in route_order:
		var location: Dictionary = locations[id]
		var distance := position.distance_to(location.position)
		# Keep the road marker valid and add a smaller zone on the front
		# sidewalk. Extending the marker radius would also accept the far lane.
		if location.has("entrance"):
			var to_door := position.distance_to(location.entrance)
			if to_door <= DOOR_REACH:
				distance = minf(distance, to_door)
		if distance <= best_distance:
			best = id
			best_distance = distance
	return best

func resolve_actor_position(position: Vector3, radius := Navigation.RADIUS) -> Vector3:
	return navigation.project(position, radius)

func resolve_actor_motion(previous: Vector3, desired: Vector3, radius := Navigation.RADIUS) -> Vector3:
	return navigation.slide(previous, desired, radius)

func follow_waypoint(start: Vector3, leader: Vector3, formation: Vector3) -> Vector3:
	# Clip the formation slot on the leader's side of walls and rails.
	var slot := navigation.slide(leader, formation)
	return navigation.waypoint(start, slot)

func camera_safe_position(pivot: Vector3, desired: Vector3) -> Vector3:
	desired.y = maxf(0.4, desired.y)
	var arm := desired - pivot
	var safe := arm.length()
	for box in obstacle_boxes:
		var hit = box.grow(0.18).intersects_segment(pivot, desired)
		if hit != null:
			safe = minf(safe, maxf(0.0, pivot.distance_to(hit) - 0.06))
	# If a wall would force the lens into the bears, lift it on the same
	# azimuth. Keep a non-zero horizontal component even at a tight corner.
	var direction := arm.normalized()
	var offset := direction * maxf(0.08, safe)
	if safe < 4.6:
		var lift := 1.0 - smoothstep(0.0, 4.6, safe)
		offset.y += 6.5 * lift
	return pivot + offset

func set_actor_shadows(left: Vector2, right: Vector2) -> void:
	if ground_material == null:
		return
	ground_material.set_shader_parameter("left_center", left)
	ground_material.set_shader_parameter("right_center", right)
