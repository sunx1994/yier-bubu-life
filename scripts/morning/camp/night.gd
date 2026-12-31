extends RefCounted
## The car and wallets stay with the live pair. Only settled camp scenes are serializable.
const Journal = preload("res://scripts/morning/diary/journal.gd")
const SAFE := ["pitch","peg","grill","fire","wish","stars","dawn"]
const LENGTH := 82.
const MORNING := 360
var phase := "pitch"
var elapsed := 0.
var day := 0
var corn := true
var wish := -1
var picture := ""
var flipped := false
var score := 0

func show(next:String) -> void:
	phase = next
	elapsed = 0.

func stable() -> bool:
	return phase in SAFE and elapsed>= (.85 if phase!="dawn" else 6.)

func checkpoint(t) -> Dictionary:
	return {"day":day,"step":phase,"corn":corn,"wish":wish,"driver":t.brown,"score":score,"photo":picture}

static func valid(data,l,s) -> bool:
	if not data is Dictionary or not data.get("day") is int or data.get("step") not in SAFE: return false
	if not data.get("corn") is bool or not data.get("driver") is bool: return false
	if not data.get("wish") is int or not data.get("score") is int or data.score not in [0,1,2]: return false
	var dawn:bool = data.step=="dawn"
	if data.day<1 or data.day+int(dawn)!=l.day or l.place!="street" or l.work!=0: return false
	if s.active or s.brown or s.order!="none" or s.meet!="none": return false
	if not dawn and (not l.weekend() or l.flags.get("bubu_date")!=true): return false
	if dawn and l.minutes!=MORNING: return false
	if data.step in ["pitch","peg"] and (l.minutes<990 or l.minutes>1155): return false
	if data.step=="grill" and (l.minutes<1080 or l.minutes>1170): return false
	if data.step in ["fire","wish","stars"] and l.minutes not in range(1185,1191): return false
	if data.step in ["pitch","peg","grill"] and data.score!=0: return false
	if data.step not in ["stars","dawn"] and data.get("photo")!="": return false
	if data.wish not in ([0,1] if data.step in ["stars","dawn"] else [-1]): return false
	return data.get("photo")=="" or (data.get("photo") is String and data.photo!="" and Journal.filename(data.photo,"camp",l.day)==data.photo)

func restore(data:Dictionary) -> void:
	day = data.day
	phase = data.step
	elapsed = 8.
	corn = data.corn
	wish = data.wish
	score = data.score
	picture = data.photo

func remember(l) -> void:
	if phase not in ["stars","dawn"]: return
	var row := [wish if phase=="stars" else 2,corn]
	if picture!="": row.append(picture)
	Journal.note(l,l.day,"camp",row)

func arrive(l) -> void:
	day = l.day
	l.change(0,maxi(15,990-l.minutes),[0,0,0,0,0])
	show("pitch")

func finish_day(c) -> void:
	var l = c.life
	if l.day!=day or phase!="sleep": return
	var leader:bool = c.bubu_first()
	var street:Vector2 = l.position
	c.evening.shared_bed = true
	l.place = "night"
	c.commit("sleep")
	c.commit("next")
	c.evening.shared_bed = false
	if l.weekend():
		l.flags.bubu_date = true
		l.flags.bubu_first = leader
	l.minutes = MORNING
	l.place = "street"
	l.position = street
	l.panel = "motor"
	c.sync_camera()
	picture = ""
	show("dawn")
	remember(l)

func heat() -> float:
	return .5-.5*cos(elapsed*2.55)

func tick(c,dt:float) -> void:
	elapsed += dt
	match phase:
		"lift":
			if elapsed>=2.6: show("peg")
		"lights":
			if elapsed>=2.4:
				c.life.change(0,maxi(15,1080-c.life.minutes),[0,0,0,3,3])
				show("grill")
		"share":
			if elapsed>=3.8:
				c.life.change(0,maxi(20,1185-c.life.minutes),[24+score*3,0,0,5,5])
				c.breakfast.needs[0] = mini(100,c.breakfast.needs[0]+24+score*3)
				show("fire")
		"sleep":
			if elapsed>=6.5: finish_day(c)

func command(c,t,id:String) -> void:
	if phase=="cook" and id=="go" and elapsed>.48:
		if absf(heat()-.67)<.17: score+=1
		if flipped: show("share")
		else:
			flipped = true
			elapsed = 0.
			t.say("布布：我来转竹签，再烤另一面。",1.6)
		return
	if not stable(): return
	if phase=="grill" and id in ["one","two"]:
		corn = id=="one"
		return
	if phase=="wish" and id in ["one","two"]:
		wish = int(id=="two")
		show("stars")
		remember(c.life)
		c.play_cue("bell")
		return
	if id!="go": return
	match phase:
		"pitch": show("lift")
		"peg": show("lights")
		"grill": show("cook")
		"fire": show("wish")
		"stars":
			c.life.change(0,maxi(15,1290-c.life.minutes),[0,0,0,0,0])
			show("sleep")
		"dawn":
			c.life.change(0,45,[0,0,0,0,0])
			t.enter("exit")
