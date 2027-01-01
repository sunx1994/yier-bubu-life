extends RefCounted
## The first manual file stays at its original path. Never use a classic save.
const LOCATIONS := {"bed":"卧室","home":"家里","night":"家里","office":"办公室","street":"街上","report":"今日小结"}
var base := ""
var current := 1
var selected := 1
var rows := []
var last := {}
var saved := ""
var failed := false
var cooldown := 0.0

func filename(index:int) -> String:
	return base if index==1 else base+".%d"%index

static func describe(data:Dictionary) -> String:
	var game:Dictionary = data.game
	var place:String = "星松营地" if data.has("camp") else "听海旅店" if data.has("hotel") else LOCATIONS.get(game.place,"")
	if game.flags.get("solo_focus",false): place = "布布在家"
	return "第 %d 天    %02d:%02d    %s    %d 币" % [game.day,int(game.minutes/60),game.minutes%60,place,game.coins]

func inspect_slot(c,index:int,manual_only:=false) -> Dictionary:
	var best := {"file":"","stamp":-1,"occupied":false,"label":"空存档","kind":""}
	for suffix in ([""] if manual_only else ["",".auto"]):
		var primary := filename(index)+str(suffix)
		for file in [primary,primary+".bak"]:
			if not FileAccess.file_exists(file): continue
			best.occupied = true
			var state:Dictionary = c.slot.read_file(c,file)
			if state.is_empty(): continue
			var stamp:int = state.data.get("stamp",FileAccess.get_modified_time(file)*1000000)
			if stamp>best.stamp:
				best.stamp = stamp
				best.file = file
				best.kind = "手动" if suffix=="" else "自动"
				if file!=primary: best.kind += "备份"
				best.label = describe(state.data)
			break
	if best.occupied and best.file=="": best.label = "存档损坏，无法读取"
	return best

func refresh(c,latest:=false) -> bool:
	rows.clear()
	var present := false
	var newest := -2
	selected = current
	for index in range(1,4):
		var row := inspect_slot(c,index)
		rows.append(row)
		if row.occupied: present = true
		if latest and row.stamp>newest:
			newest = row.stamp
			selected = index
	return present

# Ignore the hotel animation clock for change detection. The game clock
# and room changes are still saved, together with the exact animation time.
func comparable(record:Dictionary) -> Dictionary:
	if record.has("hotel"): record.hotel.erase("elapsed")
	return record

func remember(c,kind:String) -> void:
	last = comparable(c.slot.snapshot(c))
	saved = kind+"  ·  "+describe(last)
	failed = false

func autosave(c) -> void:
	if not c.slot.allowed(c,false,true): return
	var record:Dictionary = c.slot.snapshot(c)
	if comparable(record.duplicate(true) if record.has("hotel") else record)==last: return
	if c.slot.persist(c,c.slot.path+".auto",record):
		remember(c,"自动保存")
		if record.has("hotel"): cooldown = 3.
	else:
		if not failed: c.message("自动保存失败，已保留上次进度。")
		failed = true
		cooldown = 5.
