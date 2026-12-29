extends CanvasLayer
## Small HUD for the handhold and hug prototype.

var root: Control
var label: Label
var status: Label
var face: SystemFont

func build(host) -> void:
	layer = 20
	face = SystemFont.new()
	face.font_names = PackedStringArray(["PingFang SC", "Hiragino Sans GB", "Heiti SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	face.font_weight = 600
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var panel := Panel.new()
	_dock(panel, Vector2(350, 178), 10.0, "left")
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.12, 0.10, 0.60)
	for corner in ["top_left", "top_right", "bottom_left", "bottom_right"]:
		style.set("corner_radius_" + corner, 12)
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)
	label = Label.new()
	label.position = Vector2(12, 8)
	label.size = Vector2(326, 128)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_skin(label, 15)
	panel.add_child(label)
	status = Label.new()
	status.position = Vector2(12, 138)
	status.size = Vector2(326, 30)
	_skin(status, 13)
	status.add_theme_color_override("font_color", Color("ffd38b"))
	panel.add_child(status)
	var help_bg := Panel.new()
	_dock(help_bg, Vector2(850, 36), 0.0, "bottom")
	var help_style := StyleBoxFlat.new()
	help_style.bg_color = Color(0.16, 0.12, 0.10, 0.60)
	for corner in ["top_left", "top_right", "bottom_left", "bottom_right"]:
		help_style.set("corner_radius_" + corner, 10)
	help_bg.add_theme_stylebox_override("panel", help_style)
	help_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(help_bg)
	var help := Label.new()
	_dock(help, Vector2(850, 36), 0.0, "bottom")
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skin(help, 13)
	help.text = "WASD 走动  Shift 奔跑  G 牵手  E 拥抱  Tab 切换主控  R 重置  F8 截图  H 隐藏  Esc 退出"
	root.add_child(help)
	refresh(host)

func _dock(control: Control, size: Vector2, y: float, side: String) -> void:
	control.size = size
	if side == "bottom":
		control.anchor_left = 0.5
		control.anchor_top = 1.0
		control.anchor_right = 0.5
		control.anchor_bottom = 1.0
		control.offset_left = -size.x * 0.5
		control.offset_top = -44.0
		control.offset_right = size.x * 0.5
		control.offset_bottom = -8.0
	else:
		control.anchor_left = 0.0
		control.anchor_top = 0.0
		control.anchor_right = 0.0
		control.anchor_bottom = 0.0
		control.offset_left = 10.0
		control.offset_top = y
		control.offset_right = 10.0 + size.x
		control.offset_bottom = y + size.y

func _skin(node: Label, size: int) -> void:
	node.add_theme_font_override("font", face)
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", Color("fff6e8"))

func set_hidden(hidden: bool) -> void:
	if root:
		root.visible = not hidden

func refresh(host) -> void:
	if label == null or host == null or host.controller == null:
		return
	var gait := "静止"
	if host.controller.state == "walk":
		gait = "步行"
	elif host.controller.state == "run":
		gait = "奔跑"
	var speed := 0.0
	if host.controller.state == "walk":
		speed = host.controller.walk_speed
	elif host.controller.state == "run":
		speed = host.controller.run_speed
	label.text = "阶段 02.b · 情侣互动小样\n主控  %s    模式  %s\n状态  %s    %.2f m/s\n距离  %.2f m    牵手/拥抱可随时结束" % [
		"一二" if host.controller.lead_id == "yier" else "布布",
		host.interaction.mode,
		gait,
		speed,
		host.yier.global_position.distance_to(host.bubu.global_position),
	]
	status.text = host.interaction.message
