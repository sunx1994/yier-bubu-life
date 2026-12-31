extends RefCounted
## Rules for one day. The clock advances through decisions and distance, never while reading.

const NAMES = ["饱腹", "精力", "卫生", "社交", "娱乐"]
const Colleagues = preload("res://scripts/colleagues.gd")
const Phone = preload("res://scripts/phone.gd")
const SAVE_FIELDS = ["souvenirs", "library", "bonds", "day", "minutes", "coins", "morning_coins", "needs", "place", "flags", "work", "position", "distance", "panel", "muted", "rank", "xp", "scarf", "plant", "lamp", "coat", "hat", "job", "raised", "lease", "sofa", "shelf", "kitchen", "friend", "phone"]
const JOB_NAME := ["薄荷事务所", "橙页设计室", "北窗出版社"]
const JOB_BASE := [100, 90, 115]
# The same shift data drives the offer, the task preview and the final settlement.
const SHIFTS := [
	{"role":"行政", "duration":[155,135,135], "energy":24, "end":1050,
		"tasks":["整理邮件","写周报","交周报"],
		"thought":["回完这封…","再改一页…","检查一遍…"],
		"request":"周报里还差一张图，下班前能补上吗？"},
	{"role":"设计", "duration":[105,125,100], "energy":18, "end":960,
		"tasks":["挑选配色","画海报","交设计稿"],
		"thought":["试试暖色…","标题大点…","导出原图…"],
		"request":"客户想看看夜色版本，能再调一版配色吗？"},
	{"role":"编辑", "duration":[165,155,150], "energy":28, "end":1110,
		"tasks":["初审来稿","校对清样","送印新书"],
		"thought":["这段真好…","标点别漏…","核对书号…"],
		"request":"作者刚改了结尾，送印前能再校对一遍吗？"},
]
const EVENT_TEXT := ["邻居送来一碗热粥。", "早高峰堵了一小会。", "同事请你喝了奶茶。"]
const EVENT_DELTA := [[18, 4, 0, 6, 4], [0, -8, 0, 0, -4], [-2, 6, 0, 12, 8]]
const FILE = "user://bear_day_v1.cfg"
const PLACES = ["bed", "home", "street", "store", "mall", "lobby", "office", "night", "report"]
const HOME = 2220.0
const OFFICE = 370.0
const CHECK_IN := 9 * 60
const QUEUE_MINUTES := 12
const TEAMS := ["行政部","设计部","编辑部"]
const HELP := ["核对报销单","校对海报","复核目录"]
const MEET := ["周报要点","海报配色","选题方向"]
const MARKET = -480.0
const AGENCY = 1960.0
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
var job := 0
var raised := 0
var lease := false
var sofa := false
var shelf := false
var kitchen := false
var friend := false
var bonds := {}
var phone := {}
var phone_preview := false
var library := []
var souvenirs := {}
var scarf := false
var plant := false
var lamp := false
var coat := false
var hat := false
var venue := 1
var greet_note := ""

func weekday(on_day: int = day) -> String:
	return ["周一","周二","周三","周四","周五","周六","周日"][posmod(on_day-1,7)]

func weekend() -> bool:
	# Decide at the start of a day. Older saves already mid-shift finish
	# that shift normally, even if it falls on a new calendar weekend.
	return flags.has("weekend") or (place in ["bed","home"] and posmod(day-1,7)>=5)

func start_weekend() -> void:
	if weekend():
		flags.weekend=true
		flags.off=true

func clock(at_minute: int = minutes) -> String:
	return "%02d:%02d" % [at_minute / 60, at_minute % 60]

func change(cost: int, duration: int, values: Array) -> void:
	coins -= cost
	minutes = mini(1439, minutes + duration)
	for i in range(5):
		needs[i] = clampi(needs[i] + values[i], 0, 100)
	Phone.expire(self)

func travel(step: float, running: bool) -> void:
	distance += step * (1.25 if running else 1.0)
	while distance >= 230:
		distance -= 230
		change(0, 2 if running else 3, [-1, -1, 0, 0, 0])

func near_cafe() -> bool:
	return position.y>=320 and position.y<=340 and (absf(position.x - CAFES[0]) < 105 or absf(position.x - CAFES[1]) < 105)

func target() -> float:
	return HOME if flags.has("off") else OFFICE

func primary() -> String:
	match place:
		"bed": return "wake"
		"home": return "out" if flags.has("wash") else "wash"
		"street":
			if absf(position.y-334)<30 and absf(target() - position.x) <= 118:
				return "return" if flags.has("off") else "enter"
			if near_cafe(): return "cafe"
			return "guide"
		"lobby": return "lift"
		"office":
			var task := office_task()
			if task not in ["work","meeting"]: return task
			if work == 1 and not flags.has("lunch"): return "lunch"
			if task=="work" and (needs[1] <= work_energy() or needs[0] < 15): return "rest"
			return task
		"night": return "sleep"
		"report": return "next"
	return ""

func queue_minutes() -> int:
	return QUEUE_MINUTES if minutes > CHECK_IN else 0

func help_dept() -> int:
	return (job_index()+1+day%2)%3

func partner_dept() -> int:
	return (job_index()+2-day%2)%3

func office_task() -> String:
	if work==3 or flags.has("pair_early"): return "leave"
	if work==1 and not flags.has("meeting"): return "meeting"
	if work==2 and not flags.has("team") and not flags.has("bonus"):
		return flags.get("assignment","director")
	return "work"

func work_name() -> String:
	return SHIFTS[job_index()].tasks[work] if work < 3 else "下班"

func work_energy() -> int:
	return SHIFTS[job_index()].energy

func finish_time(index: int) -> String:
	var end: int = SHIFTS[index].end
	return "%02d:%02d" % [end / 60, end % 60]

func next_job() -> int:
	return clampi(int(flags.get("next_job",job_index())),0,SHIFTS.size()-1)

func new_day() -> void:
	day += 1
	minutes = 450
	morning_coins = coins
	needs = [clampi(needs[0] - 12, 32, 64), clampi(needs[1] + 70, 78, 100),
		clampi(needs[2] - 32, 20, 52), clampi(needs[3] + 4, 38, 95), clampi(needs[4] + 8, 32, 95)]
	if lease:
		coins = maxi(0, coins - 8)
	job = next_job()
	if work == 3 and not flags.has("late") and rank < 4: xp += 1
	if xp >= 3 and rank < 4:
		rank += 1
		xp = 0
	flags = {}
	work = 0
	distance = 0
	place = "bed"
	start_weekend()
	Phone.expire(self)

func rank_name() -> String:
	return ["实习生", "专员", "主管", "经理", "合伙人"][mini(rank, 4)]

func job_index() -> int:
	return clampi(job, 0, 2)

func job_name() -> String:
	return JOB_NAME[job_index()]

func offer(index: int) -> int:
	return JOB_BASE[index] + rank * 15 + raised * 8

func salary_base() -> int:
	return offer(job_index())

func total_pay() -> int:
	# Never recalculate an already-paid shift after a raise or a job change.
	if flags.has("paid"): return int(flags.paid)
	if weekend() or flags.has("pair_early"): return 0
	return salary_base() + (20 if flags.has("bonus") else 0) - (10 if flags.has("late") else 0)

# A single transaction per action, including the boss decision and the paycheck.
func serve(id:String) -> String:
	match id:
		"coffee":
			change(0, 15, [8, 23, 0, 5, 6])
			return "拿铁到手，精神满满！"
		"bread":
			change(0, 10, [32, 4, 0, 0, 5])
			return "刚出炉的面包好香。"
		"jianbing":
			change(0, 8, [26, 3, 0, 0, 5])
			return "煎饼又香又烫。"
		"milktea":
			change(0, 8, [8, 6, 0, 4, 8])
			return "奶茶喝到了底。"
	return ""

func act(id: String) -> String:
	match id:
		"wake":
			start_weekend()
			place = "home"
			change(0, 5, [-1, -1, 0, 0, 0])
			return "今天休息！洗漱后去松果商场逛逛吧。" if weekend() else "早呀，先去洗个脸吧。"
		"snooze":
			change(0, 30, [-6, 10, 0, 0, 2])
			return "又睡了半小时，真舒服。"
		"wash":
			change(0, 15, [-3, 2, 65, 0, 0])
			return "洗漱完毕，清清爽爽！"
		"breakfast":
			if flags.get("ingredient") == "plate":
				flags.erase("ingredient")
				change(0, 20, [54, 10 if kitchen else 7, -2, 0, 9])
				return "蛋黄还热着，吃饱出发！"
			change(0, 20, [45, 5, -2, 0, 4])
			return "热乎乎的，吃饱啦！"
		"out":
			start_weekend()
			flags.erase("home_feet")
			flags.erase("ingredient")
			place = "street"
			position = Vector2(HOME, 413)
			if weekend(): return "今天不用上班，按 M 去松果商场，按 C 约朋友。"
			return "09:00 前到公司，可步行、骑车或乘地铁。"
		"cafe":
			panel = "cafe"
		"coffee":
			coins -= 12
			return serve("coffee")
		"bread":
			coins -= 8
			return serve("bread")
		"lobby":
			place = "lobby"
			return ""
		"lift","enter":
			var delay := queue_minutes()
			flags.lift_wait = delay
			if delay>0: flags.late = true
			place = "office"
			change(0, 5+delay, [0, 0, -2, 0, 0])
			var best:=Colleagues.close_friend(self)
			if best>=0:
				change(0,0,[0,10,0,0,0])
				return ("迟到扣 10 金币" if delay else "准时到岗")+"，"+Colleagues.PEOPLE[best][0]+"带了咖啡，精力 +10"
			return "排队 %d 分钟，迟到扣 10 金币" % delay if delay else "准时到岗，去%s开工吧" % TEAMS[job_index()]
		"meeting":
			change(0, 15, [-2, 0, 0, 8, 1])
			return "已确认%s，回工位%s吧。" % [MEET[job_index()],work_name()]
		"assist":
			change(-8, 15, [-2,-4,0,14,4])
			return Colleagues.award(self,help_dept()*2+1,12)+"，金币 +8，社交 +14"
		"director":
			panel = "boss"
			return ""
		"take_bonus","take_team":
			flags.assignment = id.trim_prefix("take_")
			panel = ""
			return ""
		"work":
			if work >= 3: return ""
			var task := work_name()
			var shift: Dictionary = SHIFTS[job_index()]
			change(0, shift.duration[work], [-21, -work_energy(), -10, -10, -14])
			work += 1
			if work == 1: return "%s的%s在找你，别忘了开会。"%[TEAMS[help_dept()],Colleagues.PEOPLE[help_dept()*2+1][0]]
			if work == 2: return "老板在办公室等你，过去听听吧。"
			if work == 3:
				minutes = maxi(minutes, shift.end)
				flags.paid = total_pay()
				coins += int(flags.paid)
				Phone.deliver(self)
				return "%s完成，工资 +%d" % [task,total_pay()]
			return task + "完成"
		"lunch":
			change(0, 45, [49, 12, -4, 5, 7])
			return "午餐时间，来碗泡面。"
		"chat":
			change(0, 20, [-2, 4, 0, 29, 10])
			return Colleagues.award(self,job_index()*2,12)+"，社交 +29"
		"rest":
			flags.office_coffee=true
			change(0, 30, [20, 31, 0, 0, 2])
			return "咖啡配饼干，精神好多了。"
		"bonus":
			flags.erase("assignment")
			change(0, 40, [-5, -15, 0, 4, -6])
			return "临时任务完成，今天多拿 20 枚金币。"
		"team":
			flags.erase("assignment")
			change(0, 15, [-2, -3, 0, 18, 6])
			return Colleagues.award(self,partner_dept()*2,10)+"，一起解决了问题！"
		"leave":
			place = "street"
			flags.off = true
			position = Vector2(OFFICE, 413)
			return "下班啦，沿街向右回家"
		"return":
			place = "night"
			flags.erase("partner")
			if weekend(): return "到家啦，还可以再出门逛逛。"
			if flags.has("pair_early"): return "今天早早回家，一起歇一歇吧。"
			minutes = maxi(minutes, int(SHIFTS[job_index()].end) + 90)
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
			var previous_job := job_index()
			new_day()
			if weekend(): return weekday()+"休息，松果商场有集章活动！"
			if job_index() != previous_job:
				return "今天去%s报到，%s，日薪 %d。" % [job_name(),rank_name(),salary_base()]
			if rank > before: return "晋升为%s，底薪现在是 %d。" % [rank_name(), salary_base()]
			if lease: return "新的一天。房租交了 8。"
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
			return "绿植放在了玄关。"
		"lamp":
			change(15, 0, [0, 0, 0, 0, 8])
			lamp = true
			return "落地灯立在了床尾。"
		"sofa":
			change(26, 0, [0, 0, 0, 4, 8])
			sofa = true
			return "添了软靠垫，在沙发上能多恢复 8 点精力。"
		"shelf":
			change(20, 0, [0, 0, 0, 0, 8])
			shelf = true
			return "书架靠墙放好了。"
		"kitchen":
			change(18, 0, [0, 0, 0, 0, 6])
			kitchen = true
			return "带回一套调味罐，自己做的饭能多恢复 3 点精力。"
		"lease":
			change(28, 0, [0, 0, 0, 0, 6])
			lease = true
			return "租约签好了，从明天起每天房租 8。"
		"relax":
			change(0, 20, [-3, 23 if sofa else 15, 0, 0, 8])
			return "抱着软垫打了个盹，精力 +23。" if sofa else "在沙发上歇了一会儿，精力 +15。"
		"bath":
			change(0, 20, [-3, 6, 50, 0, 7])
			return "热水泡到脚趾，今天的疲惫都散了。"
		"read":
			change(0, 25, [-2, -2, 0, 3, 21])
			return "翻完一章，夹好书签，明天接着读。"
		"stove":
			if flags.get("ingredient") != "board": return ""
			flags.ingredient = "plate"
			change(0, 10, [0, -1, -1, 0, 2])
			return "煎蛋面好了，去餐桌趁热吃吧。"
		"cook":
			flags.erase("ingredient")
			change(0, 25, [58, 12 if kitchen else 9, -3, 0, 10])
			return "自己做的晚饭，比外卖暖。"
		"visit":
			change(0, 25, [-6, -4, 0, 26, 12])
			friend = true
			return "朋友来了，在房间里坐了一会儿。"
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
			coins -= 7
			return serve("jianbing")
		"milktea":
			coins -= 9
			return serve("milktea")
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
		"open_jobs":
			panel = "jobs"
			return ""
		"join0", "join1", "join2":
			var next := 0
			if id == "join1": next = 1
			elif id == "join2": next = 2
			panel = ""
			if next == job_index():
				flags.erase("next_job")
				return "继续留在%s。" % job_name()
			if work > 0 or flags.has("off"):
				flags.next_job = next
				return "明天去%s报到，今天的工资不变。" % JOB_NAME[next]
			job = next
			return "今天去%s报到，日薪 %d。" % [job_name(), salary_base()]
		"raise":
			if work != 3 or flags.has("raise") or rank < 1 or raised >= rank:
				return "每升一级可在下班前申请一次加薪。"
			flags.paid = total_pay()
			flags.raise = true
			raised += 1
			return "加薪成功，明天起日薪 +8。"
	return ""

func execute(id: String) -> String:
	if id in ["enter","lobby","lift"] and weekend(): return "今天休息，周一再来吧。"
	if id in Colleagues.CHOICES: return Colleagues.apply(self,id)
	if id=="chat" and (place!="office" or work>=3 or Colleagues.talked(self,job_index()*2)): return ""
	if id=="lunch" and (place!="office" or work>=3 or flags.has("lunch")): return ""
	if id=="lobby" and (place!="street" or flags.has("off")): return ""
	if id=="lift" and place!="lobby": return ""
	if id in ["take_team","take_bonus"] and panel!="boss": return ""
	if id in ["work","meeting","director","team","bonus","leave"] and (place!="office" or id!=office_task() or panel!=""): return ""
	if id=="assist" and (place!="office" or work<1 or work>2 or flags.has("assist")): return ""
	if id in ["bread", "coffee", "team", "bonus", "jianbing", "milktea"]:
		panel = ""
	if id in ["meeting", "assist", "wash", "breakfast", "chat", "snooze", "lunch", "play", "dinner", "team", "bonus", "coffee", "bread", "snack", "soap", "event", "jianbing", "milktea", "bouquet", "greet", "cook", "visit", "bath", "read", "relax"]:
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
	phone = {}
	for key in config.get_section_keys("game"):
		if key == "phone":
			phone = Phone.restore(config.get_value("game", key))
		elif key in SAVE_FIELDS:
			set(key, config.get_value("game", key))
