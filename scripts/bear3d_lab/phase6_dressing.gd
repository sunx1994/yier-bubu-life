extends Node
## Visual extras for the shared workday. Reads host.life each frame.
## Does not step time, pay, accept orders or write actor coordinates.
const Life = preload("res://scripts/bear3d_lab/life/day.gd")
var host
var _font: SystemFont
var _bag: MeshInstance3D
var _talks := {}
var _flags := {}

func _ready() -> void:
	host = get_parent()
	call_deferred("_install")

func _install() -> void:
	if host == null or host.world == null or host.bubu == null:
		return
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(["PingFang SC", "Hiragino Sans GB", "Heiti SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	_font.font_weight = 700
	_bag = _make_bag(host.bubu)
	_talks["yier"] = _bubble(host.yier, "TalkYier")
	_talks["bubu"] = _bubble(host.bubu, "TalkBubu")
	_stall()
	_office_prop()
	_home_basket()
	_flag("cafe", Vector3(3.55, 1.55, 4.2), "取餐处")
	_flag("bridge", Vector3(3.15, 1.35, -3.4), "桥头摊")
	_flag("home", Vector3(-3.55, 1.35, 11.5), "便当")
	_flag("office", Vector3(-3.55, 1.45, -12.0), "收件")

func _process(_delta: float) -> void:
	var life: Life = host.life if host else null
	if life == null or _bag == null:
		return
	var on_order: bool = life.bubu.activity in Life.ON_ORDER
	_bag.visible = on_order
	var fresh: bool = life.ticks - life.event_at < 16 * Life.MINUTE
	for id in _talks:
		var bubble: Label3D = _talks[id]
		var p: Life.Person = life.yier if id == "yier" else life.bubu
		var line := _line(life, p)
		bubble.text = line
		bubble.visible = fresh and line != "" and not host.ui_hidden
	var dest := ""
	if on_order:
		dest = life.destination(life.bubu)
	for id in _flags:
		var node: Node3D = _flags[id]
		node.visible = dest == id

func _line(life: Life, p: Life.Person) -> String:
	if "一二" in life.event and p.id != "yier":
		return ""
	if "布布" in life.event and p.id != "bubu":
		return ""
	match p.activity:
		"commute":
			return "去公司啦"
		"pickup":
			return "去取餐"
		"preparing":
			return "等餐中"
		"deliver":
			return "送到了就好"
		"meeting":
			return "去接你"
		"waiting":
			return "我在这等"
		"stroll":
			return "随便走走"
		"break":
			return "补一补"
	return life.event if p == life.lead() else ""

func _make_bag(actor: Node3D) -> MeshInstance3D:
	var bag := MeshInstance3D.new()
	bag.name = "DeliveryBag"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.22, 0.26, 0.16)
	bag.mesh = mesh
	bag.position = Vector3(0.18, 0.78, -0.22)
	bag.rotation_degrees = Vector3(-8, 12, 6)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("8a3a3a")
	mat.roughness = 0.55
	bag.material_override = mat
	bag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	actor.add_child(bag)
	var strap := MeshInstance3D.new()
	var strap_mesh := BoxMesh.new()
	strap_mesh.size = Vector3(0.04, 0.28, 0.02)
	strap.mesh = strap_mesh
	strap.position = Vector3(0.0, 0.18, 0.02)
	var strap_mat := StandardMaterial3D.new()
	strap_mat.albedo_color = Color("5c2a28")
	strap.material_override = strap_mat
	strap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bag.add_child(strap)
	bag.visible = false
	return bag

func _bubble(actor: Node3D, id: String) -> Label3D:
	var label := Label3D.new()
	label.name = id
	label.font = _font
	label.font_size = 28
	label.pixel_size = 0.0048
	label.position = Vector3(0.0, 1.92, 0.0)
	label.modulate = Color("fff6e8")
	label.outline_modulate = Color("3a2418")
	label.outline_size = 8
	label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	label.visible = false
	actor.add_child(label)
	return label

func _stall() -> void:
	var cream := _mat("fff1d2", 0.5)
	var wine := _mat("8a3a3a", 0.45)
	var iron := _mat("3a4148", 0.4, 0.3)
	var root := Node3D.new()
	root.name = "BridgeNutStall"
	root.position = Vector3(3.18, 0.0, -3.42)
	host.world.add_child(root)
	_box(root, "Cart", Vector3(0.72, 0.08, 0.48), Vector3(0.0, 0.46, 0.0), cream)
	_box(root, "Pan", Vector3(0.42, 0.06, 0.32), Vector3(0.0, 0.54, 0.0), wine)
	_box(root, "PostL", Vector3(0.05, 0.9, 0.05), Vector3(-0.28, 0.52, -0.16), iron)
	_box(root, "PostR", Vector3(0.05, 0.9, 0.05), Vector3(0.28, 0.52, -0.16), iron)
	_box(root, "Awning", Vector3(0.86, 0.04, 0.56), Vector3(0.0, 1.02, 0.0), wine)
	var title := Label3D.new()
	title.text = "糖炒栗"
	title.font = _font
	title.font_size = 28
	title.pixel_size = 0.005
	title.position = Vector3(0.0, 1.16, 0.0)
	title.modulate = Color("fff6e8")
	title.outline_modulate = Color("4a1d18")
	title.outline_size = 7
	title.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	root.add_child(title)

func _office_prop() -> void:
	var block: Node3D = host.world.get_node_or_null("OfficeBlock")
	if block == null:
		return
	var iron := _mat("2b3038", 0.4, 0.35)
	var cream := _mat("fff1d2", 0.5)
	var crate := _box(block, "OfficeInTray", Vector3(0.36, 0.08, 0.28), Vector3(2.22, -1.55, 0.95), iron)
	_box(crate, "Paper", Vector3(0.24, 0.02, 0.18), Vector3(0.0, 0.06, 0.0), cream)

func _home_basket() -> void:
	var block: Node3D = host.world.get_node_or_null("HomeBlock")
	if block == null:
		return
	var wood := _mat("6a3c28", 0.62)
	_box(block, "LunchCrate", Vector3(0.28, 0.16, 0.22), Vector3(2.05, -0.95, 0.9), wood)

func _flag(place: String, at: Vector3, title: String) -> void:
	var root := Node3D.new()
	root.name = "TaskFlag_" + place
	root.position = at
	root.visible = false
	host.world.add_child(root)
	_flags[place] = root
	var cream := _mat("fff4dc", 0.5)
	_box(root, "Pad", Vector3(0.42, 0.03, 0.42), Vector3(0.0, 0.04, 0.0), cream)
	var label := Label3D.new()
	label.text = title
	label.font = _font
	label.font_size = 26
	label.pixel_size = 0.005
	label.position = Vector3(0.0, 0.62, 0.0)
	label.modulate = Color("fff6e8")
	label.outline_modulate = Color("3a2418")
	label.outline_size = 7
	label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	root.add_child(label)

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
