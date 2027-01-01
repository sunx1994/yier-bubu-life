extends RefCounted
## One bounded record per guest. Journal rows encode the same facts in two ints.
const DAYS := [6,13,20]
const MENU := ["果茶拼盘","番茄意面","暖心火锅"]
const PRICE := [0,8,12]
const GIFTS := ["手作花束","手绘明信片","蜂蜜面包"]
const WISH := ["让花开满松果镇","给远方的朋友写封信","明天也有热面包"]

static func birthday(day:int) -> int:
	return DAYS.find((day-1)%28+1)

static func valid(mask,code,day:int) -> bool:
	if not (mask is int and mask in range(1,8) and code is int and code in range(27)): return false
	var who:int = code/9
	var host_day := birthday(day)
	if host_day>=0 and (mask & (1<<host_day)) and who!=host_day: return false
	return (mask & (1<<who))!=0

static func last(l,i:int) -> Dictionary:
	var rows = l.souvenirs.get("house_guests")
	if not rows is Dictionary: return {}
	var row = rows.get(i)
	if not row is Dictionary or not row.get("day") is int or row.day<1 or row.day>l.day: return {}
	if not valid(row.get("mask"),row.get("code"),row.day) or not (row.mask & (1<<i)): return {}
	if not row.get("visits") is int or row.visits<1 or row.visits>row.day: return {}
	return row

static func remember(l,mask:int,code:int) -> void:
	var rows := {}
	for i in 3:
		var old := last(l,i)
		if mask & (1<<i):
			rows[i] = {"day":l.day,"mask":mask,"code":code,"visits":old.get("visits",0)+1}
		elif not old.is_empty(): rows[i] = old
	l.souvenirs.house_guests = rows

static func recall(l,i:int) -> String:
	var row := last(l,i)
	if row.is_empty(): return ""
	if row.code/9==i:
		var prefix := "那天的生日礼物" if birthday(row.day)==i else "上回你们送的"
		return prefix+"「"+GIFTS[row.code%3]+"」，我还记得呢！"
	return "你们家的"+MENU[row.code/3%3]+"真好吃，下回换我来招待！"
