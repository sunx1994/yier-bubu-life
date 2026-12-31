extends RefCounted
const Ledger = preload("res://scripts/morning/roastery/ledger.gd")
const Journal = preload("res://scripts/morning/diary/journal.gd")
const CROPS := ["小番茄","胡萝卜","草莓"]
const ROWS := ["tomato","carrot","berry"]
const LABEL := ["一起播种","浇水","明天再来","一起采摘"]
const TIMES := {"sow":1.52,"water":2.12,"pick":1.72,"chop":2.05,"stir":2.42,"eat":2.9,"send":1.85}
# Each pot stores 0 for bare soil, -1 for dry seeds, or the day it was watered.
var pots := [0,0,0]
var basket := [0,0,0]
var eaten := 0
var day:int
var selected := 0
var action := ""
var kitchen := ""
var t := 0.
var line := ""
var stock := 0

func _init(l) -> void:
	day = l.day
	stock = Ledger.new(l).stock[2]
	var data = l.souvenirs.get("farm")
	if data is Dictionary:
		if Ledger.valid(data.get("basket"),Ledger.CAP): basket = data.basket.duplicate()
		if data.get("eaten") is int and data.eaten>=0 and data.eaten<=day: eaten = data.eaten
		var row = data.get("pots")
		if row is Array and row.size()==3:
			for i in 3:
				if row[i] is int and row[i]>=-1 and row[i]<=day: pots[i] = row[i]
	for i in 3:
		if level(i)==3 or level(i)==1:
			selected = i
			break
	hint()

func level(i:int) -> int:
	if pots[i]==0: return 0
	if pots[i]==-1: return 1
	return 2 if pots[i]==day else 3

func hint() -> void:
	match level(selected):
		0: line = "一二，一起种点"+CROPS[selected]+"吧。"
		1: line = "你扶着苗，我来浇水。浇过水，明早就能收啦。"
		2: line = "喝饱水啦！明天就能摘，出远门也不用担心。"
		3: line = CROPS[selected]+"长好啦！你来摘，我在旁边接着。"

func remember(l,event:String,photo:="") -> void:
	var old:Array = Journal.clean(l).days.get(day,{}).get("farm",[])
	if old.size()==2 and photo=="": photo = old[1]
	if old.size()>0:
		if old[0]=="both" or event in ["photo","water"]:
			event = old[0]
		elif old[0] in ["berry","soup"]:
			event = old[0] if event in ["pick",old[0]] else "both"
	Journal.note(l,day,"farm",[event,photo] if photo!="" else [event])

func save(l,event:="") -> void:
	l.souvenirs.farm = {"pots":pots.duplicate(),"basket":basket.duplicate(),"eaten":eaten}
	if event!="": remember(l,event)

func start(id:String,words:String) -> void:
	action = id
	t = 0.
	line = words

func advance(dt:float) -> void:
	if action=="": return
	t += dt
	if t<TIMES[action]: return
	match action:
		"sow","water": hint()
		"chop": line = "都切好啦。帮我把番茄和胡萝卜倒进锅里吧。"
		"stir": line = "咕嘟咕嘟……闻到香味了吗？一人一碗。"
		"eat": line = "连最后一口都喝完了。下回多放一颗番茄吧！"
	action = ""

func command(c,id:String) -> void:
	var l = c.life
	if day!=l.day or action!="": return
	if kitchen!="":
		if id=="cancel":
			kitchen = ""
			hint()
		elif id=="go":
			if kitchen=="cut":
				kitchen = "hot"
				start("stir","我来搅，你看着火。小心别烫着爪子。")
			elif kitchen=="hot" and basket[0]>0 and basket[1]>0 and eaten!=day:
				basket[0] -= 1
				basket[1] -= 1
				eaten = day
				for needs in [l.needs,c.breakfast.needs]:
					needs[0] = mini(100,needs[0]+14)
				kitchen = "served"
				start("eat","趁热喝吧，一二！咱们俩的饱腹都增加了。")
				save(l,"soup")
			else:
				kitchen = ""
				hint()
		return
	if id in ROWS:
		selected = ROWS.find(id)
		hint()
	elif id=="go":
		match level(selected):
			0:
				pots[selected] = -1
				start("sow","我把土松一松，你把种子轻轻放进来。")
				save(l)
			1:
				pots[selected] = day
				start("water","慢慢浇，别把小苗冲倒了。")
				save(l,"water")
			2: hint()
			3:
				if basket[selected]>Ledger.CAP-2:
					line = "篮子里每种只能装 9 份。先腾出两个位置吧。"
					return
				pots[selected] = 0
				basket[selected] += 2
				start("pick",CROPS[selected]+"收了两份！"+("拿去小店做草莓牛乳吧。" if selected==2 else "凑齐番茄和胡萝卜就能煮汤啦。"))
				save(l,"pick")
	elif id=="cook":
		if eaten==day: line = "今天喝过蔬菜汤啦。剩下的留给明天吧。"
		elif basket[0]<1 or basket[1]<1: line = "煮两碗汤要小番茄和胡萝卜各一份。"
		else:
			kitchen = "cut"
			start("chop","一二切胡萝卜，我来准备番茄。")
	elif id=="send":
		# Keep the previous receipt, even when the shop hasn't opened today.
		var book := Ledger.new(l,true)
		if basket[2]<1: line = "等草莓熟了，摘一份送去两颗豆子吧。"
		elif book.stock[2]>=Ledger.CAP: line = "店里已经有 9 份草莓，先用掉一些吧。"
		else:
			basket[2] -= 1
			book.stock[2] += 1
			book.farm_stock += 1
			stock = book.stock[2]
			book.save(l)
			save(l,"berry")
			start("send","给两颗豆子送去一份草莓，下一杯牛乳能省 2 币。")
