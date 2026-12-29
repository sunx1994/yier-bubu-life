extends RefCounted
## An outfit is [top, bottom, shoes, hat, satchel]. Zero keeps the original mesh.
const ORIGINAL := [0,0,0,0,1]
const STYLES := ["","berry","marina","lemon","luna","fern"]
const TABS := ["套装","上衣","下装","鞋子","帽子","背包"]
const LABELS := [
	["居家睡衣","莓果野餐","海风水手","柠檬远足","月光小兔","松林小鹿"],
	["小花睡衣","草莓开衫","水手衫","薄荷风衣","月光绒衫","松绿马甲"],
	["睡裤","莓果百褶裙","水洗短裤","灯芯绒短裤","花瓣裙","栗子短裤"],
	["软底拖鞋","蝴蝶结皮鞋","海蓝运动鞋","小黄雨靴","兔球鞋","焦糖短靴"],
	["不戴帽子","雏菊贝雷帽","海军帽","柠檬渔夫帽","软耳兔帽","小鹿帽"],
	["轻装出门","焦糖小背包"]
]
const PRESETS := [[0,0,0,0,1],[1,1,1,1,0],[2,2,2,2,0],[3,3,3,3,1],[4,4,4,4,0],[5,5,5,5,0]]
const NOTES := ["今天就在家里，慢慢过。","带上小点心，去草地上坐坐吧。","风刚刚好，想和你一起看海。","踩到小水坑，也不怕啦！","兔耳朵一晃一晃的，真可爱。","好像闻到了松树的香味。"]
const NAMES := ["一二","布布"]
var purchases := {}
var pair := []
var who := 0
var tab := 0
var line := "今天穿什么好呢？"
var drag := false
var start_x := 0.
var start_angle := 0.
var angle := 0.
var goal := 0.
var pose := 0
var flash := 0.
var age := 0.
var intro := 0

# The final two rows store Bubu's portraits and his own pajama pieces.
static func cell(bear:int,section:int,index:int) -> Vector2i:
	if bear==1:
		if section==0: return Vector2i(index,6)
		if index==0 and section<=3: return Vector2i(section-1,7)
	return Vector2i(index,section)

# Pieces belong to the recipient. A malformed entry never unlocks another slot.
static func piece(bear:int,section:int,index:int) -> String:
	return "%d/%d/%d"%[bear,section,index]

static func owned(l) -> Dictionary:
	var records = l.souvenirs.get("boutique")
	var result := {}
	if not records is Dictionary: return result
	for i in 2:
		for t in range(1,5):
			for n in range(4,STYLES.size()):
				var id := piece(i,t,n)
				var item = records.get(id)
				if item is Dictionary and item.get("day") is int and item.day>=1 and item.day<=l.day and item.get("from") is int and item.from in [0,1]:
					result[id] = item
	return result

func has(bear:int,section:int,index:int) -> bool:
	return index<4 or purchases.has(piece(bear,section,index))

func count_owned(bear:int,index:int) -> int:
	var count := 0
	for t in range(1,5): count += int(has(bear,t,index))
	return count

func choices() -> Array:
	var visible := []
	for n in LABELS[tab].size():
		if has(who,tab,n) or (tab==0 and count_owned(who,n)>0): visible.append(n)
	return visible

static func read(l) -> Array:
	var book := owned(l)
	var stored = l.souvenirs.get("closet")
	var result := []
	for id in ["yier","bubu"]:
		var raw = stored.get(id) if stored is Dictionary else null
		var look := ORIGINAL.duplicate()
		if raw is Array and raw.size()==look.size():
			for i in look.size():
				if raw[i] is int and raw[i]>=0 and raw[i]<LABELS[i+1].size():
					if raw[i]<4 or book.has(piece(result.size(),i+1,raw[i])): look[i] = raw[i]
		result.append(look)
	return result

func _init(l) -> void:
	purchases = owned(l)
	pair = read(l)

func save(l) -> void:
	if pair==[ORIGINAL,ORIGINAL]: l.souvenirs.erase("closet")
	else: l.souvenirs.closet = {"yier":pair[0].duplicate(),"bubu":pair[1].duplicate()}

func selected() -> int:
	return PRESETS.find(pair[who]) if tab==0 else pair[who][tab-1]

func choose(index:int) -> void:
	if index not in choices(): return
	if tab==0:
		if count_owned(who,index)==4:
			pair[who] = PRESETS[index].duplicate()
			line = NOTES[index]
		else:
			for t in range(1,5):
				if has(who,t,index): pair[who][t-1] = index
			line = "先试试我们带回来的那几件吧。"
	else:
		pair[who][tab-1] = index
		line = ["","这件穿起来软乎乎的。","转个圈，让我也看看。","走两步，看看合不合脚。","帽檐有没有挡住眼睛呀？","转过来，看看背后。"][tab]
	if index>=4:
		for t in range(1,5):
			if tab!=0 and tab!=t: continue
			var item = purchases.get(piece(who,t,index))
			if item and item.from!=who:
				line = "还记得吗？这件是我送你的。"
				break
	goal = PI if tab==5 else 0.
	pose = 1 if tab==3 else 0

func match_pair() -> void:
	for i in 4:
		if not has(1-who,i+1,pair[who][i]):
			line = "我还缺这件，下回一起去买吧！"
			return
	pair[1-who] = pair[who].duplicate()
	goal = 0.
	pose = 2
	line = "穿得一样，靠近一点拍张照吧！"

func spin(delta:float) -> void:
	angle = lerpf(angle,goal,1.-exp(-12.*delta))
	age += delta
	flash = maxf(0.,flash-delta)

