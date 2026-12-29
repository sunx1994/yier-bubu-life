extends "res://scripts/bear3d_lab/phase4_hud.gd"
## Keep both agendas visible while the lens tracks only the player.
const Life = preload("res://scripts/bear3d_lab/life/day.gd")
const JADE := Color("12564a")
const INK := Color("173931")
const CREAM := Color("fff9eefe")
var cards := {}
var clock: Label
var day_label: Label
var order_label: Label
var message: Label
var guide: Label

func _center(parent: Control, area: Rect2, size_px: int, tint: Color, text := "") -> Label:
	var node := _text(parent,area,size_px,tint,text)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return node

func _bear_card(id: String, at: Vector2, anchor: Vector2) -> void:
	var panel := _card(at,Vector2(300,128),anchor)
	var style := panel.get_theme_stylebox("panel") as StyleBoxFlat
	style.bg_color = CREAM
	style.set_border_width_all(3)
	_text(panel,Rect2(16,6,76,28),20,INK,Life.NAMES[id])
	var role := _center(panel,Rect2(86,8,70,26),13,JADE)
	var money := _text(panel,Rect2(156,7,126,28),15,Color("95471d"))
	money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var job := _text(panel,Rect2(16,36,268,24),16,INK)
	var needs := _text(panel,Rect2(16,62,268,22),13,Color("516960"))
	var habit := _text(panel,Rect2(16,86,268,32),12,Color("6d8678"))
	habit.autowrap_mode = TextServer.AUTOWRAP_OFF
	cards[id] = {"style":style,"role":role,"money":money,"job":job,"needs":needs,"habit":habit}

func build(_host) -> void:
	layer = 20
	face = SystemFont.new()
	face.font_names = PackedStringArray(["PingFang SC","Microsoft YaHei","Noto Sans CJK SC"])
	face.font_weight = 600
	root = Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bear_card("yier",Vector2(16,12),Vector2.ZERO)
	_bear_card("bubu",Vector2(-316,12),Vector2(1,0))
	var time := _card(Vector2(-124,12),Vector2(248,96))
	time.set_anchors_preset(Control.PRESET_CENTER_TOP,true)
	day_label = _center(time,Rect2(0,4,248,22),13,MINT)
	clock = _center(time,Rect2(0,24,248,40),26,PAPER)
	order_label = _center(time,Rect2(6,64,236,26),12,HONEY)
	var banner := _card(Vector2(-250,-138),Vector2(500,58),Vector2(0.5,1))
	message = _center(banner,Rect2(8,3,484,26),15,HONEY)
	guide = _center(banner,Rect2(8,28,484,24),13,PAPER)
	var strip := _card(Vector2(-500,-64),Vector2(1000,52),Vector2(0.5,1))
	_center(strip,Rect2(6,2,988,24),13,MINT,"1  一二上班    2  接下单    O  预览下一单    3  约接 / 取消    G  同行 / 分开    Tab  切换    E  到达 / 自动    X  撤销")
	_center(strip,Rect2(6,26,988,22),12,PAPER,"WASD  走动    Shift  跑步    空格  暂停    J  快进 155 分钟    F2  存档    F3  读档    H  隐藏    Q  画质")

func _activity(life: Life, p: Life.Person) -> String:
	var target: String = Life.Catalog.PLACES.get(life.destination(p),"")
	var goods: Dictionary = Life.Catalog.order(p.order_id)
	match p.activity:
		"commute": return "出门上班  →  公司"
		"early": return "已到公司  ·  等 09:00 开工"
		"working": return "坐班中  ·  17:00 下班"
		"pickup": return "取餐  →  " + str(goods.get("shop", target))
		"preparing": return "店里备餐  ·  " + str(goods.get("item",""))
		"deliver": return "配送 %s  →  %s" % [goods.get("item",""),target]
		"meeting": return "去接一二  →  公司门口"
		"waiting": return "在门口等一二" if p == life.bubu else "在门口等布布"
		"stroll": return "去" + target + "走走"
		"break": return {"cafe":"在松果咖啡加餐","home":"在家休息补精力","bridge":"在桥边看风景"}.get(p.leisure,"休息")
	return "一起散步" if life.together else "自由活动"

func _talk(life: Life, p: Life.Person) -> String:
	match p.activity:
		"commute": return "一二出发去公司了"
		"pickup": return "布布去取%s" % Life.Catalog.order(p.order_id).get("item","餐")
		"preparing": return "正在做%s，再等一会儿" % Life.Catalog.order(p.order_id).get("item","餐")
		"deliver": return "出发送%s" % Life.Catalog.order(p.order_id).get("item","餐")
		"meeting": return "布布动身去接一二"
		"waiting": return "我在公司门口等你"
		"stroll": return "空闲了，自己安排走走"
	return life.event

func refresh(host) -> void:
	var life: Life = host.life
	if life == null:
		return
	for p in [life.yier,life.bubu]:
		var fields: Dictionary = cards[p.id]
		var active: bool = p == life.lead()
		fields.style.border_color = Color("39deb2") if active else Color("ffffff99")
		fields.role.text = "● 主控" if active else "同行" if life.together else "自主"
		fields.money.text = "%d 熊币" % p.income
		fields.job.text = _activity(life,p)
		fields.needs.text = "精力 %d     饱食 %d" % [p.energy,p.fullness]
		var pref: Dictionary = Life.Catalog.prefs(p.id)
		fields.habit.text = "%s  ·  %s" % [pref.get("habit",""), pref.get("idle","")]
	day_label.text = "松果小镇   ·   第 %d 天" % (life.day()+1)
	clock.text = life.time_text() + ("   暂停" if host.paused else "")
	var preview: Dictionary = host.selected_order()
	var carried: Dictionary = Life.Catalog.order(life.bubu.order_id)
	if not carried.is_empty():
		order_label.text = "在途 %s  ·  %s" % [carried.item, Life.Catalog.PLACES[carried.to]]
	elif life.bubu.paid_day == life.day():
		order_label.text = "今日配送已完成"
	else:
		order_label.text = "待接 %s → %s  +%d" % [preview.item, Life.Catalog.PLACES[preview.to], preview.fee]
	if life.ticks-life.event_at < 12*Life.MINUTE:
		message.text = life.event
	elif life.appointment >= 0:
		message.text = "16:30 出发   ·   17:00 公司见" if life.ticks < life.appointment-30*Life.MINUTE else "约好在公司门口见面"
	elif life.together:
		message.text = "两只熊又碰面啦" if life.met_day == life.day() else "今天想去哪里？"
	else:
		message.text = _talk(life,life.lead())
	var here: String = host.world.nearest_location(life.lead().pos,2.35)
	var place: String = life.destination(life.lead())
	if life.lead().activity in ["working","early","preparing","waiting"]:
		guide.text = "正在备餐，到点会自动取餐" if life.lead().activity == "preparing" else "Tab 切换到%s  ·  两只熊的时间一起走" % Life.NAMES[life.partner().id]
	elif life.manual and place != "":
		guide.text = "已手动停下  ·  E 确认到达或恢复自动"
	elif life.lead().activity == "break":
		guide.text = "休息中  ·  WASD 继续走动"
	elif place != "":
		var meters := life.lead().pos.distance_to(life.stop(place,life.lead_id))
		guide.text = "%s    %.1f m    ·    %s" % [Life.Catalog.PLACES[place],meters,"E 确认到达" if here==place else "E 恢复自动前往" if life.manual else "自动前往中"]
	elif life.appointment >= 0:
		guide.text = "已约好 17:00 在公司见面  ·  按 3 取消"
	elif here in ["home","cafe"]:
		guide.text = "家   ·   E 休息补充精力" if here=="home" else "松果咖啡   ·   E 加餐补充饱食"
	else:
		guide.text = "当前位置   ·   " + str(Life.Catalog.PLACES.get(here,"滨河街区"))
