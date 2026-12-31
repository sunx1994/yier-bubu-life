extends RefCounted
## Ingredients are bought now. Only the cost of ingredients actually served
## belongs to a cup. Split the day's cumulative margin, even across early closes.
const ITEMS := ["咖啡豆","鲜奶","草莓"]
const COST := [3,2,2]
const DRINKS := ["蜂蜜拿铁","冰美式","草莓牛乳"]
const USE := [[1,1,0],[1,0,0],[0,1,1]]
const PRICE := [12,9,10]
const LAST := 19*60+45
const CAP := 9
var day:int
var stock := [0,0,0]
# This is a subset of stock[2]. Each three-guest shift has just one berry order.
var farm_stock := 0
var farm_used := false
var basket := [0,0,0]
var paid := 0
var spent := 0
var scores := []
var visits := [0,0,0]

static func valid(row,limit:int,n:int=3) -> bool:
	if not row is Array or row.size()!=n: return false
	for x in row:
		if not x is int or x<0 or x>limit: return false
	return true

func _init(l,history:=false) -> void:
	day = l.day
	var d = l.souvenirs.get("roastery")
	if not d is Dictionary or not d.get("day") is int or d.day<1 or d.day>day: return
	if valid(d.get("stock"),CAP): stock = d.stock.duplicate()
	if d.get("farm_stock") is int and d.farm_stock in range(stock[2]+1):
		farm_stock = d.farm_stock
	if valid(d.get("visits"),day): visits = d.visits.duplicate()
	if d.day!=day and not history: return
	day = d.day
	if d.get("spent") is int and d.spent>=0 and d.spent<=100: spent = d.spent
	if d.get("scores") is Array and d.scores.size()<=3 and valid(d.scores,2,d.scores.size()):
		scores = d.scores.duplicate()
		paid = scores.size()
		farm_used = d.get("farm_used") is bool and d.farm_used and posmod(2-day,3)<paid

func save(l) -> void:
	# An unpaid ticket is local to the open counter. The scene locks F2/F3.
	l.souvenirs.roastery = {"day":day,"spent":spent,"stock":stock.duplicate(),
		"scores":scores.slice(0,paid),"visits":visits.duplicate()}
	if farm_stock>0: l.souvenirs.roastery.farm_stock = farm_stock
	if farm_used: l.souvenirs.roastery.farm_used = true

func guest(i:int) -> int:
	return (day+i)%3

static func traded_today(l) -> bool:
	# Delivering fruit from home alone is not a visit to the shop.
	var d = l.souvenirs.get("roastery")
	if not d is Dictionary or d.get("day")!=l.day: return false
	return (d.get("spent") is int and d.spent>0) or (d.get("scores") is Array and not d.scores.is_empty())

func need() -> Array:
	var left := [0,0,0]
	for i in range(scores.size(),3):
		for j in 3: left[j] += USE[guest(i)][j]
	for j in 3: left[j] = maxi(left[j]-stock[j],0)
	return left

func cost(row:Array) -> int:
	return row[0]*COST[0]+row[1]*COST[1]+row[2]*COST[2]

func buy(l) -> String:
	if l.day!=day or l.minutes>LAST or scores.size()>=3: return "今天收工啦。"
	if not valid(basket,CAP) or cost(basket)==0: return "先挑原料，按 R 可以补齐今天的量。"
	for j in 3:
		if stock[j]+basket[j]>CAP: return "每种最多存 9 份。"
	var bill := cost(basket)
	if l.coins<bill: return "还差 %d 币。按 V 清空，先买一杯的量吧。"%(bill-l.coins)
	for j in 3: stock[j] += basket[j]
	spent += bill
	basket = [0,0,0]
	l.change(bill,0,[0,0,0,0,0])
	if scores.size()==paid: save(l)
	return ""

func missing(i:int) -> String:
	for j in 3:
		if stock[j]<USE[i][j]: return ITEMS[j]
	return ""

func serve(l,i:int,tip:int) -> bool:
	if scores.size()>=3 or i!=guest(scores.size()) or tip<0 or tip>2: return false
	if l.day!=day or l.minutes>LAST or missing(i)!="": return false
	for j in 3: stock[j] -= USE[i][j]
	if USE[i][2]>0 and farm_stock>0:
		farm_stock -= 1
		farm_used = true
	scores.append(tip)
	visits[i] += 1
	l.change(0,15,[0,0,0,0,0])
	return true

func totals(begin:=0,end:=-1) -> Dictionary:
	var t := {"sales":0,"tips":0,"used":0,"profit":0}
	for i in range(begin,scores.size() if end<0 else end):
		var q := guest(i)
		t.sales += PRICE[q]
		t.used += cost(USE[q])
		if farm_used and USE[q][2]>0: t.used -= COST[2]
		t.tips += scores[i]
	t.profit = t.sales+t.tips-t.used
	return t

func payout() -> Vector2i:
	var all := totals()
	var before := totals(0,paid)
	var brown := floori(all.profit*.5)-floori(before.profit*.5)
	return Vector2i(all.sales+all.tips-before.sales-before.tips-brown,brown)

func settle(c) -> bool:
	if paid>=scores.size() or day!=c.life.day: return false
	var coins := payout()
	paid = scores.size()
	c.life.coins += coins.x
	c.shift.money += coins.y
	save(c.life)
	return true
