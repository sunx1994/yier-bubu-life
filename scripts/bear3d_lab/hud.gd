extends CanvasLayer
## Observation-room panel. Uses the same system fonts as the original game.

const Actor = preload("res://scripts/bear3d_lab/actor.gd")
var lab
var root: Control
var fps_label: Label
var help_label: Label
var status_label: Label
var face: SystemFont
var widgets := {}

func build(host) -> void:
	lab = host
	layer = 20
	face = SystemFont.new()
	face.font_names = PackedStringArray(["PingFang SC", "Hiragino Sans GB", "Heiti SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	face.font_weight = 600
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_panel(Vector2(228, 508), 8.0, [
		["角色", ["一二", "布布", "双熊"], "mode"],
		["换装对象", ["一二", "布布"], "focus"],
		["套装", ["基础玩偶", "整套睡衣", "情侣睡衣"], "suit"],
		["上衣", "slot_Top"],
		["裤子", "slot_Pants"],
		["鞋", "slot_Shoes"],
		["背包", "slot_Pack"],
		["布布小星星", "stars"],
		["姿势", ["站立", "打招呼", "伸手", "坐姿", "对望"], "pose"],
	], "left")
	_panel(Vector2(220, 400), 8.0, [
		["画质", ["A 轻量", "B 短绒", "C 近景"], "quality"],
		["贴图", ["512", "1024", "2048"], "nap"],
		["灯光", ["棚拍", "白天", "黄昏", "夜晚"], "light"],
		["机位", ["正面", "左前45", "侧面", "背面", "近景", "跟随"], "camera"],
		["自动旋转", "auto"],
		["截图", "shot"],
	], "right")
	fps_label = _label(Vector2(220, 92), 416.0, "right")
	status_label = _label(Vector2(220, 44), 512.0, "right")
	help_label = _label(Vector2(760, 40), 0.0, "bottom")
	help_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help_label.text = "拖动旋转  滚轮缩放  空格机位  Q画质  L灯光  H隐藏  R旋转  F8截图  Esc退出"
	refresh()

func _dock(control: Control, size: Vector2, y: float, side: String) -> void:
	control.size = size
	match side:
		"right":
			control.anchor_left = 1.0
			control.anchor_top = 0.0
			control.anchor_right = 1.0
			control.anchor_bottom = 0.0
			control.offset_left = -8.0 - size.x
			control.offset_top = y
			control.offset_right = -8.0
			control.offset_bottom = y + size.y
		"bottom":
			control.anchor_left = 0.5
			control.anchor_top = 1.0
			control.anchor_right = 0.5
			control.anchor_bottom = 1.0
			control.offset_left = -size.x * 0.5
			control.offset_top = -48.0
			control.offset_right = size.x * 0.5
			control.offset_bottom = -8.0
		_:
			control.anchor_left = 0.0
			control.anchor_top = 0.0
			control.anchor_right = 0.0
			control.anchor_bottom = 0.0
			control.offset_left = 8.0
			control.offset_top = y
			control.offset_right = 8.0 + size.x
			control.offset_bottom = y + size.y

func _panel(size: Vector2, top: float, rows: Array, side: String) -> void:
	var panel := Panel.new()
	_dock(panel, size, top, side)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.14, 0.11, 0.46)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)
	var y := 8.0
	for row in rows:
		var title := Label.new()
		title.text = String(row[0])
		title.position = Vector2(10, y)
		title.size = Vector2(size.x - 20, 16)
		_skin_label(title, 12)
		panel.add_child(title)
		y += 16
		if row.size() == 2 and typeof(row[1]) == TYPE_STRING:
			var btn := Button.new()
			btn.position = Vector2(10, y)
			btn.size = Vector2(size.x - 20, 24)
			_skin_button(btn)
			var key := String(row[1])
			if key.begins_with("slot_") or key in ["stars", "auto"]:
				btn.toggle_mode = true
			btn.pressed.connect(_pressed.bind(key, btn))
			widgets[key] = btn
			panel.add_child(btn)
			y += 28
		else:
			var options: Array = row[1]
			var key2 := String(row[2])
			var box := HBoxContainer.new()
			box.position = Vector2(10, y)
			box.size = Vector2(size.x - 20, 24)
			box.add_theme_constant_override("separation", 3)
			panel.add_child(box)
			var group: Array[Button] = []
			for opt in options:
				var btn2 := Button.new()
				btn2.text = String(opt)
				btn2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				btn2.toggle_mode = true
				_skin_button(btn2)
				btn2.pressed.connect(_choice.bind(key2, String(opt)))
				box.add_child(btn2)
				group.append(btn2)
			widgets[key2] = group
			y += 30

func _label(size: Vector2, y: float, side: String) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_skin_label(label, 13)
	var bg := Panel.new()
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dock(bg, size, y, side)
	_dock(label, size, y, side)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.14, 0.11, 0.62)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	bg.add_theme_stylebox_override("panel", style)
	root.add_child(bg)
	root.add_child(label)
	return label

func _skin_label(label: Label, size: int) -> void:
	label.add_theme_font_override("font", face)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("fff6e8"))

func _skin_button(btn: Button) -> void:
	btn.add_theme_font_override("font", face)
	btn.add_theme_font_size_override("font_size", 12)
	var up := StyleBoxFlat.new()
	up.bg_color = Color("5c4033bb")
	up.corner_radius_top_left = 7
	up.corner_radius_top_right = 7
	up.corner_radius_bottom_left = 7
	up.corner_radius_bottom_right = 7
	var down: StyleBoxFlat = up.duplicate()
	down.bg_color = Color("c47a4e")
	btn.add_theme_stylebox_override("normal", up)
	btn.add_theme_stylebox_override("hover", down)
	btn.add_theme_stylebox_override("pressed", down)
	btn.add_theme_color_override("font_color", Color("fff6e8"))

func _pressed(key: String, btn: Button) -> void:
	match key:
		"slot_Top": lab.toggle_slot("Top")
		"slot_Pants": lab.toggle_slot("Pants")
		"slot_Shoes": lab.toggle_slot("Shoes")
		"slot_Pack": lab.toggle_slot("Pack")
		"stars": lab.set_stars(btn.button_pressed)
		"auto": lab.set_auto_rotate(btn.button_pressed)
		"shot": lab.screenshot()
	refresh()

func _choice(key: String, option: String) -> void:
	match key:
		"mode":
			lab.set_mode({"一二": "yier", "布布": "bubu", "双熊": "pair"}[option])
		"focus":
			lab.set_focus("yier" if option == "一二" else "bubu")
		"suit":
			lab.set_suit({"基础玩偶": "base", "整套睡衣": "pajamas", "情侣睡衣": "couple"}[option])
		"pose":
			lab.set_pose({"站立": "rest", "打招呼": "hello", "伸手": "reach", "坐姿": "sit", "对望": "together"}[option])
		"quality":
			lab.set_quality(option.substr(0, 1))
		"nap":
			lab.set_nap_size(int(option))
		"light":
			lab.set_light({"棚拍": "studio", "白天": "day", "黄昏": "dusk", "夜晚": "night"}[option])
		"camera":
			lab.set_camera({"正面": "front", "左前45": "left45", "侧面": "side", "背面": "back", "近景": "close", "跟随": "follow"}[option])
	refresh()

func tick(fps: float, frame_ms: float, draws: float) -> void:
	if fps_label:
		fps_label.text = "FPS %.1f\n帧 %.1f ms   绘制 %d\n画质 %s  灯光 %s  机位 %s" % [
			fps, frame_ms, int(draws), lab.quality, lab.lights.current, lab.rig.current
		]

func refresh() -> void:
	if lab == null:
		return
	_select("mode", {"yier": "一二", "bubu": "布布", "pair": "双熊"}[lab.mode])
	_select("focus", "一二" if lab.focus_id == "yier" else "布布")
	_select("suit", lab.current_suit_label())
	var actor: Actor = lab.focused()
	_select("pose", {"rest": "站立", "hello": "打招呼", "reach": "伸手", "sit": "坐姿", "together": "对望"}.get(actor.pose_name, "站立"))
	_select("quality", {"A": "A 轻量", "B": "B 短绒", "C": "C 近景"}[lab.quality])
	_select("nap", str(lab.nap_size))
	_select("light", {"studio": "棚拍", "day": "白天", "dusk": "黄昏", "night": "夜晚"}[lab.lights.current])
	if lab.rig.current in ["front", "left45", "side", "back", "close", "follow"]:
		_select("camera", {"front": "正面", "left45": "左前45", "side": "侧面", "back": "背面", "close": "近景", "follow": "跟随"}[lab.rig.current])
	else:
		_select("camera", "")
	_toggle("slot_Top", actor.slot_on("Top"), "上衣")
	_toggle("slot_Pants", actor.slot_on("Pants"), "裤子")
	_toggle("slot_Shoes", actor.slot_on("Shoes"), "鞋")
	_toggle("slot_Pack", actor.slot_on("Pack"), "背包")
	_toggle("stars", lab.bubu.stars_on, "布布小星星")
	_toggle("auto", lab.rig.auto, "自动旋转")
	if widgets.has("shot"):
		widgets["shot"].text = "截图"
	if status_label:
		status_label.text = lab.screenshot_note

func _select(key: String, label: String) -> void:
	if not widgets.has(key):
		return
	for btn: Button in widgets[key]:
		btn.button_pressed = label != "" and (btn.text == label or btn.text.begins_with(label))

func _toggle(key: String, on: bool, caption: String) -> void:
	if not widgets.has(key):
		return
	var btn: Button = widgets[key]
	btn.button_pressed = on
	btn.text = caption + ("  开" if on else "  关")

func set_hidden(hidden: bool) -> void:
	root.visible = not hidden
