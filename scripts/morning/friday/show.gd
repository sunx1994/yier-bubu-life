extends RefCounted
## Only the two bears' Friday screening. The original shop owns admission,
## popcorn, the screening reward, and all single-player/colleague visits.
const Stars = preload("res://scripts/morning/diary/stars.gd")
const Shorts = preload("res://scripts/cinema_show.gd")
const EARLY := 18*60+30
const LATE := 20*60+30
const BREAK := 4.55
const LABELS := {
	"fri_early":"18:30  一起去", "fri_late":"20:30  晚一点", "fri_later":"等会儿再说", "fri_no":"今天不去啦",
	"fri_begin":"一起看电影","fri_back":"先不入座","fri_snack":"买爆米花  5 币",
	"fri_give":"先给布布","fri_take":"接过这一颗","fri_watch":"继续看电影",
	"fri_more":"也分你一颗","fri_home":"一起回家","fri_exit":"回到影厅",
	"fri_keep":"看看票根","fri_put":"收好票根","fri_story":"那一幕","fri_us":"和你坐在一起","fri_resume":"继续放映"
}
var scene := ""
var age := 0.
var elapsed_film := 0.
var film := 0
var shared := ""
var first := ""
var answer := ""
var stopped := false
var gate_time := 0.

static func memory(l,days:=0) -> Dictionary:
	var m = l.souvenirs.get("last_screening")
	if not m is Dictionary or m.get("day")!=l.day-days or not m.get("film") is int or m.film not in [0,1]: return {}
	if m.get("share") not in ["","give","take","both"] or m.get("answer") not in ["","story","us"]: return {}
	return m

static func moment(index:int) -> String:
	return "信封变成爱心" if index==0 else "鲸鱼跃出海面"

static func next_morning(m:Dictionary) -> String:
	if m.answer=="us": return "下次看电影，也要坐在你旁边。"
	if m.answer=="story": return "我梦见那架小飞机飞到咱家了！" if m.film==0 else "昨晚梦见我们坐船去看鲸鱼了。"
	if m.share!="": return "下回还买那桶甜甜的爆米花吧。"
	return "昨天那张《"+Shorts.TITLES[m.film]+"》的票根还在呢。"

func change(c,next:String) -> void:
	scene = next
	age = 0.
	stopped = false
	c.life.panel = "friday" if next!="" else ""
	c.note_time = 0.
	c.buttons.clear()

func can_start(l) -> bool:
	return l.flags.get("screening") in [EARLY,LATE] and l.minutes<=l.flags.screening

func options(l) -> Array:
	if stopped: return ["fri_resume"]
	match scene:
		"invite":
			if age<1.05: return []
			var list := []
			if l.minutes<=EARLY: list.append("fri_early")
			if l.minutes<=LATE: list.append("fri_late")
			list.append_array(["fri_later","fri_no"])
			return list
		"ready":
			if age<.55: return []
			var list := []
			if can_start(l): list.append("fri_begin")
			elif l.minutes<=LATE: list.append("fri_late")
			if l.minutes<=LATE and not l.flags.has("popcorn"): list.append("fri_snack")
			list.append("fri_back")
			return list
		"offer":
			if age>=1.45: return ["fri_take","fri_give","fri_watch"]
		"share":
			if age>=2.85: return ["fri_more","fri_watch"] if shared!="both" else ["fri_watch"]
		"credits":
			if age>=1.65: return ["fri_home","fri_exit"]
		"talk":
			if age>=2.28: return ["fri_story","fri_us"]
		"reply":
			if age>=3.65: return ["fri_keep"]
		"souvenir":
			if age>=.43: return ["fri_put"]
	return []

func cancel(c) -> void:
	match scene:
		"invite": command(c,"fri_later",true)
		"offer": command(c,"fri_watch",true)
		"souvenir": change(c,"put_away")
		"playing","share": stopped = not stopped
		"gather","ready","credits","talk","reply": change(c,"")

func command(c,id:String,skip:=false) -> void:
	var l = c.life
	if not skip and id not in options(l): return
	match id:
		"fri_later","fri_no":
			change(c,"")
			l.flags.film_offer = "later" if id=="fri_later" else "no"
			c.message("布布：我在这儿，想好再叫我。" if id=="fri_later" else "布布：好呀，今天早点休息。")
		"fri_early","fri_late":
			var slot := EARLY if id=="fri_early" else LATE
			if scene=="ready":
				l.flags.screening = slot
				age = 0.
			else:
				change(c,"")
				if c.shift.meet!="met": c.shift.command(c,"pair_meet")
				if c.shift.meet!="met" or not c.breakfast.accompanied: return
				Stars.accept(l,"film")
				l.flags.film_offer = "yes"
				l.flags.screening = slot
				c.store.pal.meet(c,1)
				c.store.depart(c,"cinema")
		"fri_begin":
			if not can_start(l) or not c.at_screen() or not l.flags.has("checked") or l.flags.has("cinema"): return
			l.change(0,l.flags.screening-l.minutes,[0,0,0,0,0])
			elapsed_film = 0.
			shared = ""
			answer = ""
			film = l.flags.ticket
			change(c,"playing")
		"fri_snack":
			change(c,"")
			c.request("popcorn")
		"fri_back","fri_exit": change(c,"")
		"fri_give","fri_take","fri_more":
			shared = id.trim_prefix("fri_") if id!="fri_more" else "both"
			if id!="fri_more": first = shared
			change(c,"share")
		"fri_watch": change(c,"playing")
		"fri_resume": stopped = false
		"fri_home":
			change(c,"")
			c.target_floor(c.store.spots.shop_exit,"fri_door")
		"fri_story","fri_us":
			answer = id.trim_prefix("fri_")
			change(c,"reply")
		"fri_keep":
			var record := memory(l)
			if not record.is_empty(): record.answer = answer
			change(c,"souvenir")
		"fri_put": change(c,"put_away")
	c.play_cue("tap")

func advance(c,delta:float) -> void:
	if stopped: return
	var l = c.life
	age += delta
	match scene:
		"gather":
			c.follow_companion(delta,c.store.seat_peer())
			if c.store.pal.feet.distance_to(c.store.seat_peer())<.14:
				c.companion_dy = -1
				change(c,"ready")
			elif age>6.:
				change(c,"")
				c.message("等布布走到过道，再点第二排吧。")
		"playing":
			var before := elapsed_film
			elapsed_film = minf(Shorts.DURATION,elapsed_film+delta)
			if before<BREAK and elapsed_film>=BREAK and l.flags.has("popcorn"):
				elapsed_film = BREAK
				change(c,"offer")
			elif elapsed_film>=Shorts.DURATION:
				if not c.at_screen() or l.flags.has("cinema"):
					change(c,"")
					return
				c.store.finish(c,"show")
				l.souvenirs.last_screening = {"day":l.day,"film":film,"share":shared,"answer":""}
				change(c,"credits")
		"put_away":
			if age>=1.23:
				change(c,"")
				c.message("布布把两张票根叠在一起，收进了抽屉。",3.)

func lines(c) -> Array:
	var l = c.life
	var title:String = Shorts.TITLES[film]
	if stopped: return ["","放映暂停了。"]
	match scene:
		"invite":
			if age<1.05: return ["布布","一二，先别急着回家。"]
			var old := Stars.previous(l,"film")
			if not old.is_empty(): return ["布布",Stars.invite("film",old)]
			return ["布布","今晚一起看电影吧？我想和你坐第二排。"]
		"gather": return ["一二","布布，这边。位置给你留好啦。"]
		"ready":
			if not can_start(l):
				return ["布布","错过这场了。用原票换到八点半吧？" if l.minutes<=LATE else "末场已经开映了，我们改天再来。"]
			return ["布布",l.clock(l.flags.screening)+" 的《"+Shorts.TITLES[l.flags.ticket]+"》，坐这儿刚刚好。"]
		"offer": return ["布布","嘘……这颗裹了好多焦糖，给你。"]
		"share":
			if age<1.95: return ["",""]
			if shared=="both": return ["布布","一人一颗，刚好一样甜。"]
			if shared=="give": return ["布布","唔，好甜！我也挑一颗给你。"]
			return ["一二","好脆。我也给你找一颗大的。"]
		"credits":
			if age<1.65: return ["布布","片尾都放完啦，你还在笑。"]
			return ["一二","回家再聊聊《"+title+"》吧？"]
		"talk":
			if age<2.28: return ["布布","两张票根都在，一张也没弄丢。"]
			return ["布布","《"+title+"》里，你最想再看一次的是哪一幕？"]
		"reply":
			if age<1.87:
				return ["一二",moment(film)+"那一幕。" if answer=="story" else "你坐在我旁边，偷偷笑的那一幕。"]
			if answer=="story":
				return ["布布","那我也给你写封信。地址就写，沙发的另一边。" if film==0 else "以后我们也去海边吧。你看鲸鱼，我看你。"]
			return ["布布","因为你挑的那颗爆米花，真的好甜。" if shared in ["both","give"] else "原来我们俩都在偷偷看对方。"]
	return ["",""]
