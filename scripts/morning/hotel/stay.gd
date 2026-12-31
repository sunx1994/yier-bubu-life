extends RefCounted
## Attached to one paid round trip. Booking and midnight are separate commits.
const RATE := [12,18]
const ROOM := ["301  海盐贝壳","502  晚霞星光"]
const CHECKPOINTS := ["room","sunset","night","dawn","morning"]
const BEDTIME := 21*60
const ARRIVAL := 17*60+45
const DUSK := 10.
const REST := 7.8
var mode := ""
var room := 0
var booked := 0
var minute := 0
var hold := false
var seaward := true
var elapsed := 0.

func show(c,to:String) -> void:
	mode = to
	elapsed = 0.
	c.buttons.clear()
	c.excursion.stamped = 0.
	c.express.speech = 0.
	c.play_cue("bell" if to in ["room","dawn"] else "tap")

func open(c) -> void:
	if booked or c.excursion.phase!="shore" or not c.excursion.paid: return
	minute = c.life.minutes
	c.excursion.go("hotel")
	show(c,"desk")

func stable() -> bool:
	return mode in CHECKPOINTS and elapsed>=.48

func advance_to(l,at:int) -> void:
	if l.minutes<at: l.change(0,at-l.minutes,[0,0,0,0,0])
	minute = l.minutes

func command(c,id:String) -> void:
	var l = c.life
	if mode in ["desk","preview"] and id in ["a","b"]:
		room = int(id=="b")
		c.play_cue("tap")
		return
	if id=="back":
		if mode=="desk":
			show(c,"")
			c.excursion.go("shore")
		elif mode=="preview": show(c,"desk")
		elif mode=="sunset":
			advance_to(l,BEDTIME)
			show(c,"night")
		return
	if mode in ["sunset","morning"] and id in ["hand","view"]:
		if id=="hand": hold = not hold
		else: seaward = not seaward
		c.play_cue("tap")
		return
	if id!="go" or elapsed<.36: return
	match mode:
		"desk": show(c,"preview")
		"preview":
			if booked or l.coins<RATE[room]:
				c.express.say("一二的钱不够，换一间看看吧。")
				c.play_cue("no")
				return
			booked = l.day
			l.change(RATE[room],0,[0,0,0,0,0])
			advance_to(l,ARRIVAL)
			show(c,"room")
		"room":
			seaward = true
			show(c,"sunset")
		"sunset":
			advance_to(l,BEDTIME)
			show(c,"night")
		"night": show(c,"sleep")
		"dawn":
			seaward = false
			hold = true
			show(c,"morning")
		"morning":
			show(c,"out")
			c.excursion.go("shore")
			c.excursion.pier = false
			c.excursion.wave = false

func tick(c,dt:float) -> void:
	elapsed += dt
	if mode=="sunset":
		advance_to(c.life,ARRIVAL+roundi(55.*minf(elapsed/DUSK,1.)))
	elif mode=="sleep" and elapsed>=REST:
		# Run the same diary, rent, work reset and needs updates as a night at home.
		var l = c.life
		var leader:bool = c.bubu_first()
		c.evening.shared_bed = true
		l.place = "night"
		c.commit("sleep")
		c.commit("next")
		c.evening.shared_bed = false
		if l.weekend():
			l.flags.bubu_date = true
			l.flags.bubu_first = leader
		else:
			# First train on Monday gets the bears home at their normal wake time.
			l.minutes = 390
		l.place = "street"
		l.position = c.City.GATES[c.TERMINAL]
		l.panel = "rail"
		c.sync_camera()
		minute = l.minutes
		if c.express.beach:
			c.express.beach.free()
			c.express.beach = null
		show(c,"dawn")

func snapshot(t) -> Dictionary:
	return {"mode":mode,"room":room,"booked":booked,"seaward":seaward,"hold":hold,
		"elapsed":minf(elapsed,60.),"start":t.start,"window":t.bubu_window}

static func valid(d,l,s) -> bool:
	if not d is Dictionary or not d.get("mode") is String or d.mode not in CHECKPOINTS: return false
	for k in ["room","booked","start"]:
		if not d.get(k) is int: return false
	for k in ["hold","seaward","window"]:
		if not d.get(k) is bool: return false
	if not d.get("elapsed") is float or not is_finite(d.elapsed) or d.elapsed<.48 or d.elapsed>60.: return false
	if d.room not in [0,1] or d.start<0 or d.start>990 or d.booked<1: return false
	# A weekday stay must have a dated pair leave receipt even after midnight.
	if d.booked%7 not in [0,6] and l.souvenirs.get("last_pair_leave")!=d.booked: return false
	if l.work!=0 or l.flags.has("partner") or not l.flags.get("bubu_first",false) is bool: return false
	if l.place!="street" or l.coins<0 or s.brown or s.active or s.order!="none" or s.meet!="none": return false
	var next:bool = d.mode in ["dawn","morning"]
	if l.day!=d.booked+int(next): return false
	if next and d.booked%7 not in [5,6]:
		return not l.weekend() and not l.flags.has("off") and l.minutes==390
	if not l.weekend() or not l.flags.has("off") or l.flags.get("bubu_date")!=true: return false
	match d.mode:
		"room": return l.minutes==ARRIVAL
		"sunset": return l.minutes==ARRIVAL+roundi(55.*minf(d.elapsed/DUSK,1.))
		"night": return l.minutes==BEDTIME
	return l.minutes==450

func restore(d:Dictionary,t,l) -> void:
	t.start = d.start
	t.paid = true
	t.bubu_window = d.window
	t.go("hotel")
	mode = d.mode
	room = d.room
	booked = d.booked
	minute = l.minutes
	elapsed = d.elapsed
	seaward = d.seaward
	hold = d.hold
