extends "res://scripts/bear3d_lab/phase3_hud.gd"
## Compact instruments, kept clear of the two riders.
var speed: Label
var identity: Label
var crew: Label
var keys: Label
var tip: Label
var stops: Array[Label] = []
const MINT := Color("89f6c9")
const PAPER := Color("fff9e9")
const HONEY := Color("ffdc94")

func _card(at: Vector2, extent: Vector2, anchor := Vector2.ZERO) -> Panel:
	var card := Panel.new()
	root.add_child(card)
	if anchor.x == 1:
		card.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	elif anchor.y == 1:
		card.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	card.offset_left = at.x
	card.offset_top = at.y
	card.offset_right = at.x + extent.x
	card.offset_bottom = at.y + extent.y
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("123435ef")
	style.set_corner_radius_all(18)
	style.set_border_width_all(1)
	style.border_color = Color("ffffff33")
	style.shadow_color = Color("0f242545")
	style.shadow_size = 9
	style.shadow_offset = Vector2(0, 4)
	card.add_theme_stylebox_override("panel", style)
	return card

func _text(parent: Node, rect: Rect2, px: int, color: Color, title := "") -> Label:
	var node := Label.new()
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_skin(node, px)
	node.add_theme_color_override("font_color", color)
	node.text = title
	return node

func build(_host) -> void:
	layer = 20
	face = SystemFont.new()
	face.font_names = PackedStringArray(["PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC"])
	face.font_weight = 600
	root = Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var trip := _card(Vector2(20,20),Vector2(298, 94))
	_text(trip, Rect2(18,10,120,22),14, MINT, "松果小镇   /   04")
	label = _text(trip, Rect2(18,32,265,32),21,PAPER)
	for i in 4:
		var stop := _text(trip, Rect2(18 + i*67,65,64,20),13,PAPER,["家  —","咖啡店  —","大桥  —","公司"][i])
		stops.append(stop)
	var dash := _card(Vector2(-236,20),Vector2(216,108),Vector2(1,0))
	speed = _text(dash,Rect2(16,4,184,40),26,PAPER)
	identity = _text(dash,Rect2(16,42,184,28),15,MINT)
	crew = _text(dash,Rect2(16,70,184,28),13,HONEY)
	var controls := _card(Vector2(-430,-62),Vector2(860,42),Vector2(0.5,1))
	keys = _text(controls, Rect2(0,0,860,42),14,PAPER)
	keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var banner := _card(Vector2(-210,-110), Vector2(420,36),Vector2(0.5,1))
	tip = _text(banner,Rect2(0,0,420,36),15,HONEY)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func refresh(host) -> void:
	if not host.drive:
		return
	var riding: bool = host.riders != null
	var target: Dictionary = host.world.get_location(host.route_target())
	label.text = "前往 " + str(target.title) if not target.is_empty() else "路线完成  ✓"
	for i in stops.size():
		stops[i].add_theme_color_override("font_color", HONEY if i == host.route_index else (MINT if i < host.route_index else Color("acc0ba")))
	var who := "一二" if host.controller.lead_id == "yier" else "布布"
	var driver_name := ""
	var pillion_name := ""
	if riding:
		driver_name = "一二" if host.riders.driver.actor_id == "yier" else "布布"
		pillion_name = "一二" if host.riders.passenger.actor_id == "yier" else "布布"
	if riding and host.drive.speed < -0.05:
		speed.text = "倒车  %.1f" % (absf(host.drive.speed) * 3.6)
	elif riding:
		speed.text = "%04.1f km/h" % (absf(host.drive.speed) * 3.6)
	else:
		speed.text = "步行"
	identity.text = ("驾驶  " + driver_name) if riding else ("主控  " + who)
	crew.text = (host.passenger_label + "  " + pillion_name + "  ·  主控  " + who) if riding else "两只熊同行"
	var hats: Node = host.get_node_or_null("Phase4Dressing")
	var hat_note := ""
	if hats:
		hat_note = "   C 头盔"
	keys.text = ("W 前进  S 倒车  A D 转向  空格 刹车  F 下车  Tab 切换  E 到达  V 视角  R 重置  H 隐藏" + hat_note) if riding else ("WASD 走动   Shift 奔跑   F 双人上车   Tab 切换   E 到达   R 重置   H 隐藏" + hat_note)
	var hint := ""
	if host.notice_time > 0:
		hint = host.notice
	elif riding and not host.is_driver():
		hint = host.passenger_label + " · 自动刹车中 · 停车后 F 下车"
	elif riding and host.drive.blocked:
		hint = "前方受阻 · 松开油门，倒车或转向"
	elif not target.is_empty() and host.world.nearest_location(host._arrival_position(), 2.35) == host.route_target():
		hint = "E   到达" + str(target.title)
	elif riding and is_zero_approx(host.drive.speed):
		hint = "已停稳 · F 两人下车 · Tab 只换主控"
	elif not riding and host.drive.can_board(host.controller.lead().position, host.board_distance):
		hint = "F   靠近上车 · " + who + "驾驶"
	tip.text = hint
	tip.get_parent().visible = not hint.is_empty()
