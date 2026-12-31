extends RefCounted
## The paper trail rides in the existing pair checkpoint. No viewport or file paths.
const GIFTS := ["小灯塔","蓝帆船","贝壳风铃"]
const VIEWS := ["灯塔朝霞","蓝帆海湾","晚霞沙滩"]
const FINDS := ["小海星","粉扇贝","蓝海螺"]
const PRICES := [3,4,5]
const LIMIT := 12

static func trip_id(l,t) -> int:
	# Checkout can be on a different day, also after a hotel F3.
	var day:int = t.stay.booked if t.stay.booked>0 else l.day
	return day*1440+t.start

static func read(l) -> Dictionary:
	var data := {"shells":[0,0,0],"gifts":[],"cards":[]}
	var raw = l.souvenirs.get("qinghai")
	if not raw is Dictionary: return data
	var finds = raw.get("shells")
	if finds is Array and finds.size()==3:
		for i in 3:
			if finds[i] is int and finds[i]>0 and finds[i]<=l.day: data.shells[i] = finds[i]
	for name in ["gifts","cards"]:
		var entries = raw.get(name)
		if not entries is Array: continue
		var trips := []
		var kinds := []
		for item in entries.slice(0,LIMIT):
			if not item is Dictionary or not item.get("kind") is int or item.kind not in [0,1,2]: continue
			if not item.get("day") is int or item.day<1 or item.day>l.day: continue
			if not item.get("trip") is int or item.trip in trips: continue
			if item.trip<1440 or item.trip/1440 not in [item.day,item.day-1]: continue
			if name=="gifts" and item.kind in kinds: continue
			var seen:bool = item.get("seen") is bool and item.seen
			data[name].append({"kind":item.kind,"day":item.day,"trip":item.trip,"seen":seen})
			trips.append(item.trip)
			kinds.append(item.kind)
	return data

static func collect(l,index:int) -> void:
	var data := read(l)
	if data.shells[index]==0:
		data.shells[index] = l.day
		l.souvenirs.qinghai = data

static func any(data:Dictionary) -> bool:
	return data.shells.count(0)<3 or not data.cards.is_empty() or not data.gifts.is_empty()

static func find_entry(rows:Array,field:String,value:int) -> int:
	for i in rows.size():
		if rows[i][field]==value: return i
	return -1

static func reason(data:Dictionary,l,t,kind:int,mail:bool) -> String:
	var rows:Array = data.cards if mail else data.gifts
	var i := find_entry(rows,"trip",trip_id(l,t))
	if i>=0:
		var k:int = rows[i].kind
		return "已寄出「%s」，回家等信吧。"%VIEWS[k] if mail else "这趟选了%s，回家再一起拆吧。"%GIFTS[k]
	if mail: return ""
	if find_entry(rows,"kind",kind)>=0: return "家里已经有%s啦。"%GIFTS[kind]
	if l.coins<PRICES[kind]: return "还差 %d 币。寄张明信片也很好呀！"%(PRICES[kind]-l.coins)
	return ""

static func take(l,t,kind:int,mail:bool) -> bool:
	if t.phase!="gifts" or not t.paid or kind not in [0,1,2]: return false
	var data := read(l)
	if reason(data,l,t,kind,mail)!="": return false
	var rows:Array = data.cards if mail else data.gifts
	if not mail: l.coins -= PRICES[kind]
	rows.push_front({"kind":kind,"day":l.day,"trip":trip_id(l,t),"seen":false})
	if rows.size()>LIMIT: rows.resize(LIMIT)
	l.souvenirs.qinghai = data
	return true
