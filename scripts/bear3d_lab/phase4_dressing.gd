extends Node
## Phase 04.a extras: couple helmets and sidewalk parking marks.
## Does not write drive, rider or navigation state.
const Helmet = preload("res://scripts/bear3d_lab/couple_helmet.gd")
var host
var helmets_on := true
var _c_held := false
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
	_helmet(host.yier)
	_helmet(host.bubu)
	_bay("ParkingHome", Vector3(3.55, 0.0, 13.35), 0.0, "家")
	_bay("ParkingCafe", Vector3(-3.55, 0.0, 5.55), PI, "咖啡")
	_bay("ParkingOffice", Vector3(3.55, 0.0, -13.45), 0.0, "公司")
	_sync()

func _process(_delta: float) -> void:
	if host == null:
		return
	var pressed := Input.is_key_pressed(KEY_C)
	if pressed and not _c_held:
		helmets_on = not helmets_on
		if host.has_method("_notify"):
			host._notify("头盔已打开" if helmets_on else "头盔已收起")
	_c_held = pressed
	_sync()

func _sync() -> void:
	var riding: bool = host.riders != null
	for actor in [host.yier, host.bubu]:
		var node: Node = actor.bear.rig.get_node_or_null("CoupleHelmet")
		if node:
			node.visible = helmets_on and riding

func _helmet(actor) -> void:
	if actor.bear.rig.get_node_or_null("CoupleHelmet"):
		return
	var attach := BoneAttachment3D.new()
	attach.name = "CoupleHelmet"
	attach.bone_name = "HatAnchor"
	actor.bear.rig.add_child(attach)
	var shell := Helmet.new()
	attach.add_child(shell)
	shell.configure(actor.actor_id)

func _bay(id: String, at: Vector3, yaw: float, title: String) -> void:
	if host.world.get_node_or_null(id):
		return
	var root := Node3D.new()
	root.name = id
	root.position = at
	root.rotation.y = yaw
	host.world.add_child(root)
	var mint := _mat("8ff3d2", 0.48)
	var deep := _mat("1d6f63", 0.48)
	var cream := _mat("fff4dc", 0.6)
	_box(root, Vector3(1.28, 0.045, 2.25), Vector3(0.0, 0.082, 0.0), mint, "Pad")
	_box(root, Vector3(1.12, 0.014, 0.08), Vector3(0.0, 0.104, 0.96), cream, "MarkN")
	_box(root, Vector3(1.12, 0.014, 0.08), Vector3(0.0, 0.104, -0.96), cream, "MarkS")
	_box(root, Vector3(0.08, 0.014, 1.95), Vector3(0.52, 0.104, 0.0), cream, "MarkE")
	_box(root, Vector3(0.08, 0.014, 1.95), Vector3(-0.52, 0.104, 0.0), cream, "MarkW")
	_box(root, Vector3(0.08, 0.92, 0.08), Vector3(0.68, 0.48, -1.18), deep, "Post")
	_box(root, Vector3(0.58, 0.40, 0.06), Vector3(0.68, 1.04, -1.18), deep, "Board")
	var letter := Label3D.new()
	letter.name = "P"
	letter.text = "P"
	letter.font = _font
	letter.font_size = 64
	letter.pixel_size = 0.012
	letter.position = Vector3(0.0, 0.22, 0.0)
	letter.modulate = Color("1d6f63")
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
	label.position = Vector3(0.68, 1.04, -1.14)
	label.modulate = Color("fff6e8")
	label.outline_modulate = Color("1a4038")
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
