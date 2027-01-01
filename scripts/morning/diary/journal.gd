extends RefCounted
## Durable data lives inside the current pair save. A page contains only small
## event values and album basenames. Nothing is inferred from the calendar.
const Stars = preload("res://scripts/morning/diary/stars.gd")
const Basket = preload("res://scripts/morning/grocery/basket.gd")
const Box = preload("res://scripts/morning/lunch/box.gd")
const Toys = preload("res://scripts/mall_crane.gd")
const Menu = preload("res://scripts/shop_catalog.gd")
const Films = preload("res://scripts/cinema_show.gd")
const ORDER := ["bento","rain","soup","care","film","mall","gift","cafe","river","bridge","breakfast","dinner","hug","bed","nest","free_day","pet","farm","drive","camp","season","party","villa","dreams","worldtrip","ski","karaoke","bbq","claw","swim"]
const STAGES := ["刚开始合写","有了小默契","心照不宣","最好的搭档"]
const WISH := {"breakfast":"一起吃早饭","hug":"给你一个拥抱"}
const ARCHIVE := 104

static func monday(day:int) -> int:
	return day-posmod(day-1,7)

static func good_date(d,l) -> bool:
	return d is int and d>=maxi(1,monday(l.day)-7*(ARCHIVE-1)) and d<=l.day

static func filename(name,prefix:String,d:int) -> String:
	if name is String and name.length()<164 and name.begins_with(prefix+"-") and name.ends_with(".png") \
			and name==name.get_file() and not name.contains("\\") and name.contains("-d%d-m"%d):
		return name
	return ""

static func valid(kind,data,d:int) -> bool:
	if not data is Array or data.size()>(4 if kind in ["pet","ski","karaoke","bbq","claw","swim"] else 3): return false
	for v in data:
		if not (v is bool or v is int or v is String): return false
	match kind:
		"karaoke","bbq","claw","swim":
			if data.size() not in [3,4]: return false
			for i in 3:
				if not data[i] is int or data[i]<0: return false
			if kind=="karaoke" and (data[0]>1 or data[1]>1 or data[2]>100): return false
			if kind=="claw" and (data[0]>2 or data[1]>1 or data[2]>1): return false
			if kind=="bbq" and (data[0]>3 or data[1]>288 or data[2]>1): return false
			if kind=="swim" and (data[0]>1 or data[1]>2 or data[2]>600000): return false
			return data.size()==3 or (data[3]!="" and filename(data[3],kind,d)==data[3])
		"ski":
			if data.size() not in [3,4] or not data[0] is int or data[0] not in range(3) or not data[1] is int or data[1] not in [0,1] or not data[2] is int or data[2] not in range(4): return false
			return data.size()==3 or (data[3]!="" and filename(data[3],"ski",d)==data[3])
		"worldtrip":
			if data.size() not in [2,3] or not data[0] is int or data[0] not in range(4) or not data[1] is int or data[1] not in [0,1]: return false
			return data.size()==2 or (data[2]!="" and filename(data[2],["alpine","onsen","liner","abroad"][data[0]],d)==data[2])
		"dreams":
			return data.size()==3 and data[0] is int and data[0] in [0,1] and data[1] is int and data[1] in range(3) and data[2] is int and data[2] in range(5)
		"villa":
			return data.size() in [2,3] and data[0] is int and data[0] in [0,1] and data[1] is int and data[1] in range(5) and (data.size()==2 or (data[2]!="" and filename(data[2],"villa",d)==data[2]))
		"party":
			return data.size() in [2,3] and preload("res://scripts/morning/party/keepsake.gd").valid(data[0],data[1],d) and (data.size()==2 or (data[2]!="" and filename(data[2],"party",d)==data[2]))
		"season":
			return data.size() in [2,3] and data[0] is int and data[0]==((d-1)%28)/7 and data[1] is bool and data[1]==(d%7 in [6,0]) and (data.size()==2 or (data[2]!="" and filename(data[2],"season",d)==data[2]))
		"camp":
			return data.size() in [2,3] and data[0] is int and data[0] in [0,1,2] and data[1] is bool and (data.size()==2 or (data[2]!="" and filename(data[2],"camp",d)==data[2]))
		"drive":
			if data.size()<2 or not data[0] is int or data[0] not in [0,1,2]: return false
			if not data[1] is int or data[1]<0 or data[1]>d*24: return false
			return data.size()==2 or (data[2]!="" and data[2]==filename(data[2],"drive",d))
		"farm":
			if data.size() not in [1,2] or data[0] not in ["water","pick","soup","berry","both","photo"]: return false
			return data.size()==1 or (data[1]!="" and data[1]==filename(data[1],"garden",d))
		"pet":
			if data.size()<3 or data[0] not in ["cat","dog"] or not data[1] is String or data[1].length() not in [2,3]: return false
			if data[2] not in ["adopt","eat","pet","play","sleep","photo"]: return false
			return data.size()==3 or (data[3]!="" and data[3]==filename(data[3],"kitten" if data[0]=="cat" else "puppy",d))
		"free_day": return data.size()==1 and data[0] in ["park","shop","trip","delivery","garden","early"]
		"nest": return data.size()==2 and data[0] in ["","tv","window"] and (data[1]=="" or data[1] in Toys.TOYS)
		"bento": return data.size()==2 and data[0] in Box.MENU and data[1] is bool
		"rain": return data in [["home"],["borrowed"]]
		"soup": return data.size()==2 and data[0] in [0,1] and data[1] in [2,3]
		"care": return data.size()==3 and data[0] is bool and data[1] is bool and data[2] is bool
		"film": return data.size()==3 and data[0] in [0,1] and data[1] in ["","give","take","both"] and data[2] in ["","us","story"]
		"gift": return data.size()==3 and data[0] in Toys.TOYS and data[1] in ["布布","一二"] and data[2] in ["布布","一二"]
		"cafe": return data.size()==3 and data[0] in Menu.ITEMS.cafe and data[1] is bool and data[2]==filename(data[2],"cafe",d)
		"mall","river": return data.size()==1 and data[0]!="" and data[0]==filename(data[0],kind,d)
		_: return kind in ["bridge","breakfast","dinner","hug","bed"] and data.is_empty()

# Ignore corrupt optional entries instead of rejecting the player's existing day.
static func clean(l) -> Dictionary:
	var j := {"days":{},"marks":{},"plans":{},"links":{}}
	var old = l.souvenirs.get("journal")
	if old is Dictionary and old.get("days") is Dictionary:
		for d in old.days:
			if not good_date(d,l) or not old.days[d] is Dictionary: continue
			var page := {}
			for kind in ORDER:
				var data = old.days[d].get(kind)
				if valid(kind,data,d): page[kind] = data
			if page.is_empty(): continue
			j.days[d] = page
			if not old.get("marks") is Dictionary: continue
			var marks = old.marks.get(d)
			if not marks is Dictionary: continue
			for kind in page:
				if marks.get(kind) in ["heart","star"]:
					if not j.marks.has(d): j.marks[d] = {}
					j.marks[d][kind] = marks[kind]
		Stars.restore(j,old.get("links"))
		if old.get("plans") is Dictionary:
			for week in old.plans:
				var p = old.plans[week]
				if not good_date(week,l) or monday(week)!=week or not p is Dictionary: continue
				if p.get("goal") not in WISH or not good_date(p.get("made"),l) or monday(p.made)!=week: continue
				if not p.get("done") is int or (p.done!=0 and (p.done<=p.made or not j.days.get(p.done,{}).has(p.goal))): continue
				j.plans[week] = {"goal":p.goal,"made":p.made,"done":p.done}
	l.souvenirs.journal = j
	return j

static func book(l) -> Dictionary:
	var j = l.souvenirs.get("journal")
	if j is Dictionary and j.get("days") is Dictionary and j.get("marks") is Dictionary and j.get("plans") is Dictionary and j.get("links") is Dictionary: return j
	return clean(l)

static func note(l,d,kind:String,data:=[]) -> void:
	if not good_date(d,l) or not valid(kind,data,d): return
	var j := book(l)
	if not j.days.has(d): j.days[d] = {}
	# Keep the first completed activity even if the pair does more that day.
	if kind in ["free_day","pet"] and valid(kind,j.days[d].get(kind),d):
		if kind=="pet" and data.size()==4:
			var entry:Array = j.days[d].pet
			if entry[0]==data[0] and entry[1]==data[1]: j.days[d].pet = entry.slice(0,3)+[data[3]]
		return
	j.days[d][kind] = data.duplicate()

# Import the dated receipts both on old saves and before a new week replaces
# any "last" field. Reopening the book cannot generate duplicate pages.
static func collect(l) -> Dictionary:
	var j := clean(l)
	var s:Dictionary = l.souvenirs
	for key in ["last_bento","last_rain","last_soup","last_care","last_screening","coffee_date","photo"]:
		var m = s.get(key)
		if not m is Dictionary or not good_date(m.get("day"),l): continue
		var d:int = m.day
		match key:
			"last_bento":
				if m.get("eaten")==true: note(l,d,"bento",[m.get("dish"),m.get("photo")==true])
			"last_rain": note(l,d,"rain",[m.get("umbrella")])
			"last_soup":
				if Basket.valid(m) and m.state=="shared": note(l,d,"soup",m.items)
			"last_care": note(l,d,"care",[m.get("heard"),m.get("water"),m.get("close")])
			"last_screening": note(l,d,"film",[m.get("film"),m.get("share"),m.get("answer")])
			"coffee_date":
				if m.get("bubu") in Menu.ITEMS.cafe: note(l,d,"cafe",[m.get("yier"),m.get("shared"),filename(m.get("photo"),"cafe",d)])
			"photo":
				if m.get("bubu")==true: note(l,d,"mall",[m.get("file")])
	if s.get("pair_owners") is Dictionary:
		for toy in Toys.TOYS:
			var g = s.pair_owners.get(toy)
			if g is Dictionary: note(l,g.get("day"),"gift",[toy,g.get("giver"),g.get("owner")])
	return j

static func level(j:Dictionary) -> int:
	for plan in j.plans.values():
		if plan.done>0: return 3
	return mini(j.marks.size(),2)

static func pending(j:Dictionary,day:int) -> Dictionary:
	for w in [monday(day),monday(day)-7]:
		var p:Dictionary = j.plans.get(w,{})
		if not p.is_empty() and p.done==0: return p
	return {}

static func complete(l,kind:String) -> bool:
	note(l,l.day,kind)
	var plan := pending(book(l),l.day)
	if plan.get("goal")!=kind or plan.made>=l.day: return false
	plan.done = l.day
	return true
