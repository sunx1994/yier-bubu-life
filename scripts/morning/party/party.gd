extends RefCounted
const Guests = preload("res://scripts/morning/neighbors/book.gd")
const Record = preload("res://scripts/morning/party/keepsake.gd")
const Journal = preload("res://scripts/morning/diary/journal.gd")
const DURATION := 45
var stage := "invite"
var age := 0.
var mask := 0
var menu := 0
var gift := 0
var recipient := 0
var birthday := -1
var day := 0
var hint := ""
var photo := ""
var group := []
var guestbook
var course := 0
var speaker := -1

func _init(l) -> void:
	day = l.day
	birthday = Record.birthday(day)
	guestbook = Guests.new(l)
	mask = 1<<birthday if birthday>=0 else 1
	set_group()

func set_group() -> void:
	group = []
	for i in 3:
		if invited(i): group.append(i)
	if group.is_empty(): return
	recipient = birthday if celebrating() else group[0]
	if celebrating() and group.size()==3:
		group.erase(birthday)
		group.insert(1,birthday)
	gift = recipient

func invited(i:int) -> bool:
	return i>=0 and (mask & (1<<i))!=0

func celebrating() -> bool:
	return invited(birthday)

func title() -> String:
	return Guests.NAMES[birthday]+"的生日会" if celebrating() else "街坊来家里做客"

func enter(next:String) -> void:
	stage = next
	age = 0.
	hint = ""

func ready(l) -> bool:
	if day!=l.day or l.flags.has("hosted_today") or l.minutes+DURATION>=1440:
		hint = "今天先歇歇，明天再约吧。"
	elif mask==0: hint = "至少邀请一位街坊吧。"
	elif l.coins<Record.PRICE[menu]: hint = "一二的钱包不够啦，换成免费的果茶拼盘吧。"
	else: return true
	return false

func receipt() -> Array:
	var data := [mask,recipient*9+menu*3+gift]
	if not photo.is_empty(): data.append(photo)
	return data

func serve(c) -> void:
	var l = c.life
	if not ready(l): return
	l.flags.hosted_today = true
	var meal := [8+menu*4,0,0,12,9]
	l.change(Record.PRICE[menu],DURATION,meal)
	for k in 5: c.breakfast.needs[k] = mini(100,c.breakfast.needs[k]+meal[k])
	for i in group: guestbook.save_visit(i)
	Record.remember(l,mask,receipt()[1])
	Journal.note(l,day,"party",receipt())
	enter("dinner")
	c.play_cue("bell")

func words() -> String:
	if hint!="": return hint
	var name:String = Guests.NAMES[recipient]
	match stage:
		"welcome":
			if age<1.7: return "布布  ·  门铃响啦！我去开门，你来招呼大家。"
			if celebrating(): return name+"  ·  你们竟然记得我的生日！"
			return name+"  ·  "+guestbook.greeting(recipient)
		"gift": return "布布  ·  送给"+name+"什么好呢？我来系蝴蝶结。"
		"offer":
			if gift==recipient:
				return name+"  ·  "+["花束放在床头，醒来就能看见！","这张卡片，我要留给自己。","你们也会烤面包啦！"][gift]
			return name+"  ·  谢谢你们的"+Record.GIFTS[gift]+"，我好喜欢！"
		"candles": return name+"  ·  我许个愿……"+Record.WISH[recipient]+"。"
		"toast": return "一二  ·  为今天能坐在一起，干杯！"
		"dinner":
			if speaker>=0:
				return Guests.NAMES[speaker]+"  ·  "+["窗台上那盆花交给我，明天来帮你换土。","你们下回出门旅行，记得给我寄张卡片呀。","这道"+Record.MENU[menu]+"真香！下回我带面包来配。"][speaker]
			return "布布  ·  "+("生日快乐！一起分蛋糕吧。" if celebrating() else "趁热吃，给大家分一分吧。")
		"farewell": return "布布  ·  我来收碗。下次再来呀！"
	return ""

func command(c,id:String) -> void:
	var n := int(id.right(1))
	if stage=="invite":
		hint = ""
		if id.begins_with("pick"):
			mask ^= 1<<n
			set_group()
		elif id.begins_with("dish"): menu = n
		elif id=="menu": menu = (menu+1)%3
		elif id=="go" and ready(c.life): enter("welcome")
		return
	if stage=="gift":
		if id=="next" and not celebrating():
			recipient = group[(group.find(recipient)+1)%group.size()]
			gift = recipient
		elif id.begins_with("pick"): gift = n
		elif id=="go": enter("offer")
	elif stage=="dinner":
		if id=="talk":
			speaker = group[course%group.size()]
			course += 1
			hint = ""
		elif id=="go": enter("farewell")
	elif id=="go":
		match stage:
			"welcome":
				if age>=1.7: enter("gift")
			"offer":
				if age>.8: enter("candles" if celebrating() else "toast")
			"toast","candles":
				if age>.6: serve(c)
