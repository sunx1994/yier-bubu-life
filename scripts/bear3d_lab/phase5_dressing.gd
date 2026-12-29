extends Node
## Phase 05 extras: street windows, photo spots, poses and a local weather trial.
## Reads city_time and photographing. Does not write drive, navigation or saves.
@export var street_only := false
var host
var weather_on := false
var pose_index := 0
var _font: SystemFont
var _signs: Array[StandardMaterial3D] = []
var _panes: Array[StandardMaterial3D] = []
var _spots: Array[Node3D] = []
var _weather: Node3D
var _rain: CPUParticles3D
var _fog: MeshInstance3D
var _hint: CanvasLayer
var _hint_text: Label
var _pose_held := false
var _weather_held := false
var _photo_active := false
var _saved: Array = []

func _ready() -> void:
	host = get_parent()
	call_deferred("_install")

func _install() -> void:
	if host == null or host.world == null or host.yier == null:
		return
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(["PingFang SC", "Hiragino Sans GB", "Heiti SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	_font.font_weight = 700
	_street()
	if street_only:
		return
	_spot("PhotoSpotBridge", Vector3(3.25, 0.0, 0.35), "桥头合影")
	_spot("PhotoSpotBank", Vector3(-3.25, 0.0, -7.20), "河岸合影")
	_make_weather()
	_make_hint()
	_sync()

func _process(_delta: float) -> void:
	if host == null or host.city_time == null:
		return
	_sync()
	if street_only:
		return
	_pose_keys()
	_weather_keys()
	if host.photographing and not _photo_active:
		_enter_photo()
	elif not host.photographing and _photo_active:
		_leave_photo()

func _sync() -> void:
	var lamp: float = host.city_time.lamp_amount
	var dusk_only: float = host.city_time.dusk * (1.0 - host.city_time.night)
	for mat in _signs:
		mat.emission_energy_multiplier = 0.06 + lamp * 0.42 + dusk_only * 0.12
	for mat in _panes:
		mat.emission_energy_multiplier = 0.04 + lamp * 0.35
	if street_only:
		return
	var hide_guides: bool = host.photographing or host.saving
	for spot in _spots:
		spot.visible = not hide_guides
	if _weather:
		var show: bool = weather_on and host.city_time.detailed and not hide_guides
		_weather.visible = show
		if _rain:
			_rain.emitting = show
		if _fog:
			_fog.visible = show
	if _hint:
		var photo_ui := true
		if host.hud and host.hud.get("photo_controls"):
			photo_ui = host.hud.photo_controls.visible
		if host.saving or host.ui_hidden or (host.photographing and host.riders != null):
			_hint.visible = false
		elif host.photographing:
			_hint.visible = photo_ui
			_hint_text.text = ["并肩挥手", "相互对望"][pose_index] + "   ·   G 切换"
		else:
			_hint.visible = true
			_hint_text.text = _hint_line()

func _hint_line() -> String:
	var raining: bool = weather_on and host.city_time.detailed
	if raining:
		return "细雨 开   ·   N 关闭   ·   仅河岸"
	if weather_on and not host.city_time.detailed:
		return "细雨已随轻量关闭   ·   Q 恢复精细"
	var near := _nearest_spot()
	if near != "" and host.riders == null:
		return near + "   ·   P 拍照   ·   G 姿势"
	return "N 河岸细雨（默认关）"

func _nearest_spot() -> String:
	var here: Vector3 = host.controller.lead().position if host.riders == null else host.drive.center
	for spot in _spots:
		if here.distance_to(spot.position) < 2.4:
			return spot.get_node("Label").text
	return ""

func _pose_keys() -> void:
	var pressed := Input.is_key_pressed(KEY_G)
	if pressed and not _pose_held and host.photographing and host.riders == null:
		pose_index = 1 - pose_index
		_apply_pose()
	_pose_held = pressed

func _weather_keys() -> void:
	var pressed := Input.is_key_pressed(KEY_N)
	if pressed and not _weather_held:
		weather_on = not weather_on
		if not host.city_time.detailed:
			weather_on = false
	_weather_held = pressed

func _enter_photo() -> void:
	_photo_active = true
	_saved.clear()
	for actor in [host.yier, host.bubu]:
		_saved.append(_capture(actor))
	pose_index = 0
	if host.riders == null:
		_apply_pose()

func _leave_photo() -> void:
	for i in _saved.size():
		_restore([host.yier, host.bubu][i], _saved[i])
	_saved.clear()
	_photo_active = false
	pose_index = 0

func _apply_pose() -> void:
	if host.riders != null:
		return
	for actor in [host.yier, host.bubu]:
		actor.set_pose("hello" if pose_index == 0 else "together")

func _capture(actor) -> Dictionary:
	var bones := {}
	var rig: Skeleton3D = actor.bear.rig
	for joint in actor.BODY_JOINTS:
		bones[joint] = rig.get_bone_pose_rotation(rig.find_bone(joint))
	return {"pose": actor.pose_name, "bones": bones}

func _restore(actor, snap: Dictionary) -> void:
	actor.pose_name = snap["pose"]
	var rig: Skeleton3D = actor.bear.rig
	var bones: Dictionary = snap["bones"]
	for joint in bones:
		rig.set_bone_pose_rotation(rig.find_bone(joint), bones[joint])
	rig.force_update_all_bone_transforms()

func _street() -> void:
	var wood := _mat("6a3c28", 0.62)
	var cream := _mat("fff1d2", 0.48)
	var iron := _mat("2b3038", 0.4, 0.35)
	var panes: Array[MeshInstance3D] = []
	for node in host.world.get_children():
		if node is MeshInstance3D and (node.name.begins_with("HomeWindow") or node.name.begins_with("CafeWindow") or node.name.begins_with("OfficeWindow")):
			panes.append(node)
	for pane in panes:
		var outward := -1.0 if pane.name.begins_with("Cafe") else 1.0
		_window_dress(pane, outward, wood, cream)
	_home_sign(cream)
	_cafe_front(cream)
	_office_sign(iron)

func _window_dress(pane: MeshInstance3D, outward: float, wood: Material, cream: Material) -> void:
	var size: Vector3 = (pane.mesh as BoxMesh).size
	var x := outward * (size.x * 0.5 + 0.018)
	_box(pane, pane.name + "Frame", Vector3(0.03, 0.04, size.z + 0.08), Vector3(x, size.y * 0.5 + 0.01, 0.0), wood)
	_box(pane, pane.name + "FrameL", Vector3(0.03, size.y + 0.08, 0.04), Vector3(x, 0.0, -size.z * 0.5), wood)
	_box(pane, pane.name + "FrameR", Vector3(0.03, size.y + 0.08, 0.04), Vector3(x, 0.0, size.z * 0.5), wood)
	_box(pane, pane.name + "Sill", Vector3(0.08, 0.035, size.z + 0.12), Vector3(x + outward * 0.03, -size.y * 0.5 - 0.02, 0.0), cream)
	_box(pane, pane.name + "BarH", Vector3(0.016, 0.016, size.z * 0.78), Vector3(x, 0.0, 0.0), cream)
	_box(pane, pane.name + "BarV", Vector3(0.016, size.y * 0.78, 0.016), Vector3(x, 0.0, 0.0), cream)
	var glow := _emit_mat("ffd89a", 0.05)
	_panes.append(glow)
	_box(pane, pane.name + "Glow", Vector3(0.008, size.y * 0.68, size.z * 0.68), Vector3(-outward * 0.04, 0.0, 0.0), glow)

func _home_sign(cream: Material) -> void:
	var block: Node3D = host.world.get_node("HomeBlock")
	var root := _board(block, "HomeLampSign", Vector3(-4.00, 1.08, 12.55), PI * 0.5, Vector2(0.68, 0.24), "暖灯")
	_box(root, "Bracket", Vector3(0.04, 0.18, 0.04), Vector3(0.0, 0.24, -0.02), cream)

func _cafe_front(cream: Material) -> void:
	var block: Node3D = host.world.get_node("CafeBlock")
	var door := 3.86
	_box(block, "CafeShelf", Vector3(0.16, 0.04, 0.62), Vector3(door + 0.10, 1.48, 5.35) - block.position, cream)
	_board(block, "CafeLampSign", Vector3(door - 0.10, 2.52, 4.2), -PI * 0.5, Vector2(0.72, 0.22), "营业中")
	_board(block, "CafeHours", Vector3(door - 0.06, 0.98, 2.55), -PI * 0.5, Vector2(0.48, 0.16), "今日特供")

func _office_sign(iron: Material) -> void:
	var block: Node3D = host.world.get_node("OfficeBlock")
	var door := -3.96
	var root := _board(block, "OfficeLampSign", Vector3(door + 0.14, 1.62, block.position.z + 0.72), PI * 0.5, Vector2(0.42, 0.22), "值班")
	_box(root, "Rail", Vector3(0.04, 0.28, 0.04), Vector3(0.12, 0.18, 0.0), iron)

func _board(parent: Node3D, id: String, at: Vector3, yaw: float, extent: Vector2, title: String) -> Node3D:
	var root := Node3D.new()
	root.name = id
	root.position = at - parent.position
	root.rotation.y = yaw
	parent.add_child(root)
	var face := _emit_mat("ffb25c", 0.16)
	_signs.append(face)
	_box(root, "Board", Vector3(extent.x, extent.y, 0.05), Vector3.ZERO, face)
	var label := Label3D.new()
	label.name = "Label"
	label.text = title
	label.font = _font
	label.font_size = 32
	label.pixel_size = 0.005
	label.position = Vector3(0.0, 0.0, 0.032)
	label.modulate = Color("fff6e8")
	label.outline_modulate = Color("4a1d18")
	label.outline_size = 8
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	root.add_child(label)
	return root

func _spot(id: String, at: Vector3, title: String) -> void:
	var root := Node3D.new()
	root.name = id
	root.position = at
	host.world.add_child(root)
	_spots.append(root)
	var cream := _mat("fff4dc", 0.5)
	var wine := _mat("8a3a3a", 0.4)
	_box(root, "Pad", Vector3(0.95, 0.04, 0.95), Vector3(0.0, 0.07, 0.0), cream)
	_box(root, "Mark", Vector3(0.08, 0.02, 0.62), Vector3(0.0, 0.10, 0.0), wine)
	_box(root, "Mark2", Vector3(0.62, 0.02, 0.08), Vector3(0.0, 0.10, 0.0), wine)
	var letter := Label3D.new()
	letter.name = "P"
	letter.text = "合"
	letter.font = _font
	letter.font_size = 48
	letter.pixel_size = 0.01
	letter.position = Vector3(0.0, 0.22, 0.0)
	letter.modulate = Color("8a3a3a")
	letter.outline_modulate = Color("fff6e8")
	letter.outline_size = 8
	letter.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	root.add_child(letter)
	var label := Label3D.new()
	label.name = "Label"
	label.text = title
	label.font = _font
	label.font_size = 28
	label.pixel_size = 0.005
	label.position = Vector3(0.0, 0.92, 0.0)
	label.modulate = Color("fff6e8")
	label.outline_modulate = Color("3a2418")
	label.outline_size = 8
	label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	root.add_child(label)

func _make_weather() -> void:
	_weather = Node3D.new()
	_weather.name = "RiverWeather"
	_weather.position = Vector3(8.4, 2.4, -3.4)
	_weather.visible = false
	host.world.add_child(_weather)
	var drop := BoxMesh.new()
	drop.size = Vector3(0.025, 0.16, 0.025)
	var rain_mat := StandardMaterial3D.new()
	rain_mat.albedo_color = Color(0.72, 0.82, 0.95, 0.42)
	rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_mat.roughness = 0.2
	_rain = CPUParticles3D.new()
	_rain.name = "Rain"
	_rain.amount = 90
	_rain.lifetime = 1.35
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain.emission_box_extents = Vector3(2.6, 0.18, 2.8)
	_rain.direction = Vector3(0.08, -1.0, 0.0)
	_rain.spread = 6.0
	_rain.gravity = Vector3(0.0, -11.0, 0.0)
	_rain.initial_velocity_min = 4.5
	_rain.initial_velocity_max = 7.0
	_rain.mesh = drop
	_rain.material_override = rain_mat
	_rain.emitting = false
	_rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_weather.add_child(_rain)
	var fog_mesh := QuadMesh.new()
	fog_mesh.size = Vector2(4.4, 1.6)
	_fog = MeshInstance3D.new()
	_fog.name = "Mist"
	_fog.mesh = fog_mesh
	_fog.position = Vector3(0.0, -0.85, 0.0)
	_fog.rotation.x = -0.18
	var fog_mat := StandardMaterial3D.new()
	fog_mat.albedo_color = Color(0.78, 0.84, 0.9, 0.09)
	fog_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fog_mat.roughness = 1.0
	fog_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fog_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_fog.material_override = fog_mat
	_fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_weather.add_child(_fog)

func _make_hint() -> void:
	_hint = CanvasLayer.new()
	_hint.layer = 22
	add_child(_hint)
	var card := Panel.new()
	_hint.add_child(card)
	card.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	card.offset_left = 18
	card.offset_top = -52
	card.offset_right = 340
	card.offset_bottom = -16
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("123435dd")
	style.set_corner_radius_all(14)
	card.add_theme_stylebox_override("panel", style)
	_hint_text = Label.new()
	card.add_child(_hint_text)
	_hint_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hint_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_text.add_theme_color_override("font_color", Color("fff9e9"))
	var face := SystemFont.new()
	face.font_names = PackedStringArray(["PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	face.font_weight = 600
	_hint_text.add_theme_font_override("font", face)
	_hint_text.add_theme_font_size_override("font_size", 14)

func _box(parent: Node, label: String, size: Vector3, at: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = label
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

func _emit_mat(hex: String, energy: float) -> StandardMaterial3D:
	var mat := _mat(hex, 0.35)
	mat.emission_enabled = true
	mat.emission = Color(hex)
	mat.emission_energy_multiplier = energy
	return mat
