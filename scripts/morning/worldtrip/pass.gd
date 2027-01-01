extends RefCounted
## Four independent return passes. Reload always lands on a safe pavement.
const Book = preload("res://scripts/morning/diary/journal.gd")
const CITY := ["霜松市","柚汤镇","晴海港","蓝钟国"]
const SITE := ["白杉雪山","山间温泉","星潮号游轮","风铃城"]
const TRAVEL := ["雪线缆车","露天风吕","海上巡游","国际航班"]
const FARE := [8,6,12,18]
const MINUTES := [110,65,150,225]
const PHOTO := ["alpine","onsen","liner","abroad"]
const CHOICE := [["珊瑚红","湖水蓝"],["柚子汤","花瓣汤"],["左舷","右舷"],["寄给一二","寄给布布"]]
const VERBS := ["插上队旗","一起泡汤","寻找海豚","寄明信片"]
const INTRO := ["布布  ·  缆车到山顶了！给我们的小队选面旗吧。","一二  ·  雪花飘到池子里，一下就化了。","布布  ·  看看哪边有水花，咱们去找海豚！","一二  ·  选个收信人，给家里的我们写张明信片吧。"]
const SPAN := [4.6,2.7,5.4,4.3]
const DELTA := [[-4,-5,0,3,8],[0,14,16,5,5],[-6,-4,0,6,9],[-9,-7,0,8,11]]
const EMPTY := {"tickets":[0,0,0,0],"stamps":[0,0,0,0],"picks":[0,0,0,0]}
var data:Dictionary
var day:int
var index := 0
var choice := 0
var mode := "map"
var age := 0.
var action := -1.
var wide := false
var hint := ""
var home := false
var offset := 0.
var stride := 0.
var walking := 0.
var complete := false

static func valid(d,today:int) -> bool:
	if not d is Dictionary: return false
	for key in EMPTY:
		if not d.get(key) is Array or d[key].size()!=4: return false
		for v in d[key]:
			if not v is int or v<0 or v>today: return false
	for i in 4:
		if d.stamps[i]>d.tickets[i] or d.picks[i]>1: return false
	return true

func _init(l,reading:bool) -> void:
	day = l.day
	home = reading
	var prior = l.souvenirs.get("worldtrip")
	data = prior.duplicate(true) if valid(prior,day) else EMPTY.duplicate(true)
	for i in 4:
		if data.stamps[i]==0:
			index = i
			break

func count() -> int:
	return 4-data.stamps.count(0)

func paid() -> bool:
	return data.tickets[index]==day

func dolphin() -> int:
	return (day/2)%2

func letter() -> String:
	return ["一二，下次换我带路。只要牵着手，走错也没关系。","布布，等我们老了，还来这里听风车转吧。"][data.picks[3]]

func change(next:String) -> void:
	mode = next
	hint = ""
	age = 0.
	action = -1.
	wide = false
	offset = 0.
	walking = 0.

func save(c) -> void:
	c.life.souvenirs.worldtrip = data.duplicate(true)
	c.route_checkpoint()

func start(c) -> bool:
	if mode!="map" or home or day!=c.life.day or age<.32: return false
	var l = c.life
	if not paid():
		if l.minutes+MINUTES[index]>=1440:
			hint = "赶不上今天的返程了，改天早点来吧。"
			return false
		if l.coins<FARE[index]:
			hint = "一二还差 %d 币，先看看别处吧。"%(FARE[index]-l.coins)
			return false
		l.change(FARE[index],MINUTES[index],[0,0,0,0,0])
		data.tickets[index] = day
	complete = data.stamps[index]==day
	choice = data.picks[index] if complete else 0
	change("travel" if not complete else "visit")
	save(c)
	c.play_cue("start")
	return true

func diary(c,file:="") -> void:
	var row := [index,choice]
	if file!="": row.append(file)
	Book.note(c.life,day,"worldtrip",row)

func finish(c) -> void:
	if mode!="visit" or not paid() or complete or day!=c.life.day or age<.25: return
	if index==2 and choice!=dolphin():
		hint = "布布  ·  听见了吗？水花声在另一边！"
		return
	complete = true
	data.stamps[index] = day
	data.picks[index] = choice
	action = 0.
	hint = ""
	wide = false
	offset = 0.
	walking = 0.
	c.life.change(0,0,DELTA[index])
	for j in 5:
		c.breakfast.needs[j] = clampi(c.breakfast.needs[j]+DELTA[index][j],0,100)
	diary(c)
	save(c)
	c.play_cue("bell")

func tick(c,dt:float) -> void:
	age += dt
	if action>=0.: action += dt
	if mode=="travel" and age>=SPAN[index]:
		change("visit")
		c.buttons.clear()
		c.play_cue("pop")
	walking = 0.
	if mode!="visit" or (complete and index==1) or (action>=0. and action<2.5): return
	var bound:float = [1.3,.6,1.5,1.2][index]
	var right := .52 if index==3 or (index==0 and complete) else bound
	var x := clampf(offset+c.axes().x*dt*2.,-bound,right)
	walking = signf(x-offset)
	stride += absf(x-offset)*5.
	offset = x
