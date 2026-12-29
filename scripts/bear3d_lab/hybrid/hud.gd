extends "res://scripts/bear3d_lab/phase6_hud.gd"

func build(host) -> void:
	super.build(host)
	var strip := root.get_child(-1)
	keys = strip.get_child(0)
	tip = strip.get_child(1)
	tip.text = "WASD 移动    Shift 跑步    Tab 换人    P 手机    M 地图    F2 存档    F3 读档    H 隐藏    Esc 暂停"

func refresh(host) -> void:
	if host.day_state == null:
		return
	super.refresh(host)
	var game = host.get_parent()
	var l = game.life
	var d = host.day_state
	var dest: String = d.yier.leisure if d.yier.activity == "stroll" else game.portal()
	var target: String = Life.Catalog.PLACES[dest]
	cards.yier.money.text = "%d 金币" % l.coins
	cards.bubu.money.text = "%d 熊币" % d.bubu.income
	cards.yier.habit.text = l.job_name() + "   ·   " + ("休息日" if l.weekend() else l.clock(game.off_time())+" 下班")
	if d.inside:
		match l.place:
			"office": cards.yier.job.text = "在办公室  ·  进度 %d / 3" % l.work
			"store": cards.yier.job.text = game.Doors.title(game.store.kind)
			"mall": cards.yier.job.text = "松果商场"
			_: cards.yier.job.text = "在家"
		if d.lead_id == "bubu":
			cards.yier.habit.text = "一二在室内   ·   Tab 回去"
	elif d.yier.activity == "stroll":
		cards.yier.job.text = "步行前往" + target
	if d.meet_at >= 0:
		cards.bubu.habit.text = l.clock(game.off_time())+"   公司门口接一二"
		if d.bubu.leisure == "office":
			cards.bubu.job.text = "公司门口等一二" if d.bubu.activity=="break" else "去接一二"
	if d.bubu.paid_day == d.day() and d.bubu.order_id == "":
		order_label.text = "今日配送已完成"
	keys.text = "1 导航    E 进门 / 交付    F 双人骑车    G 同行    2 接单    O 换单    3 约接    X 撤销    Q 画质"
	if host.paused:
		guide.text = "按 Esc 继续"
	elif d.mounted:
		keys.text = "W 加速    S 倒车    A / D 转向    空格 刹车    F 停稳下车    Tab 切到乘客自动刹停"
		guide.text = "%d km/h    ·    停车后才能进门、换装、接单和存档" % roundi(absf(host.drive.speed)*3.6)
		for id in cards:
			cards[id].job.text = "驾驶电动车" if id == host.riders.driver.actor_id else "坐在后座"
	elif d.lead().activity == "preparing":
		guide.text = "正在备餐，等取餐后继续配送"
	elif d.lead().activity in ["working","early","waiting"]:
		guide.text = "当前安排进行中    ·    Tab 切换到%s" % Life.NAMES[d.partner().id]
	elif d.lead() == d.yier:
		var venue: String = game.Doors.nearby(d)
		if venue != "":
			guide.text = "E 进入"+game.Doors.title(venue)+"    ·    1 继续赶路"
		elif d.yier.activity == "stroll":
			guide.text = "%s  %.1f m    ·    X 停止导航    M 选择店铺" % [target,d.yier.pos.distance_to(d.stop(dest,"yier"))]
		elif d.at_place(d.yier,dest):
			guide.text = "E 进入公司大堂" if dest == "office" else "E 回家"
		else:
			guide.text = "%s  %.1f m    ·    1 自动步行    F 在电动车旁上车" % [target,d.yier.pos.distance_to(d.stop(dest,"yier"))]
	elif d.inside and d.bubu.order_id == "":
		guide.text = "Tab 回到室内的一二"
