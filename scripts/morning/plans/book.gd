extends RefCounted
## An itinerary is a suggestion. Only concrete events can stamp its stops.
const Diary = preload("res://scripts/morning/diary/journal.gd")
const Till = preload("res://scripts/morning/roastery/ledger.gd")
const Train = preload("res://scripts/morning/rail/trip.gd")
const STOPS := ["park","shop","trip"]
const TITLE := {"park":"草地放风筝","shop":"两颗豆子","trip":"海风号旅行","delivery":"送一杯拿铁","garden":"照料小薄荷","early":"提前下班"}
const NOTES := {"park":"我们一起在草地上玩了好久。","shop":"我们一起招待了街坊。","trip":"两张车票，一起到了晴海。",
	"delivery":"布布把热拿铁送到了楼下。","garden":"布布给窗台的小薄荷浇了水。","early":"我们决定把下午留给自己。"}
const RECALL := {"park":"我还记得草尖挠脚心的感觉。","shop":"还记得一起收摊时的咖啡香吗？","trip":"上回一出车站就闻到了海风。",
	"delivery":"那杯拿铁送到时，还是热的。","garden":"小薄荷长出一对新叶子啦。","early":"上回早早回家，天还亮着呢。"}

static func past(l) -> Array:
	var safe := []
	var saved = l.souvenirs.get("daybook")
	if saved is Array and saved.size()<=84:
		for row in saved:
			if row is Dictionary and row.get("day") is int and row.day>=maxi(1,l.day-13) and row.day<=l.day \
					and row.get("time") is int and row.time>=0 and row.time<1440 and row.get("kind") is String and TITLE.has(row.kind):
				safe.append(row)
	return safe

static func recent(l,today:=false) -> String:
	var rows := past(l)
	for i in range(rows.size()-1,-1,-1):
		if today or rows[i].day<l.day: return rows[i].kind
	return ""

static func done(l,k:String) -> bool:
	for row in past(l):
		if row.day==l.day and row.kind==k: return true
	return false

static func stamp(l,k:String) -> bool:
	if not TITLE.has(k) or done(l,k): return false
	var rows := past(l)
	rows.append({"day":l.day,"time":l.minutes,"kind":k})
	l.souvenirs.daybook = rows.slice(-84)
	Diary.note(l,l.day,"free_day",[k])
	return true

static func route(l) -> Array:
	var route_today := []
	var a = l.flags.get("agenda")
	if a is Array and a.size()<=3:
		for k in a:
			if k in STOPS and k not in route_today: route_today.append(k)
	return route_today

static func remaining(l) -> Array:
	return route(l).filter(func(k): return not done(l,k))

static func price(l) -> int:
	var ledger := Till.new(l)
	return ledger.cost(ledger.need())

static func suggest(l) -> String:
	var last := recent(l)
	if l.flags.has("rain_day") and l.coins>=price(l): return "shop"
	if l.coins<price(l): return "park"
	if last=="park" or last=="delivery": return "shop"
	if l.coins>=Train.FARE+2 and l.minutes<Train.LAST-25 and (last=="shop" or l.day%7==6): return "trip"
	return "park"

static func invite(l,k:String) -> Array:
	var last := recent(l)
	var line:String = RECALL.get(last,"")
	if k=="shop":
		if l.flags.has("rain_day"): return [line if line!="" else "屋檐上的雨滴敲得真响。","下雨了，去店里煮咖啡吧？"]
		return [line if line!="" else "我想念街坊们了。","一起开店？我来打奶泡。"]
	if k=="trip":
		return [line if line!="" else "今天想去远一点的地方。","坐海风号去看海，好吗？"]
	if l.coins<price(l): line = "今天省点钱，风筝我带着。"
	elif l.flags.has("rain_day"): line = "等雨小一点，带上伞吧。"
	return [line if line!="" else "窗帘被吹得鼓起来了。","一二，陪我去放风筝吧？"]

static func solo(c) -> String:
	if c.life.flags.has("rain_day") or c.breakfast.needs[1]<35: return "garden"
	for row in past(c.life):
		if row.day==c.life.day-1 and row.kind=="delivery": return "garden"
	return "delivery"

static func hint(l,k:String) -> String:
	match k:
		"park": return "跑三次放高风筝，或一起野餐"
		"shop": return "先去采购，再接待街坊  ·  补齐 %d 币"%price(l)
		"trip": return "松果广场转车  ·  双人往返 %d 币"%Train.FARE
	return ""

static func blocked(c,k:String) -> String:
	var l = c.life
	if k=="shop" and l.minutes>Till.LAST: return "小店打烊了，换一站吧。"
	if k=="trip":
		var bus:bool = l.place!="street" or not c.at_terminal()
		if l.minutes>Train.LAST or (bus and l.place=="street" and l.minutes+c.Ticket.new(c).duration()>Train.LAST):
			return "今天赶不上末班车了，换一站吧。"
		if l.coins<Train.FARE+int(bus)*c.Ticket.BUS_FARE: return "车费不够，先去开店赚点钱吧。"
	return ""
