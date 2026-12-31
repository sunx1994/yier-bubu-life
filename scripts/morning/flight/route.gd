extends RefCounted
## One paid round trip. Each leg advances the day only when the wheels stop.
const PRICE := 30
const LAST := 15*60+30
const MINUTES := 90
const SPAN := {"tag":3.2,"scan":5.65,"board":6.55,"belt":1.65,"takeoff":12.5,"land":12.,"exit":5.75,"return":5.3}
const NEXT := {"tag":"pass","scan":"gate","board":"seat","belt":"takeoff","takeoff":"cruise","land":"exit","exit":"island","return":"done"}
const BEFORE := ["hall","buy","check","tag","pass","scan","gate"]
const PHOTOS := ["gate","seat","cruise","island"]
var phase := "hall"
var age := 0.
var start:int
var stopover := 0
var paid := false
var inbound := false
var brown_window := false
var holding := false
var leaning := false
var window := false
var spotted := false
var waved := false
var stamp := 0.

func _init(l) -> void:
	start = l.minutes

func change(to:String) -> void:
	phase = to
	age = 0.
	stamp = 0.
	window = false
	spotted = false

func progress() -> float:
	return clampf(age/SPAN.get(phase,1.),0.,1.)

func clock_minutes() -> int:
	var at := start+(MINUTES+stopover if inbound else 0)
	match phase:
		"takeoff": return at+roundi(16.*progress())
		"cruise": return at+16+roundi(55.*minf(age/22.,1.))
		"land": return at+71+roundi(19.*progress())
		"exit": return at+MINUTES
		"island": return at+MINUTES+stopover
		"return": return at+roundi(MINUTES*progress())
	return at

func tick(delta:float,l) -> void:
	age += delta
	stamp = maxf(0.,stamp-delta)
	if age<SPAN.get(phase,INF): return
	if phase in ["land","return"]: l.change(0,MINUTES,[0,0,0,0,0])
	if phase=="exit" and inbound: change("done")
	else: change(NEXT[phase])

func command(action:String,l) -> void:
	if action=="back":
		if phase in BEFORE:
			if paid: l.coins += PRICE
			paid = false
			change("cancel")
		elif phase=="island":
			inbound = true
			change("return")
		elif phase=="cruise": change("land")
		return
	if action in ["a","b"] and phase in ["buy","check"]:
		brown_window = action=="b"
	if phase in ["seat","cruise"]:
		if window and action=="find": spotted = not spotted
		if action=="hand":
			holding = not holding
			leaning = false
		if action=="rest":
			leaning = not leaning
			holding = leaning
			window = false
			spotted = false
		if action=="view" and phase=="cruise":
			window = not window
			spotted = false
			leaning = false
	if phase=="island" and action=="hand": waved = not waved
	if action!="go" or age<.35: return
	match phase:
		"hall":
			if start<=LAST: change("buy")
		"buy":
			if paid or start>LAST or l.coins<PRICE: return
			paid = true
			l.coins -= PRICE
			change("check")
		"check": change("tag")
		"pass": change("scan")
		"gate": change("board")
		"seat": change("belt")
		"cruise": change("land")
		"island":
			inbound = true
			waved = false
			holding = false
			leaning = false
			change("board")
