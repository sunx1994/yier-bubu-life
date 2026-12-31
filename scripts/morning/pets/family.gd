extends RefCounted
## A single optional companion. Only the small record below lives in a pair save.
const NAMES := ["团子","年糕","奶糖","小满","栗子","松松"]
const CARE := {"eat":1,"pet":2,"play":4,"sleep":8}
const JOURNAL = preload("res://scripts/morning/diary/journal.gd")
const LENGTH := {"hello":1.65,"eat":3.2,"pet":2.8,"play":3.4}
var data:Dictionary
var adopted := false
var kind := "cat"
var nick := 0
var action := "idle"
var t := 0.
var line := ""
var bonus := ""
var owner := 0
var rounds := 0

static func read(l) -> Dictionary:
	var p = l.souvenirs.get("pet")
	if not p is Dictionary or p.get("kind") not in ["cat","dog"] or p.get("name") not in NAMES: return {}
	for k in ["since","last","days","mask","bond"]:
		if not p.get(k) is int or p[k]<0: return {}
	if p.since<1 or p.since>l.day or p.last>l.day or (p.last!=0 and p.last<p.since): return {}
	if not p.get("asleep") is bool or p.mask>15 or (p.asleep and not (p.mask&8)): return {}
	if (p.days==0)!=(p.last==0) or (p.days==0)!=(p.mask==0): return {}
	if p.days>0 and p.days>p.last-p.since+1: return {}
	if p.bond<p.days or p.bond>4*p.days: return {}
	return p

static func size_for(p:Dictionary) -> float:
	return 1. if p.is_empty() else 1.+.045*mini(3,p.days)

func _init(l) -> void:
	data = read(l)
	if data.is_empty():
		line = "一二，它趴在我鞋子上，不肯走了。"
		return
	kind = data.kind
	nick = NAMES.find(data.name)
	if data.last==l.day and data.asleep:
		action = "sleep"
		t = 2.
		line = "嘘，%s还在做梦呢。"%data.name
	else:
		action = "hello"
		line = "%s一听见脚步声就跑过来了！"%data.name
		if data.last!=l.day and data.days>0:
			line = "%s又叼着球来找你了。" %data.name if data.mask&4 else "%s又长大了一点点。"%data.name

func nickname() -> String:
	return NAMES[nick]

func title() -> String:
	if data.is_empty(): return "小橘猫" if kind=="cat" else "小奶狗"
	if data.days>=4 and data.bond>=8: return "形影不离"
	if data.days>=2: return "开始黏人"
	return "初来乍到"

func fed(day:int) -> bool:
	return not data.is_empty() and data.last==day and (data.mask&1)!=0

func begin(cmd:String) -> void:
	bonus = ""
	action = cmd
	t = 0.

func remember_photo(l,file:String) -> void:
	# Keep the first event on the page and use the latest portrait from that day.
	JOURNAL.note(l,l.day,"pet",[kind,nickname(),"photo",file])

func command(l,cmd:String) -> void:
	if data.is_empty():
		if cmd in ["cat","dog"]:
			kind = cmd
			begin("hello")
			line = "这只小猫的爪子，像四颗小汤圆。" if kind=="cat" else "看，尾巴摇得快要飞起来啦！"
		elif cmd=="name":
			nick = (nick+1)%NAMES.size()
			line = "%s？你看，它听懂了！"%nickname()
			begin("hello")
		elif cmd=="adopt":
			adopted = true
			data = {"kind":kind,"name":nickname(),"since":l.day,"last":0,"days":0,"mask":0,"bond":0,"asleep":false}
			l.souvenirs.pet = data
			JOURNAL.note(l,l.day,"pet",[kind,nickname(),"adopt"])
			begin("hello")
			line = "%s，欢迎回家！以后我们就是一家三口啦。"%nickname()
		return
	if action=="sleep":
		if cmd=="sleep":
			data.asleep = false
			begin("hello")
			line = "%s，睡醒啦？来，伸个懒腰。"%nickname()
		else: line = "让它再睡会儿吧。想陪它玩就先叫醒它。"
		return
	if cmd not in CARE: return
	if cmd=="eat" and fed(l.day):
		line = "小肚子已经圆鼓鼓了，明天再喂吧。"
		return
	if cmd==action and t<.6: return
	begin(cmd)
	if data.last!=l.day:
		data.last = l.day
		data.days += 1
		data.mask = 0
		data.asleep = false
	if not (data.mask & CARE[cmd]):
		data.mask |= CARE[cmd]
		data.bond += 1
		bonus = "亲密 +1"
	JOURNAL.note(l,l.day,"pet",[kind,nickname(),cmd])
	match cmd:
		"eat": line = "听，咔嚓咔嚓的，吃得多香呀。"
		"pet":
			owner = rounds%2
			rounds += 1
			line = ("它把脑袋往你手心里送呢。" if owner==0 else "好软呀，轮到我摸摸啦！")
		"play": line = "一二，传给我！看它能跳多高。"
		"sleep":
			data.asleep = true
			line = "晚安，%s。今晚我们都做个好梦。"%nickname()

func advance(dt:float) -> void:
	t += dt
	if LENGTH.has(action) and t>=LENGTH[action]:
		if action=="play": line = "它又把球推回来了，还想再玩一轮呢。"
		if action=="eat": line = "哇，一粒都没剩！"
		begin("idle")
