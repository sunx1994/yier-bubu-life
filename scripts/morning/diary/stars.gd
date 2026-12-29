extends RefCounted
## The actual meal, photo or ticket remains the proof of a second visit.
## A star can connect two days once. A heart never triggers an invitation.
const Cafe = preload("res://scripts/shop_catalog.gd")
const Films = preload("res://scripts/cinema_show.gd")
const HOME := ["breakfast","hug","gift","mall"]

static func choices(day:int) -> Array:
	match day%7:
		5: return ["film"]
		6: return ["mall","gift","breakfast","hug"]
		0: return ["cafe"]
		_: return ["breakfast","hug"]

static func valid(j:Dictionary,d:int,p) -> bool:
	if not p is Dictionary or not p.get("origin") is int or p.origin>=d: return false
	var k = p.get("kind")
	return k in choices(d) and j.marks.get(p.origin,{}).get(k)=="star" and j.days.get(p.origin,{}).has(k)

static func restore(j:Dictionary,links) -> void:
	if not links is Dictionary: return
	var used := {}
	for d in links:
		var p = links[d]
		if not d is int or not j.days.has(d) or not valid(j,d,p) or not j.days[d].has(p.kind): continue
		var key := [p.origin,p.kind]
		if used.has(key) or p.get("reply") not in ["","then","now"]: continue
		used[key] = true
		j.links[d] = {"origin":p.origin,"kind":p.kind,"reply":p.reply}

static func suggest(l,j:Dictionary,keep_promise:bool) -> void:
	if l.flags.has("star_offer") or j.marks.is_empty(): return
	var available := choices(l.day)
	var used := {}
	for p in j.links.values(): used[[p.origin,p.kind]] = true
	var best := 0
	var choice := ""
	for d in j.marks:
		if d<=best or d>=l.day: continue
		for k in available:
			if keep_promise and k in ["hug","breakfast"]: continue
			if j.marks[d].get(k)!="star" or used.has([d,k]): continue
			best = d
			choice = k
			break
	if best: l.flags.star_offer = {"origin":best,"kind":choice,"accepted":false}

static func offer(l) -> Dictionary:
	var p = l.flags.get("star_offer")
	if not p is Dictionary or not p.get("accepted") is bool: return {}
	var j = l.souvenirs.get("journal")
	if not j is Dictionary or not j.has("links") or j.links.has(l.day) or not valid(j,l.day,p): return {}
	return p

static func previous(l,kind:String) -> Array:
	var p := offer(l)
	return l.souvenirs.journal.days[p.origin][kind] if p.get("kind")==kind else []

static func accept(l,k:String) -> void:
	var p := offer(l)
	if p.get("kind")==k: p.accepted = true

static func finish(l,j:Dictionary,action:String) -> bool:
	var p := offer(l)
	if not p.get("accepted",false) or not j.days.get(l.day,{}).has(p.kind): return false
	if action!=(p.kind if p.kind in ["breakfast","hug"] else "return"): return false
	for link in j.links.values():
		if link.origin==p.origin and link.kind==p.kind: return false
	j.links[l.day] = {"origin":p.origin,"kind":p.kind,"reply":""}
	l.flags.erase("star_offer")
	return true

static func dish(a:Array) -> String:
	return Cafe.DISPLAYS.cafe[Cafe.ITEMS.cafe.find(a[0])]

static func invite(kind:String,a:Array) -> String:
	match kind:
		"film": return "《%s》那页有颗星。今晚还坐第二排，好吗？"%Films.TITLES[a[0]]
		"cafe": return "那颗星星我还记得。上次你点了%s，今天呢？"%dish(a)
		"mall": return "还记得商场那张合影吗？再去拍一张吧！"
		"gift": return "上次抓到了%s。再去给它找个伴吧？"%a[0]
		"hug": return "你画星星的那个抱抱，今天能再抱一次吗？"
	return "那顿早饭旁边有颗星星。今天也一起吃吧？"

static func caption(kind:String,a:Array) -> String:
	match kind:
		"film": return "第二排  ·  《%s》"%Films.TITLES[a[0]]
		"cafe": return dish(a)+("  ·  分一块蛋糕" if a[1] else "  ·  靠窗的圆桌")
		"gift": return "%s  ·  %s抓到的"%[a[0],a[1]]
		"mall": return "商场里的合影"
		"hug": return "给你一个抱抱"
	return "早安，两份早餐"

static func reply(k:String,first:Array,again:Array,choice:String) -> String:
	if choice=="then":
		match k:
			"cafe": return "你点的是%s。那天我就想，下次还要坐你对面。"%dish(first)
			"film": return "我还记得《%s》。灯亮了，你还在笑。"%Films.TITLES[first[0]]
			"gift": return "那天%s掉进洞口的时候，我们两个都跳了起来！"%first[0]
			"mall": return "那天倒数到一的时候，我还想再靠你近一点。"
			"hug": return "那天你没说话，抱了一下我就懂了。"
		return "那天早上，我偷偷把椅子挪近了一点。"
	match k:
		"cafe":
			if first[0]!=again[0]: return "从%s换成了%s，坐在我对面的还是你。"%[dish(first),dish(again)]
			return "我记住啦，还是老样子。下次点单让我来猜。"
		"film": return "连电影都没换，可我还是想看你笑。" if first[0]==again[0] else "换了一部电影，身边的位置还是留给你。"
		"gift": return "两个%s，刚好一对！"%again[0] if first[0]==again[0] else "这下%s和%s也有伴啦。"%[first[0],again[0]]
		"mall": return "把两张都留着吧，喜欢哪张就摆哪张。"
		"hug": return "那我把今天这个抱抱，悄悄加长一点。"
	return "明天也给你留个位置，就在我旁边。"
