extends Node
## Street-only shop fronts. Display only: no collision, lights or actor writes.
const Doors = preload("res://scripts/bear3d_lab/hybrid/doors.gd")
var host
var _font: SystemFont
var _hints := {}

func _ready() -> void:
	host = get_parent()
	call_deferred("_install")

func _install() -> void:
	if host == null or host.world == null:
		return
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(["PingFang SC", "Hiragino Sans GB", "Heiti SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	_font.font_weight = 700
	_cloth_front()
	_mall_front()

func _process(_delta: float) -> void:
	if host == null or host.day_state == null:
		return
	var venue: String = Doors.nearby(host.day_state)
	for id in _hints:
		var label: Label3D = _hints[id]
		label.visible = venue == id and not host.ui_hidden

func _cloth_front() -> void:
	var cream := _mat("f3e0c8", 0.52)
	var rose := _mat("c45c6a", 0.48)
	var ink := _mat("3a2a28", 0.42)
	var root := Node3D.new()
	root.name = "ClothBlock"
	root.position = Vector3(6.55, 0.0, 8.15)
	host.world.add_child(root)
	_box(root, "Hall", Vector3(3.35, 3.05, 2.85), Vector3(0.0, 1.52, 0.0), rose)
	_box(root, "Cap", Vector3(3.55, 0.12, 3.05), Vector3(0.0, 3.12, 0.0), cream)
	_box(root, "Door", Vector3(0.08, 1.28, 0.72), Vector3(-1.72, 0.72, 0.0), ink)
	_box(root, "WindowN", Vector3(0.05, 0.72, 0.62), Vector3(-1.72, 1.78, 0.78), _mat("d5e4f2", 0.22, 0.18))
	_box(root, "WindowS", Vector3(0.05, 0.72, 0.62), Vector3(-1.72, 1.78, -0.78), _mat("d5e4f2", 0.22, 0.18))
	_sign(root, Vector3(-1.78, 2.72, 0.0), "服装店", Vector3(0.0, -PI * 0.5, 0.0))
	_hint("cloth", Doors.SPOTS.cloth + Vector3(0.0, 1.55, 0.0), "E  服装店")

func _mall_front() -> void:
	var stone := _mat("c9b7a1", 0.58)
	var jade := _mat("3d7a72", 0.45)
	var ink := _mat("2b3038", 0.4, 0.2)
	var glass := _mat("d5e4f2", 0.22, 0.18)
	var root := Node3D.new()
	root.name = "MallBlock"
	root.position = Vector3(6.7, 0.0, -8.7)
	host.world.add_child(root)
	_box(root, "Hall", Vector3(3.8, 4.4, 3.6), Vector3(0.0, 2.2, 0.0), stone)
	_box(root, "Cap", Vector3(4.05, 0.14, 3.85), Vector3(0.0, 4.45, 0.0), jade)
	_box(root, "Door", Vector3(0.1, 1.55, 1.15), Vector3(-1.95, 0.82, 0.0), ink)
	_box(root, "Canopy", Vector3(0.7, 0.08, 1.7), Vector3(-2.15, 1.78, 0.0), jade)
	for col in 3:
		_box(root, "Win_%d" % col, Vector3(0.06, 0.78, 0.72), Vector3(-1.95, 2.85, -1.05 + float(col) * 1.05), glass)
	_sign(root, Vector3(-2.02, 3.92, 0.0), "松果商场", Vector3(0.0, -PI * 0.5, 0.0))
	_hint("mall", Doors.SPOTS.mall + Vector3(0.0, 1.62, 0.0), "E  松果商场")

func _hint(id: String, at: Vector3, title: String) -> void:
	var label := Label3D.new()
	label.name = "DoorHint_" + id
	label.text = title
	label.font = _font
	label.font_size = 26
	label.pixel_size = 0.005
	label.position = at
	label.modulate = Color("fff6e8")
	label.outline_modulate = Color("3a2418")
	label.outline_size = 7
	label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	label.visible = false
	host.world.add_child(label)
	_hints[id] = label

func _sign(parent: Node3D, at: Vector3, title: String, rot: Vector3) -> void:
	var board := Node3D.new()
	board.position = at
	board.rotation = rot
	parent.add_child(board)
	_box(board, "Board", Vector3(1.55, 0.42, 0.08), Vector3.ZERO, _mat("5c4135", 0.72))
	var label := Label3D.new()
	label.text = title
	label.font = _font
	label.font_size = 32
	label.pixel_size = 0.0072
	label.position = Vector3(0.0, 0.0, 0.05)
	label.modulate = Color("fff6e8")
	label.outline_modulate = Color("3a2418")
	label.outline_size = 8
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	board.add_child(label)

func _box(parent: Node, id: String, size: Vector3, at: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = id
	node.mesh = mesh
	node.position = at
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

func _mat(hex: String, roughness: float, metallic := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.roughness = roughness
	mat.metallic = metallic
	return mat
