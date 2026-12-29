extends "res://scripts/bear3d_lab/phase4b_hud.gd"
## Phase 05 keeps driving controls, with a separate photo overlay.
var clock: Label
var photo_controls: Panel
var shutter_note: Label

func build(host) -> void:
	super.build(host)
	root.get_child(0).get_child(0).text = "松果小镇   /   05"
	var strip := _card(Vector2(-193,20), Vector2(386,64))
	strip.set_anchors_preset(Control.PRESET_CENTER_TOP, true)
	clock = _text(strip, Rect2(4,5,378,26),16,HONEY)
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var guide := _text(strip, Rect2(4,31,378,26),14,PAPER,"T 时段     Y 自动     Q 画质     P 双人拍照")
	guide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	photo_controls = _card(Vector2(-288,-76),Vector2(576,58),Vector2(0.5,1))
	photo_controls.reparent(self, false)
	photo_controls.visible = false
	shutter_note = _text(photo_controls,Rect2(6,3,564,25),15,HONEY)
	shutter_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var hint := _text(photo_controls,Rect2(6,28,564,24),14,PAPER,"拖动环绕    滚轮缩放    V 构图    H 隐藏    空格 / F8 拍照    P / Esc 返回")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func refresh(host) -> void:
	super.refresh(host)
	if clock:
		var city = host.city_time
		clock.text = "滨河   ·   %s      /      %s      /      %s" % [city.NAMES[city.period()],
			"自动流转" if city.automatic else "固定时段", "精细" if city.detailed else "轻量"]

func photo_hint(host, message := "") -> void:
	var city = host.city_time
	shutter_note.text = message if message != "" else "双人合影    /    %s    ·    %s" % [city.NAMES[city.period()],
		["正面","斜侧","远景"][host.photo.shot]]
