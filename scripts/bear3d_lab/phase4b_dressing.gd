extends Node
## Phase 04.b extras: sidewalk-adjacent parking marks in the car scene only.
## Does not write drive, rider or navigation state.
var host
var _font: SystemFont

func _ready() -> void:
	host = get_parent()
	call_deferred("_install")

func _install() -> void:
	if host == null or host.yier == null or host.world == null:
		return
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(["PingFang SC", "Hiragino Sans GB", "Heiti SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	_font.font_weight = 700
	# Grass just outside the sidewalk. Avoid the 5.4 m lane, the bridge
	# deck, and the usual car-door landing strip around |x| ≈ 3.0.
	_bay("ParkingHome", Vector3(5.90, 0.0, 12.20), 0.0, "家")
	_bay("ParkingCafe", Vector3(-5.90, 0.0, 5.00), PI, "咖啡")
	_bay("ParkingOffice", Vector3(5.90, 0.0, -12.55), 0.0, "公司")

func _bay(id: String, at: Vector3, yaw: float, title: String) -> void:
	if host.world.get_node_or_null(id):
		return
	var root := Node3D.new()
	root.name = id
	root.position = at
	root.rotation.y = yaw
	host.world.add_child(root)
	var cherry := _mat("df2943", 0.36)
	var cream := _mat("fff0ca", 0.48)
	var wine := _mat("901c35", 0.48)
	_box(root, Vector3(1.18, 0.045, 2.05), Vector3(0.0, 0.082, 0.0), cream, "Pad")
	_box(root, Vector3(1.02, 0.014, 0.08), Vector3(0.0, 0.104, 0.86), cherry, "MarkN")
	_box(root, Vector3(1.02, 0.014, 0.08), Vector3(0.0, 0.104, -0.86), cherry, "MarkS")
	_box(root, Vector3(0.08, 0.014, 1.75), Vector3(0.46, 0.104, 0.0), cherry, "MarkE")
	_box(root, Vector3(0.08, 0.014, 1.75), Vector3(-0.46, 0.104, 0.0), cherry, "MarkW")
	_box(root, Vector3(0.08, 0.92, 0.08), Vector3(0.62, 0.48, -1.08), wine, "Post")
	_box(root, Vector3(0.58, 0.40, 0.06), Vector3(0.62, 1.04, -1.08), wine, "Board")
	var letter := Label3D.new()
	letter.name = "P"
	letter.text = "P"
	letter.font = _font
	letter.font_size = 64
	letter.pixel_size = 0.012
	letter.position = Vector3(0.0, 0.22, 0.0)
	letter.modulate = Color("df2943")
	letter.outline_modulate = Color("fff6e8")
	letter.outline_size = 10
	letter.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	root.add_child(letter)
	var label := Label3D.new()
	label.name = "Label"
	label.text = "P  " + title
	label.font = _font
	label.font_size = 30
	label.pixel_size = 0.0052
	label.position = Vector3(0.62, 1.04, -1.04)
	label.modulate = Color("fff6e8")
	label.outline_modulate = Color("5a1424")
	label.outline_size = 8
	label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	root.add_child(label)

func _box(parent: Node, size: Vector3, at: Vector3, mat: Material, label: String) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = at
	node.material_override = mat
	parent.add_child(node)

func _mat(hex: String, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.roughness = roughness
	return mat
