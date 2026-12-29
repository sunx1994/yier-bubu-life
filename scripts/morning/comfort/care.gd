extends RefCounted
## Active only while both bears are present. Choices stay local until they rest.
const LABELS := {
	"care_walk":"陪你慢慢走回家", "care_stay":"待会儿再走",
	"care_listen":"我听着呢", "care_water":"倒杯温水", "care_space":"安静陪着你",
	"care_pass":"递给布布", "care_cover":"盖上小毯子", "care_near":"借你肩膀",
	"care_quiet":"就这样坐着", "care_done":"慢慢起身"
}
var scene := ""
var age := 0.
var mood := ""
var heard := false
var water := false
var silence := false
var close := false

# Do not infer a failed order from a cancellation or a delivery from the date.
static func feeling(c) -> String:
	if c.shift.order=="expired": return "missed_order"
	if c.shift.meet=="missed": return "missed_meet"
	if c.breakfast.needs[1]<42 or c.life.minutes>=21*60: return "sleepy"
	if c.breakfast.needs[0]<30: return "hungry"
	if c.shift.order=="paid": return "walked"
	return "easy"

static func memory(l,days_ago:=0) -> Dictionary:
	var m = l.souvenirs.get("last_care")
	if not m is Dictionary or m.get("day")!=l.day-days_ago: return {}
	if m.get("mood") not in ["missed_order","missed_meet","sleepy","hungry","walked","easy"]: return {}
	for field in ["heard","water","close"]:
		if not m.get(field) is bool: return {}
	return m

static func morning(m:Dictionary) -> String:
	if m.close: return "昨天靠了你好一会儿。肩膀还酸不酸？"
	if m.water: return "昨天你给我倒的水，温度刚刚好。"
	if m.heard: return "昨晚说出来以后，心里松快多了。"
	return "昨晚就那么一起坐着，真好。"

func change(c,next:String) -> void:
	scene = next
	age = 0.
	c.life.panel = "comfort" if next!="" else ""
	c.note_time = 0.
	c.buttons.clear()

func start(c,where:String) -> void:
	mood = feeling(c)
	heard = false
	water = false
	silence = false
	close = false
	change(c,where)
	c.play_cue("pop")

func options() -> Array:
	match scene:
		"gate":
			if age>=2.15: return ["care_walk","care_stay"]
		"sit":
			if age>=3.15: return ["care_listen","care_water","care_space"]
		"listen":
			if age>=1.55: return ["care_water","care_cover"]
		"offer":
			if age>=.4: return ["care_pass"]
		"sip":
			if age>=3.35: return ["care_cover"]
		"cover":
			if age>=1.75:
				if mood=="sleepy" or silence: return ["care_quiet"]
				return ["care_near","care_quiet"]
		"rest":
			if age>=3.1: return ["care_done"]
	return []

func advance(c,delta:float) -> void:
	age += delta
	if scene=="going" and age>=.72:
		change(c,"")
		c.request("guide")
	elif scene=="rise" and age>=2.12:
		change(c,"")
		if c.can_sit():
			# The ordinary sofa owns time and both bears' recovery. No extra reward.
			c.evening.resting = true
			c.commit("relax")
			c.life.souvenirs.last_care = {"day":c.life.day,"mood":mood,"heard":heard,"water":water,"close":close}
			c.message("布布：肚子在叫了，去吃饭吧。" if mood=="hungry" else "布布：好多了。谢谢你陪我慢慢坐了一会儿。",4.)

func command(c,id:String) -> void:
	if scene in ["going","rise"]: return
	if id=="care_exit":
		change(c,"")
		c.message("还在公司门口，随时可以走。" if c.life.place=="street" else "想歇一会儿，随时可以再坐下。")
		return
	if id not in options(): return
	match id:
		"care_walk","care_stay":
			c.life.flags.care_asked = true
			if id=="care_walk": c.life.flags.care_slow = true
			change(c,"going" if id=="care_walk" else "")
			if id=="care_stay": c.message("布布：那就再吹一会儿风吧。")
		"care_listen":
			heard = true
			change(c,"listen")
		"care_water": change(c,"offer")
		"care_pass":
			water = true
			change(c,"sip")
		"care_space","care_cover":
			silence = id=="care_space"
			change(c,"cover")
		"care_near","care_quiet":
			close = id=="care_near"
			change(c,"rest")
		"care_done": change(c,"rise")
	c.play_cue("tap")

func lines(c) -> Array:
	match scene:
		"gate":
			if mood=="easy":
				return ["一二","今天过得怎么样？"] if age<1.9 else ["布布","挺好的，我还想跟你说说今天的事。"]
			if age<2.1: return ["一二","布布，你怎么低着头呀？累了吗？"]
			if mood=="hungry": return ["布布","有点饿了。咱们回家吃点东西吧。"]
			if mood=="walked": return ["布布","送完咖啡，脚底板都酸了。能走慢一点吗？"]
			return ["布布","嗯，今天想早点回家，歇一歇。"]
		"sit":
			if age<1.2: return ["一二","来，坐这边。"]
			if age<3.15:
				if mood=="easy": return ["一二","刚才在路上，你想跟我说什么？" if c.life.flags.has("care_asked") else "今天有什么想跟我说的吗？"]
				return ["一二","脚还酸吗？今天辛苦啦。" if mood=="walked" and c.life.flags.has("care_asked") else "你看起来有点累。想让我陪你一会儿吗？"]
			match mood:
				"walked": return ["布布","嗯。跑了一趟，坐下才觉得累。"]
				"missed_order": return ["布布","那杯咖啡没送到，心里还惦记着。"]
				"missed_meet": return ["布布","今天没在门口等到你，有一点失落。"]
				"sleepy": return ["布布","嗯……眼皮都快撑不住了。"]
				"hungry": return ["布布","肚子有点空。歇一下，咱们就去吃饭吧。"]
				_: return ["布布","今天倒不累。就想和你挤一挤沙发。"]
		"listen":
			if age<1.55: return ["一二","我在呢，不着急，慢慢说。"]
			match mood:
				"walked": return ["布布","一路都怕咖啡洒出来，手攥得好紧。"]
				"missed_meet": return ["布布","下次晚一点也没关系，记得告诉我呀。"]
				"missed_order": return ["布布","我已经尽力了。说出来，心里好受一点了。"]
				"sleepy": return ["布布","今天想安静一会儿。你就坐在这儿，好吗？"]
				"hungry": return ["布布","我都能想象到厨房飘出来的香味了。"]
				_: return ["布布","你刚坐下来，这个小角落就刚好满了。"]
		"offer": return ["一二","试过水温啦，刚刚好。"]
		"sip":
			if age<1.6: return ["一二","慢慢喝，小心杯子。"]
			return ["布布","捧着好暖呀。手也放松了。" if mood=="walked" else "嗯，温温的，真舒服。"]
		"cover":
			if age<1.75: return ["一二","把腿也盖好。"]
			if silence or mood=="sleepy": return ["布布","我们就这样静静坐一会儿吧。"]
			return ["布布","可以借你的肩膀靠一会儿吗？"]
		"rest":
			if age<1.7: return ["一二","来，靠过来一点。" if close else "嗯，我就在这儿。"]
			if not close: return ["",""]
			return ["布布","刚才还绷得紧紧的，现在能松口气了。" if mood=="walked" else "这里好暖和……"]
	return ["",""]
