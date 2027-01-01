extends RefCounted
## Small durable record inside the pair slot. Preview and animation state never enter saves.
const NAMES := ["杏桃小筑","松风别院"]
const COST := [240,360]
const ROOMS := ["庭院","一楼暖厅","二楼书房"]
const TASKS := ["浇花","煮可可","一起读书"]
const TIMES := [10,15,20]
const Journal = preload("res://scripts/morning/diary/journal.gd")
const EMPTY := {"fund":0,"kind":-1,"signed":0,"share":0,"moved":0,"water":0,"flowers":0,"cocoa":0,"read":0}
const DATES := ["water","cocoa","read"]
var data := {}
var pick := 0
var room := 0
var mode := "tour"
var hint := ""
var age := 0.
var doing := 0.
var near := false
var offset := Vector2.ZERO
var stairs := 0
var stride := 0.
var walking := false
var face := 0.

static func valid(d,day:int) -> bool:
	if not d is Dictionary: return false
	for k in EMPTY:
		if not d.get(k) is int or d[k]<EMPTY[k]: return false
	if d.kind>=COST.size() or d.fund>COST[1] or d.signed>day or d.moved>day: return false
	if d.kind<0:
		if d.signed or d.share or d.moved: return false
	elif d.fund!=0 or d.signed<1 or d.share>COST[d.kind] or (d.moved and d.moved<d.signed): return false
	for k in DATES:
		if d[k] and (not d.moved or d[k]<d.moved or d[k]>day): return false
	return d.flowers<=3 and d.flowers<=d.water and (d.flowers>0)==(d.water>0)

static func state(l) -> Dictionary:
	var d = l.souvenirs.get("villa")
	return d if valid(d,l.day) else EMPTY

static func caption(l) -> String:
	var d := state(l)
	if d.moved: return "我的新家"
	if d.signed: return "去搬家"
	return "一起看房"

func _init(l) -> void:
	data = state(l).duplicate()
	if data.signed:
		pick = data.kind
		mode = "live" if data.moved else "pack"

func save(c) -> void:
	c.life.souvenirs.villa = data.duplicate()
	c.villa_checkpoint()

func change(next:String) -> void:
	mode = next
	hint = ""
	age = 0.
	walking = false

func go(n:int) -> void:
	if room==n: return
	room = n
	offset = Vector2.ZERO
	face = 0.
	doing = 0.
	change(mode)

func due(c) -> Vector2i:
	var remaining:int = maxi(0,COST[pick]-data.fund)
	var first:int = mini(remaining,c.life.coins)
	return Vector2i(first,remaining-first)

func buy(c) -> void:
	var l = c.life
	if data.signed or state(l).signed: return
	var bill := due(c)
	if bill.y>c.shift.money:
		hint = "还差 %d 币。看房免费，等攒够再来吧！"%(bill.y-c.shift.money)
		return
	if mode!="confirm":
		change("confirm")
		return
	if age<.45: return
	var extra:int = maxi(0,data.fund-COST[pick])
	l.coins += extra-bill.x
	c.shift.money -= bill.y
	data.fund = 0
	data.share = bill.y
	data.kind = pick
	data.signed = l.day
	go(0)
	change("pack")
	save(c)
	c.play_cue("bell")

func settle(c) -> void:
	if data.moved or not data.signed: return
	var l = c.life
	if l.minutes+60>=1440:
		change("pack")
		hint = "搬家要一小时，明早再来吧。钥匙已经收好啦。"
		return
	l.change(0,60,[0,-4,0,8,10])
	l.lease = false
	data.moved = l.day
	Journal.note(l,l.day,"villa",[pick,0])
	change("live")
	hint = "布布  ·  钥匙一人一把。以后，这里就是我们的家啦！"
	save(c)
	c.play_cue("bell")

func enjoy(c) -> void:
	var l = c.life
	if data[DATES[room]]==l.day:
		hint = ["今天浇好啦。明天再来看看花。","可可已经喝过啦，明天再煮一壶。","书签夹好啦，明天接着读。"][room]
		return
	if l.minutes+TIMES[room]>=1440:
		hint = "夜深了，先回卧室休息吧。"
		return
	offset = Vector2.ZERO
	face = 0.
	walking = false
	doing = 3.6
	data[DATES[room]] = l.day
	if room==0: data.flowers = mini(3,data.flowers+1)
	var gains:Array = [[0,0,0,4,6],[9,5,0,5,0],[0,6,0,5,9]][room]
	l.change(0,TIMES[room],gains)
	for i in 5: c.breakfast.needs[i] = mini(100,c.breakfast.needs[i]+gains[i])
	hint = ["布布  ·  花圃开了 %d 丛花，明天换我浇水！"%data.flowers,"布布  ·  这杯棉花糖多一点，给你！","一二  ·  你读左边，我读右边。再翻一页吧。"][room]
	var previous = Journal.book(l).days.get(l.day,{}).get("villa",[])
	var row:Array = [pick,room+1] if previous.is_empty() else previous.duplicate()
	if data.moved!=l.day: row[1] = room+1
	Journal.note(l,l.day,"villa",row)
	save(c)
	c.play_cue("pop")

func command(c,cmd:String) -> void:
	if stairs: return
	if cmd=="stairs" and mode in ["live","tour"] and room!=0:
		stairs = 1 if room==1 else -1
		near = false
		doing = 0.
		room = 1
		offset = Vector2.ZERO
		change(mode)
		return
	if cmd=="view":
		near = not near
		return
	if mode in ["tour","live"] and cmd in ["yard","hall","loft"]:
		go(["yard","hall","loft"].find(cmd))
		return
	match mode:
		"tour":
			if cmd=="next":
				pick = 1-pick
				change("tour")
			elif cmd=="bank": change("bank")
			elif cmd=="go": buy(c)
		"bank":
			if cmd=="go":
				var amount:int = mini(20,mini(c.life.coins,COST[pick]-data.fund))
				if amount<=0:
					hint = "房款已经够啦。" if data.fund>=COST[pick] else "一二的钱包空啦。"
					return
				c.life.coins -= amount
				data.fund += amount
				hint = "一二往小猪存钱罐放了 %d 币。"%amount
				save(c)
			elif cmd=="refund" and data.fund>0:
				c.life.coins += data.fund
				data.fund = 0
				hint = "已全部退回一二的钱包。"
				save(c)
		"confirm":
			if cmd=="go": buy(c)
		"pack":
			if cmd=="go":
				if c.life.minutes+60>=1440: hint = "搬家要一小时，明早再来吧。"
				else: change("boxes")
		"boxes":
			if cmd=="go" and age>.6: change("truck")
		"live":
			if cmd=="go" and doing<=0.: enjoy(c)

func tick(c,dt:float) -> void:
	age += dt
	if stairs:
		if age>=3.1:
			var dest := 2 if stairs==1 else 1
			stairs = 0
			go(dest)
			change(mode)
		return
	if mode=="truck" and age>=3.4: settle(c)
	doing = maxf(0.,doing-dt)
	walking = false
	if mode not in ["live","tour"] or doing>0.: return
	var v:Vector2 = c.axes().normalized()
	if v==Vector2.ZERO:
		face = lerp_angle(face,0.,minf(1.,dt*6.))
		return
	var limit := [Vector2(2.64,.93),Vector2(1.45,.52),Vector2(2.12,.69)][room] as Vector2
	var to := (offset+v*dt*2.8).clamp(-limit,limit)
	if room==0 and to.x<-.59: to.y = minf(to.y,.23)
	stride += offset.distance_to(to)*4.8
	walking = not offset.is_equal_approx(to)
	offset = to
	face = lerp_angle(face,atan2(v.x,v.y),minf(1.,dt*10.))
