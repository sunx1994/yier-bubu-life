extends CanvasLayer
## Route HUD for the independent phase 03 city skeleton.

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
	_dock(panel, Vector2(384, 196), 10.0, "left")
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.16, 0.20, 0.64)
	for corner in ["top_left", "top_right", "bottom_left", "bottom_right"]:
		style.set("corner_radius_" + corner, 12)
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)
	label = Label.new()
	label.position = Vector2(12, 8)
	label.size = Vector2(360, 140)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_skin(label, 15)
	panel.add_child(label)
	status = Label.new()
	status.position = Vector2(12, 150)
	status.size = Vector2(360, 36)
	_skin(status, 13)
	status.add_theme_color_override("font_color", Color("ffd38b"))
	panel.add_child(status)
	var help_bg := Panel.new()
	_dock(help_bg, Vector2(840, 36), 0.0, "bottom")
	var help_style := StyleBoxFlat.new()
	help_style.bg_color = Color(0.12, 0.16, 0.20, 0.64)
	help_style.corner_radius_top_left = 10
	help_style.corner_radius_top_right = 10
	help_style.corner_radius_bottom_left = 10
	help_style.corner_radius_bottom_right = 10
	help_bg.add_theme_stylebox_override("panel", help_style)
	help_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(help_bg)
	var help := Label.new()
	_dock(help, Vector2(840, 36), 0.0, "bottom")
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skin(help, 13)
	help.text = "WASD 走动  Shift 奔跑  E 到达地点  Tab 切换主控  R 重置  F8 截图  H 隐藏  Esc 退出"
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
	var target: Dictionary = host.world.get_location(host.route_target())
	var target_title: String = str(target.get("title", "路线完成"))
	label.text = "阶段 03 · 松果小镇路线（程序化占位）\n主控  %s    状态  %s\n速度  %.2f m/s    目标  %s\n路线  住宅 → 咖啡店 → 大桥 → 公司" % [
		"一二" if host.controller.lead_id == "yier" else "布布",
		gait,
		speed,
		target_title,
	]
	status.text = host.route_message
