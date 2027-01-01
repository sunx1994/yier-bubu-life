extends RefCounted
const Rig = preload("res://scripts/morning/clawmachine/rig.gd")
const Chicks = preload("res://scripts/morning/hobbies/collection.gd")
const Diary = preload("res://scripts/morning/diary/journal.gd")
const BEARS := ["一二","布布"]
const BASE := {"count":[0,0,0],"given":[0,0,0],"day":0,"last":-1,"player":0,"gift":false,"photo":"","hang":-1}
var data:Dictionary
var rig := Rig.new()
var player := 0
var wish := -1
var target := -1
var paired := [false,false,false]
var side := false
var practice := false
var mode := "play"
var home := false
var keys := {}
var pointer := ""
var elapsed := 0.
var message := ""
var expires := 0.
var saved := true
var show := -1
var photo_ready := 0.

static func read(l) -> Dictionary:
	var d := BASE.duplicate(true)
	var raw = l.souvenirs.get("pendants")
	if not raw is Dictionary: return d
	for k in ["count","given"]:
		if raw.get(k) is Array and raw[k].size()==3:
			for i in 3:
				var value = raw[k][i]
				if value is int and value>=0 and value<=1000000: d[k][i]=value
	for i in 3: d.given[i]=mini(d.given[i],d.count[i])
	for k in ["last","hang"]:
		var value = raw.get(k)
		if value is int and value in [0,1,2] and d.count[value]>0: d[k]=value
	if d.last>=0 and raw.get("day") is int and raw.day>0 and raw.day<=l.day:
		d.day = raw.day
		d.player = int(raw.get("player")==1) if raw.get("player") is int else 0
		d.gift = raw.get("gift") is bool and raw.gift and d.given[d.last]>0
		d.photo = Diary.filename(raw.get("photo"),"claw",d.day)
	return d

func _init(c,at_home:=false) -> void:
	data = read(c.life)
	home = at_home
	player = int(c.bubu_first())
	var boxes := Chicks.read(c.life)
	wish = boxes.wish
	for i in 3: paired[i] = boxes.owned[i]>0 and data.count[i]>0
	target = wish
	show = data.hang if data.hang>=0 else data.last
	if home: mode = "shelf"
	elif data.day==c.life.day:
		show = data.last
		mode = "prize"
	elif data.count.min()>0: say("三款都集齐啦！这次想再抓哪只？")
	elif wish>=0: say("你喜欢的"+Chicks.NAMES[wish]+"就在里面，试试吧！")

func say(text:String) -> void:
	message = text
	expires = 2.7

func halt() -> void:
	keys.clear()
	pointer = ""

func direction() -> Vector2:
	var d := Vector2.ZERO
	for id in ["left","right","up","down"]:
		if pointer==id or id in keys:
			d += {"left":Vector2.LEFT,"right":Vector2.RIGHT,"up":Vector2.UP,"down":Vector2.DOWN}[id]
	return d.limit_length()

func advice() -> String:
	if not saved: return "自动存档失败，按 F 重试，或离开商场后手动保存。"
	if expires>0.: return message
	if mode=="shelf":
		if show<0: return "周末一起去松果商场二楼，抓第一只挂件吧。"
		var pair := "   ·   手办和挂件配成一对啦" if paired[show] else ""
		return Chicks.NAMES[show]+"   ·   已送出 %d 次"%data.given[show]+pair
	if mode=="prize":
		if data.gift: return "这只"+Chicks.NAMES[show]+"，以后就陪着"+BEARS[1-data.player]+"啦。"
		return "抓到了！要送给"+BEARS[1-data.player]+"吗？"
	if rig.phase=="won": return "练习成功！再试一局吧。"
	if rig.phase!="aim":
		return {"lower":"稳住，快碰到了！","close":"小爪子要合起来啦。","lift":"慢慢提起来……","carry":"快到出口啦！","release":"看，它要掉下来了！"}.get(rig.phase,"")
	var i := rig.nearest(target)
	var d := Rig.flat(rig.pos[i])-rig.axis()
	if d.length()<.105:
		return "就是这儿！"+("等它停稳。" if rig.speed.length()>.17 else "现在下爪！")
	var hint := ("往左一点" if d.x<0 else "往右一点") if absf(d.x)>absf(d.y) else ("往里推" if d.y<0 else "往外拉")
	return Chicks.NAMES[i]+"，"+hint+"。"

func store(c) -> void:
	var l = c.life
	l.souvenirs.pendants = data.duplicate(true)
	if not home:
		var entry := [data.last,data.player,int(data.gift)]
		if data.photo!="": entry.append(data.photo)
		Diary.note(l,l.day,"claw",entry)
	saved = c.pendant_checkpoint(home)

func won(c) -> void:
	halt()
	c.play_cue("done")
	if practice or data.day==c.life.day:
		say("练习成功！今天的挂件已经收好了。")
		return
	show = rig.received
	data.day = c.life.day
	data.last = show
	data.player = player
	data.gift = false
	data.photo = ""
	data.count[show] += 1
	data.hang = show
	store(c)
	mode = "prize"
	side = false
	photo_ready = .55
	say("直播里那只，真的抓到啦！" if show==wish else "抓到"+Chicks.NAMES[show]+"啦，回家挂起来吧！")

func cmd(c,id:String) -> void:
	if id=="back":
		c.leave_pendant()
		return
	if id=="retry" and not saved:
		store(c)
		return
	if id=="practice" and (mode=="prize" or (practice and rig.phase=="won")):
		rig = Rig.new()
		mode = "play"
		practice = true
		target = -1
		say("练习不限次数，不再领挂件。")
		return
	if mode=="shelf":
		if id in ["0","1","2"] and data.count[id.to_int()]>0: show = id.to_int()
		elif id=="pin" and show>=0:
			data.hang = -1 if data.hang==show else show
			store(c)
			say("已经挂到客厅的小架子上啦。" if data.hang>=0 else "收进挂件册啦。")
		return
	if mode=="prize":
		if id=="give" and not data.gift:
			data.gift = true
			data.given[show] += 1
			photo_ready = .6
			store(c)
			c.play_cue("pop")
			say(BEARS[1-data.player]+"收到了"+Chicks.NAMES[show]+"，谢谢你！")
		elif id=="photo" and photo_ready<=0 and c.pendant_view:
			if c.pendant_view.photo(c):
				data.photo = c.pendant_view.saved_basename
				photo_ready = 1.
				store(c)
				say("合影收进双熊相册和日记啦。")
				c.play_cue("stamp")
			else: say("合影没有保存成功，再试一次吧。")
		return
	if id=="view": side = not side
	if rig.phase!="aim": return
	if id in ["0","1","2"]:
		target = id.to_int()
		expires = 0.
	if id=="swap":
		player = 1-player
		halt()
		say("换"+BEARS[player]+"来，我帮你看距离。")
	if id=="drop":
		halt()
		expires = 0.
		rig.drop()
		c.play_cue("tap")

func tick(c,dt:float) -> void:
	elapsed += dt
	expires -= dt
	photo_ready = maxf(0.,photo_ready-dt)
	if mode!="play" or rig.phase=="won": return
	var previous := rig.phase
	var d := direction()
	if d!=Vector2.ZERO: expires = 0.
	rig.advance(dt,d)
	if rig.phase==previous: return
	if rig.phase=="won": won(c)
	elif rig.phase=="aim": say(rig.result)
	elif rig.phase=="close": c.play_cue("stamp")
