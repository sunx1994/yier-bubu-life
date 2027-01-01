extends RefCounted
## Only completed work goes into the pair slot. A draft can always be discarded.
const Journal = preload("res://scripts/morning/diary/journal.gd")
const Neighbors = preload("res://scripts/morning/neighbors/book.gd")
const ROLE := ["活动策划","插画师","撰稿人"]
const SKILL := ["统筹","绘画","写作"]
const WORK := ["市集邀请函","橱窗海报","故事绘本"]
const THEME := ["花田","海风","星夜"]
const COPY := ["来赶集","慢慢走","晚安呀"]
const BEARS := ["一二","布布"]
const PRINT := ["明信片","折页画册"]
const PRICE := [5,9]
const COST := [6,12]
const FEE := 24
const EMPTY := {"roles":[0,1],"xp":[[0,0,0],[0,0,0]],"practice":[0,0],"order":[0,0],"review":[0,0],
	"earned":[0,0],"founded":0,"sales":0,"runs":0,"profit":0,"repute":0,"cover":0}
var data := {}
var who := 0
var mode := "desk"
var theme := 0
var copy := 0
var premium := 0
var offer := 0
var day := 1
var age := 0.
var hint := ""
var receipt := ""
var detail := ""
var last := ""

static func between(value,high:int) -> bool:
	return value is int and value>=0 and value<=high

static func pair(row,high:int) -> bool:
	return row is Array and row.size()==2 and between(row[0],high) and between(row[1],high)

static func valid(d,now:int) -> bool:
	if not d is Dictionary or not pair(d.get("roles"),2) or not pair(d.get("earned"),now*64): return false
	if not pair(d.get("review"),now) or not pair(d.get("order"),now) or not pair(d.get("practice"),now): return false
	if not d.get("xp") is Array or d.xp.size()!=2: return false
	for row in d.xp:
		if not row is Array or row.size()!=3: return false
		for v in row:
			if not between(v,12): return false
	for k in ["founded","sales","runs"]:
		if not between(d.get(k),now): return false
	return _valid_shop(d,now)

static func _valid_shop(d,now:int) -> bool:
	if not between(d.get("cover"),2) or not between(d.get("repute"),5): return false
	if not d.get("profit") is int or d.profit < -now*12 or d.profit>now*120: return false
	if not d.sales: return d.runs==0 and d.repute==0 and d.profit==0
	return d.founded>0 and d.sales>=d.founded and d.runs>0 and d.runs<=d.sales-d.founded+1 and d.repute<=d.runs

func _init(l) -> void:
	day = l.day
	var prev = l.souvenirs.get("dreams")
	if valid(prev,day): data = prev.duplicate(true)
	else:
		data = EMPTY.duplicate(true)
		data.roles[0] = l.next_job()
	theme = data.cover

func role() -> int:
	return data.roles[who]

func points(i:int) -> int:
	return data.xp[i][data.roles[i]]

func level(i:int) -> int:
	return 1+points(i)/3

func change(next:String) -> void:
	mode = next
	age = 0.
	hint = ""

func record(c,event:int=-1) -> void:
	if event>=0: Journal.note(c.life,day,"dreams",[who,role(),event])
	c.life.souvenirs.dreams = data.duplicate(true)
	c.dream_checkpoint()
	c.play_cue("bell" if event>=0 else "tap")

func grow(i:int,n:int) -> void:
	data.xp[i][data.roles[i]] = mini(12,points(i)+n)

func finish(c,action:String,title:String,summary:String,event:int) -> void:
	last = action
	receipt = title
	detail = summary
	change("result")
	record(c,event)

func client() -> int:
	return (day-1+who+offer)%3

func wants() -> int:
	return (client()+day/3)%3

func slogan() -> int:
	return (day+role()+offer)%3

func matches() -> int:
	return int(theme==wants())+int(copy==slogan())

func payment() -> int:
	return 8+level(who)*3+matches()*4+offer*5

func trend() -> int:
	return day%3

func units() -> int:
	var demand:int = 3+int(theme==trend())*2+(level(0)+level(1))/3+data.repute/2
	return mini(10,maxi(1,demand-premium*(4 if day%2==1 else 1)))

func room_for(c,mins:int,effort:int,both:=false) -> bool:
	if c.life.minutes+mins>=1440: hint = "快到午夜啦，明天再继续。"
	elif (both or who==0) and c.life.needs[1]<effort: hint = "一二累了，先歇一会吧。"
	elif (both or who==1) and c.breakfast.needs[1]<effort: hint = "布布累了，先歇一会吧。"
	else: return true
	return false

func spend(c,mins:int,effort:int,both:=false) -> void:
	c.life.change(0,mins,[0,-effort if both or who==0 else 0,0,0,0])
	if both or who==1: c.breakfast.needs[1] -= effort

# A shift, a delivery or a settled café ticket can be reviewed once per bear.
func review_source(c) -> String:
	if data.review[who]==day: return ""
	if who==0 and c.life.work==3 and c.life.flags.has("paid"): return "办公室"
	if who==1 and c.shift.order=="paid": return "配送"
	var counter = c.life.souvenirs.get("roastery")
	if counter is Dictionary and counter.get("day")==day and counter.get("scores") is Array and not counter.scores.is_empty():
		return "咖啡店"
	return ""

func command(c,cmd:String) -> void:
	if c.life.day!=day: return
	if cmd=="back":
		change("desk")
		return
	if mode=="result":
		if cmd=="go" and age>.5: change("desk")
		return
	var choice:int = ["one","two","three"].find(cmd)
	if mode=="desk":
		match cmd:
			"review":
				var source := review_source(c)
				if source=="" or points(who)==12: return
				if not room_for(c,10,1): return
				spend(c,10,1)
				grow(who,1)
				data.review[who] = day
				hint = BEARS[who]+"记下了今天的"+source+"心得，"+SKILL[role()]+"熟练度 +1。"
				record(c)
			"swap":
				who = 1-who
				change("desk")
			"role": change("role")
			"practice":
				if data.practice[who]==day: hint = "今天已经练习过啦。换另一只熊试试？"
				elif points(who)==12: hint = "这项技能已经满级啦。"
				else: change("practice")
			"order":
				if data.order[who]==day: hint = "今天交过稿啦，明天再接。"
				else:
					offer = 0
					change("order")
			"shop":
				if not data.founded: change("found")
				elif data.sales==day: change("ledger")
				else:
					premium = 0
					theme = data.cover
					change("shop")
		return
	if mode=="role" and choice>=0:
		data.roles[who] = choice
		change("desk")
		if who==0:
			var l = c.life
			l.flags.erase("next_job")
			l.act("join%d"%choice)
			l.panel = "dreams"
			hint = ("下个工作日" if l.weekend() or l.place=="night" else "今天")+"去"+l.JOB_NAME[choice]+"，原有职级保留。"
		else: hint = "布布  ·  我想试试"+ROLE[choice]+"，送咖啡的活儿也还可以接。"
		record(c)
		return
	if choice>=0 and mode in ["order","practice","shop"]: theme = choice
	if cmd=="copy" and mode in ["order","practice"]:
		copy = (copy+1)%3
		hint = ""
	if cmd=="option":
		if mode=="order": offer = 1-offer
		if mode=="shop": premium = 1-premium
		hint = ""
	if cmd!="go" or age<.35: return
	var l = c.life
	var before := level(who)
	match mode:
		"practice":
			if data.practice[who]==day or not room_for(c,20,3): return
			spend(c,20,3)
			data.practice[who] = day
			grow(who,1)
			finish(c,mode,"《"+THEME[theme]+" · "+COPY[copy]+"》完成啦",BEARS[who]+"的"+SKILL[role()]+"练习   ·   熟练度 %d / 12"%points(who),0)
		"order":
			if data.order[who]==day: return
			if offer and level(who)<2:
				hint = "进阶委托需要当前技能达到 2 级。"
				return
			var mins := 40+offer*20
			if not room_for(c,mins,6+offer*2): return
			var fee := payment()
			spend(c,mins,6+offer*2)
			if who: c.shift.money += fee
			else: l.coins += fee
			data.earned[who] += fee
			data.order[who] = day
			grow(who,2 if matches()==2 else 1)
			var note:String = "升到 %d 级！"%level(who) if level(who)>before else "熟练度 %d / 12"%points(who)
			finish(c,mode,Neighbors.NAMES[client()]+"收到"+WORK[role()]+"啦！",BEARS[who]+"收入 %d 币   ·   符合要求 %d / 2   ·   "%[fee,matches()]+SKILL[role()]+note,1)
		"found":
			if data.founded: return
			if maxi(level(0),level(1))<2: hint = "先让一位搭档的在用技能升到 2 级。"
			elif l.coins<FEE: hint = "一二还差 %d 币，先接一单吧。"%(FEE-l.coins)
			elif room_for(c,30,3,true):
				spend(c,30,3,true)
				l.coins -= FEE
				data.founded = day
				finish(c,mode,"双熊印社，今天开张！","布布  ·  我来装订，你来摆摊。第一本画册留给我们自己。",2)
		"shop":
			if not data.founded or data.sales==day: return
			var cost:int = COST[premium]
			if l.coins<cost:
				hint = "一二还差 %d 币印刷费。"%(cost-l.coins)
				return
			if not room_for(c,60,7,true): return
			var count := units()
			var net:int = count*PRICE[premium]-cost
			var share := maxi(0,net/2)
			spend(c,60,7,true)
			l.coins += net-share
			c.shift.money += share
			data.sales = day
			data.cover = theme
			data.runs += 1
			data.profit += net
			if theme==trend(): data.repute = mini(5,data.repute+1)
			for i in 2: grow(i,1)
			finish(c,mode,"售出 %d 份%s   ·   净赚 %d 币"%[count,PRINT[premium],net] if net>=0 else "今天亏了 %d 币，明天试试明信片吧。"%(-net),
				"印刷费 %d   ·   一二 %+d   /   布布 +%d   ·   口碑 %d / 5"%[cost,net-share,share,data.repute],3+premium)
