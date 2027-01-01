extends RefCounted
## Clean natatorium HUD with full mouse parity (press-hold directional swim controls,
## breaststroke kick-window indicator, 25 m live dual-lane tracker, race timer & records).

const Pool = preload("res://scripts/morning/swim/pool.gd")
const NAVY := Color("18424d")
const GOLD := Color("ffd487")
const PAPER := Color("fff5df")
const MINT := Color("56c7a8")
const CORAL := Color("f0656a")

static func btn(c, x: int, y: int, w: int, id: String, title: String, key: String, main := false, h := 46) -> void:
	c.cta(Rect2(x, y, w, h), title, "swim_" + id, key, not main, 17 if w < 120 else 18)

static func _fmt_ms(ms: int) -> String:
	return "--.--\"" if ms <= 0 else ("%.2f\"" % (float(ms) / 1000.0))

static func _draw_lane_bar(c, s) -> void:
	# Compact 25 m pool progress tracker centered left of pause pill (x=685)
	var r := Rect2(326, 22, 344, 52)
	c.box(r, 24, NAVY, PAPER, 1)
	var bar := Rect2(r.position.x + 44, r.position.y + 23, r.size.x - 88, 8)
	c.draw_rect(bar, Color("2e6a78"), true)
	c.text_at("0m", Vector2(r.position.x + 22, r.position.y + 26), 14, PAPER)
	c.text_at("25m", Vector2(r.end.x - 22, r.position.y + 26), 14, PAPER)
	for i in 2:
		var sw = s.swimmers[i]
		var frac := clampf(sw.meters() / Pool.POOL_LEN, 0.0, 1.0)
		var px := bar.position.x + bar.size.x * frac
		var py := bar.position.y + (0.0 if i == 0 else 8.0)
		var col := CORAL if i == 0 else MINT
		c.draw_circle(Vector2(px, py), 7.5 if i == s.active else 6.0, PAPER)
		c.draw_circle(Vector2(px, py), 5.5 if i == s.active else 4.5, col)
	if s.stage == "race":
		c.text_at("25m 友谊赛 · %.2f\"" % s.race_clock, Vector2(r.get_center().x, r.position.y + 11), 14, GOLD)
	elif s.stage == "countdown":
		c.text_at("三拍倒数 · %d" % maxi(1, ceili(s.race_countdown)), Vector2(r.get_center().x, r.position.y + 11), 15, GOLD)
	else:
		var m: float = s.swimmers[s.active].meters()
		c.text_at("%s操控 · %.1fm" % [Pool.BEARS[s.active], m], Vector2(r.get_center().x, r.position.y + 11), 14, GOLD)

static func _draw_kick_gauge(c, sw) -> void:
	# Breaststroke kick timing bar: sweet zone glows emerald when Space gives extra glide!
	var box_r := Rect2(400, 636, 178, 42)
	c.box(box_r, 14, Color("f3e5c8"), Color("b79f7c"), 1)
	var track := Rect2(box_r.position.x + 12, box_r.position.y + 22, box_r.size.x - 24, 10)
	c.draw_rect(track, Color("d8cab0"), true)
	var win_x := track.position.x + track.size.x * Pool.KICK_WIN_A
	var win_w := track.size.x * (Pool.KICK_WIN_B - Pool.KICK_WIN_A)
	var in_win: bool = sw.cycle >= Pool.KICK_WIN_A and sw.cycle <= Pool.KICK_WIN_B and not sw.boost_used and not sw.at_wall and not sw.treading
	c.draw_rect(Rect2(win_x, track.position.y, win_w, track.size.y), Color("36c48e") if in_win else Color("8fd4b8"), true)
	var dot_x := track.position.x + track.size.x * clampf(sw.cycle, 0.0, 1.0)
	c.draw_circle(Vector2(dot_x, track.get_center().y), 6.0, CORAL if in_win else NAVY)
	c.text_at("蹬腿加力！" if in_win else "蛙泳节拍 · 空格", Vector2(box_r.get_center().x, box_r.position.y + 11), 13, Color("1a6e4d") if in_win else NAVY)

static func draw(c, s, v) -> void:
	c.draw_texture_rect(v.get_texture(), c.SCREEN, false)
	# Top header bar (leaves x=685..815 clear for global pause button)
	c.box(Rect2(22, 22, 290, 52), 26, NAVY, PAPER, 1)
	c.icon("heart", Vector2(52, 48), 0.9)
	c.text_at("松果恒温游泳馆", Vector2(180, 48), 21, GOLD)

	if s.stage in ["edge", "swim", "countdown", "race", "race_result"]:
		_draw_lane_bar(c, s)
		btn(c, 832, 24, 198, "view", "贴水侧跟" if s.view == 0 else "双道俯瞰", "V")
	else:
		c.box(Rect2(326, 22, 344, 52), 26, NAVY, PAPER, 1)
		c.text_at("免费畅游 · 双熊 25m 室内池", Vector2(498, 48), 18, PAPER)

	var back_label := "回池边" if s.stage in ["swim", "countdown", "race", "race_result"] else "回街上"
	btn(c, 1044, 24, 212, "back", back_label, "K")

	# Big crisp countdown badge during race start
	if s.stage == "countdown":
		var num := maxi(1, ceili(s.race_countdown))
		c.box(Rect2(568, 176, 144, 144), 72, Color("18424de6"), GOLD, 3)
		c.text_at(str(num), Vector2(640, 248), 64, GOLD)

	# Bottom control dock (compact so both bears remain unobstructed at 1120x630 and 1280x720)
	c.paper(Rect2(22, 560, 1236, 138), 24)
	c.flat.portrait(c, s.active == 1, Vector2(72, 602), 28)
	c.text_at(s.hint_text(), Vector2(114, 600), 19, c.INK, 0)

	match s.stage:
		"intro":
			c.text_at("一二最佳 %s   ·   布布最佳 %s" % [_fmt_ms(s.data.best_ms[0]), _fmt_ms(s.data.best_ms[1])], Vector2(114, 658), 17, NAVY, 0)
			btn(c, 780, 634, 210, "back", "先回街上", "K")
			btn(c, 1006, 634, 230, "go", "换泳装下水", "E", true)
		"gear":
			var who: int = s.gear_who
			var cap_name: String = Pool.CAP_NAMES[s.data.caps[who]]
			c.text_at("选配%s：%s泳帽 · 护目镜%s" % [Pool.BEARS[who], cap_name, "已戴" if s.data.goggles[who] else "未戴"], Vector2(114, 658), 17, NAVY, 0)
			btn(c, 504, 634, 166, "who", "换选" + Pool.BEARS[1 - who], "Tab")
			btn(c, 680, 634, 184, "cap", "泳帽：" + cap_name, "1")
			btn(c, 874, 634, 148, "goggle", "护目镜", "2", s.data.goggles[who])
			btn(c, 1032, 634, 206, "go", "下水准备！", "E", true)
		"edge":
			c.text_at("最好成绩 · 一二 %s  /  布布 %s" % [_fmt_ms(s.data.best_ms[0]), _fmt_ms(s.data.best_ms[1])], Vector2(114, 658), 16, NAVY, 0)
			btn(c, 456, 634, 134, "swap", "换" + Pool.BEARS[1 - s.active], "Tab")
			btn(c, 600, 634, 146, "towel", "递毛巾", "T")
			btn(c, 756, 634, 140, "photo", "合影", "C")
			btn(c, 906, 634, 162, "race", "25m 友谊赛", "R")
			btn(c, 1078, 634, 160, "go", "蹬壁出发", "E", true)
		"swim":
			var sw = s.swimmers[s.active]
			btn(c, 40, 634, 114, "swap", "换手", "Tab")
			btn(c, 160, 634, 122, "wait", "继续游" if sw.waiting else "等一下", "H", sw.waiting)
			btn(c, 288, 634, 104, "photo", "合影", "C")
			_draw_kick_gauge(c, sw)
			# Full mouse press-hold directional controls + kick + wall push-off
			btn(c, 586, 634, 76, "left", "左", "A", s.pointer == "left")
			btn(c, 668, 634, 114, "forward", "往前游", "W", s.pointer == "forward" or ("forward" in s.keys))
			btn(c, 788, 634, 90, "back_slow", "踩水", "S", s.pointer == "back" or ("back" in s.keys))
			btn(c, 884, 634, 76, "right", "右", "D", s.pointer == "right")
			if sw.at_wall:
				btn(c, 966, 634, 140, "go", "蹬壁转身", "E", true)
				btn(c, 1112, 634, 128, "race", "友谊赛", "R")
			else:
				btn(c, 966, 634, 142, "kick", "蹬腿滑行", "空", true)
				btn(c, 1114, 634, 126, "race", "友谊赛", "R")
		"countdown":
			c.text_at("操控角色：%s（比赛中锁定换手）" % Pool.BEARS[s.race_player], Vector2(114, 658), 18, NAVY, 0)
			btn(c, 1054, 634, 184, "back", "取消回池边", "K")
		"race":
			var sw = s.swimmers[s.race_player]
			c.text_at("操控：%s · 赛中锁定换手" % Pool.BEARS[s.race_player], Vector2(114, 658), 17, NAVY, 0)
			_draw_kick_gauge(c, sw)
			btn(c, 594, 634, 76, "left", "左", "A", s.pointer == "left")
			btn(c, 676, 634, 120, "forward", "往前游", "W", s.pointer == "forward" or ("forward" in s.keys))
			btn(c, 802, 634, 76, "right", "右", "D", s.pointer == "right")
			btn(c, 886, 634, 168, "kick", "蹬腿加力", "空", true)
			btn(c, 1064, 634, 174, "back", "中途退出", "K")
		"race_result":
			var t0: float = s.swimmers[0].finish_time
			var t1: float = s.swimmers[1].finish_time
			var res_str := "平局！" if s.race_winner == -1 else ("%s先触壁！" % Pool.BEARS[s.race_winner])
			c.text_at("%s  一二 %.2f\"  vs  布布 %.2f\"  （玩家最佳 %s）" % [res_str, t0, t1, _fmt_ms(s.data.best_ms[s.race_player])], Vector2(114, 658), 17, NAVY, 0)
			btn(c, 672, 634, 134, "towel", "递毛巾", "T")
			btn(c, 816, 634, 128, "photo", "合影", "C")
			btn(c, 954, 634, 136, "go", "回池边", "E")
			btn(c, 1100, 634, 138, "race", "再来一局", "R", true)

	if not s.saved:
		btn(c, 886, 86, 182, "retry", "重试保存", "F", true)
	if v.flash > 0.0:
		c.draw_rect(c.SCREEN, Color(1.0, 0.99, 0.92, v.flash * 2.2))
