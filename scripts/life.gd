extends RefCounted
## Rules for one day. The clock advances through decisions and distance, never while reading.

const NAMES = ["饱腹", "精力", "卫生", "社交", "娱乐"]
const SAVE_FIELDS = ["day", "minutes", "coins", "morning_coins", "needs", "place", "flags", "work", "position", "distance", "panel", "muted", "rank", "xp", "scarf", "plant", "lamp", "coat", "hat"]
const EVENT_TEXT := ["邻居送来一碗热粥。", "早高峰堵了一小会。", "同事请你喝了奶茶。"]
const EVENT_DELTA := [[18, 4, 0, 6, 4], [0, -8, 0, 0, -4], [-2, 6, 0, 12, 8]]
const FILE = "user://bear_day_v1.cfg"
const PLACES = ["bed", "home", "street", "office", "night", "report"]
const HOME = 2220.0
const OFFICE = 370.0
const CAFES = [900.0, 1670.0]

var day := 1
var minutes := 450
var coins := 50
var morning_coins := 50
var needs := [54, 89, 33, 67, 76]
var place := "bed"
var flags := {}
var work := 0
var position := Vector2(HOME, 393)
var distance := 0.0
var panel := ""
var muted := false
var rank := 0
var xp := 0
var scarf := false
var plant := false
var lamp := false
var coat := false
var hat := false
var venue := 1
var greet_note := ""

func clock() -> String:
	return "%02d:%02d" % [minutes / 60, minutes % 60]

func change(cost: int, duration: int, values: Array) -> void:
	coins -= cost
	minutes = mini(1439, minutes + duration)
	for i in range(5):
		needs[i] = clampi(needs[i] + values[i], 0, 100)

func travel(step: float, running: bool) -> void:
	distance += step * (1.25 if running else 1.0)
	while distance >= 230:
		distance -= 230
		change(0, 2 if running else 3, [-1, -1, 0, 0, 0])

func near_cafe() -> bool:
	return absf(position.x - CAFES[0]) < 105 or absf(position.x - CAFES[1]) < 105

func target() -> float:
	return HOME if flags.has("off") else OFFICE

func primary() -> String:
	match place:
		"bed": return "wake"
		"home": return "out" if flags.has("wash") else "wash"
		"street":
			if absf(target() - position.x) <= 118:
				return "return" if flags.has("off") else "enter"
			if near_cafe(): return "cafe"
			return "guide"
		"office":
			if work == 3: return "leave"
			if work == 1 and not flags.has("lunch"): return "lunch"
			if needs[1] < 25 or needs[0] < 15: return "rest"
			return "work"
		"night": return "sleep"
		"report": return "next"
	return ""

func work_name() -> String:
	return ["整理邮件", "写周报", "交周报", "下班"][work]

func new_day() -> void:
	day += 1
	minutes = 450
	morning_coins = coins
	needs = [clampi(needs[0] - 12, 32, 64), clampi(needs[1] + 70, 78, 100),
		clampi(needs[2] - 32, 20, 52), clampi(needs[3] + 4, 38, 95), clampi(needs[4] + 8, 32, 95)]
	if not flags.has("late"): xp += 1
	if xp >= 3 and rank < 4:
		rank += 1
		xp = 0
	flags = {}
	work = 0
	distance = 0
	place = "bed"

func rank_name() -> String:
	return ["实习生", "专员", "主管", "经理", "合伙人"][mini(rank, 4)]

func total_pay() -> int:
	return 100 + (20 if flags.has("bonus") else 0) - (10 if flags.has("late") else 0) + rank * 15

# A single transaction per action, including the boss decision and the paycheck.
func act(id: String) -> String:
	match id:
		"wake":
			place = "home"
			change(0, 5, [-1, -1, 0, 0, 0])
			return "早呀，先去洗个脸吧。"
		"snooze":
			change(0, 30, [-6, 10, 0, 0, 2])
			return "又睡了半小时，真舒服。"
		"wash":
			change(0, 15, [-3, 2, 65, 0, 0])
			return "洗漱完毕，清清爽爽！"
		"breakfast":
			change(0, 20, [45, 5, -2, 0, 4])
			return "热乎乎的，吃饱啦！"
		"out":
			place = "street"
			position = Vector2(HOME, 413)
			return "沿街向左走，09:00 前到公司"
		"cafe":
			panel = "cafe"
		"coffee":
			change(12, 15, [8, 23, 0, 5, 6])
			return "拿铁到手，精神满满！"
		"bread":
			change(8, 10, [32, 4, 0, 0, 5])
			return "刚出炉的面包好香。"
		"enter":
			if minutes > 540: flags.late = true
			place = "office"
			change(0, 5, [0, 0, -2, 0, 0])
			return "迟到了，今天少拿 10 枚金币" if flags.has("late") else "准时到岗！"
		"work":
			var task := work_name()
			change(0, [155, 135, 135][work], [-21, -24, -10, -10, -14])
			work += 1
			if work == 2: panel = "boss"
			if work == 3:
				minutes = maxi(minutes, 1050)
				coins += total_pay()
				return "周报已交，工资 +%d" % total_pay()
			return task + "完成"
		"lunch":
			change(0, 45, [49, 12, -4, 5, 7])
			return "午餐时间，来碗泡面。"
		"chat":
			change(0, 20, [-2, 4, 0, 29, 10])
			return "同事也养了一只小熊！"
		"rest":
			change(0, 30, [20, 31, 0, 0, 2])
			return "吃了块小饼干，歇口气。"
		"bonus":
			change(0, 40, [-5, -15, 0, 4, -6])
			return "补好了图表，交稿时多拿 20 枚金币。"
		"team":
			change(0, 15, [-2, -3, 0, 18, 6])
			return "两个人一起，问题解决了。"
		"leave":
			place = "street"
			flags.off = true
			position = Vector2(OFFICE, 413)
			return "下班啦，沿街向右回家"
		"return":
			place = "night"
			minutes = maxi(minutes, 1140)
			return "到家啦，今晚想做什么？"
		"dinner":
			change(0, 30, [48, 7, 0, 0, 3])
			return "吃饱了，暖洋洋的。"
		"play":
			change(0, 75, [-8, -8, 0, 9, 38])
			return "和朋友联机打了几局。"
		"sleep":
			place = "report"
			minutes = maxi(minutes, 1260)
		"next":
			var before := rank
			new_day()
			if rank > before: return "晋升为%s，之后每天多拿 15 枚金币。" % rank_name()
		"cancel":
			panel = ""
			return ""
		"park":
			change(0, 25, [-4, 14, -2, 8, 22])
			return "在街心公园伸了个懒腰。"
		"open_mart":
			panel = "mart"
			return "欢迎光临，看看今天要带点什么。"
		"snack":
			change(6, 8, [24, 3, 0, 0, 4])
			return "便利店饭团，先垫一口。"
		"soap":
			change(5, 5, [0, 0, 20, 0, 2])
			return "带了一块香皂回家。"
		"plant":
			change(18, 0, [0, 0, 0, 0, 10])
			plant = true
			return "小绿植摆到了窗边。"
		"lamp":
			change(15, 0, [0, 0, 0, 0, 8])
			lamp = true
			return "落地灯立在了床尾。"
		"scarf":
			change(16, 0, [0, 4, 0, 6, 8])
			scarf = true
			return "新围巾戴上了，出门也暖和。"
		"open_cloth":
			panel = "cloth"
			return "服装店，外套帽子都能试。"
		"open_snack":
			panel = "snackbar"
			return "小吃摊刚出锅。"
		"coat":
			change(22, 0, [0, 4, 0, 2, 6])
			coat = true
			return "新外套上身了。"
		"hat":
			change(14, 0, [0, 2, 0, 2, 6])
			hat = true
			return "帽子戴好了。"
		"jianbing":
			change(7, 8, [26, 3, 0, 0, 5])
			return "煎饼又香又烫。"
		"milktea":
			change(9, 8, [8, 6, 0, 4, 8])
			return "奶茶喝到了底。"
		"bouquet":
			change(10, 5, [0, 2, 0, 8, 12])
			return "抱着一束花，心情好了一点。"
		"event":
			var pick := day % 3
			change(0, 10, EVENT_DELTA[pick])
			return EVENT_TEXT[pick]
		"greet":
			change(0, 8, [-1, -2, 0, 14, 6])
			return greet_note if greet_note != "" else "路人跟你点了点头。"
	return ""

func execute(id: String) -> String:
	if id in ["bread", "coffee", "team", "bonus", "jianbing", "milktea"]:
		panel = ""
	if id in ["wash", "breakfast", "chat", "snooze", "lunch", "play", "dinner", "team", "bonus", "coffee", "bread", "snack", "soap", "event", "jianbing", "milktea", "bouquet", "greet"]:
		flags[id] = true
	return act(id)

func store_game(path := FILE) -> bool:
	var config := ConfigFile.new()
	for key in SAVE_FIELDS:
		config.set_value("game", key, get(key))
	return config.save(path) == OK

func load_game(path := FILE) -> void:
	var config := ConfigFile.new()
	if not FileAccess.file_exists(path) or config.load(path) != OK: return
	if not config.get_value("game", "place", "") in PLACES: return
	var stats = config.get_value("game", "needs", [])
	if not stats is Array or stats.size() != 5: return
	for key in config.get_section_keys("game"):
		if key in SAVE_FIELDS:
			set(key, config.get_value("game", key))
