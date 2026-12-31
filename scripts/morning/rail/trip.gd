extends RefCounted
## The round trip stays in one session. Time changes only when a leg completes.
const FARE := 20
const MINUTES := 60
const LAST := 16*60+30
const RUN := 23.
const SPANS := {"check":3.4,"approach":4.65,"board":4.4,"travel":RUN,"exit":4.65,"return":4.6}
const NEXT := {"check":"approach","approach":"ready","board":"travel","travel":"arrive","exit":"shore","return":"done"}
var phase := "hall"
var elapsed := 0.
var start: int
var lead: int
var bubu_window := false
var hold := false
var resting := false
var snack := 0.
var wide := true
var pier := false
var wave := false
var stamped := 0.
var paid := false
var stay := preload("res://scripts/morning/hotel/stay.gd").new()
var counter := preload("res://scripts/morning/gifts/counter.gd").new()

func _init(c) -> void:
	start = c.life.minutes
	lead = int(c.bubu_first())

func go(to:String) -> void:
	elapsed = 0.
	phase = to

func seated() -> bool:
	return phase in ["travel","arrive"]

func progress() -> float:
	if phase=="travel": return clampf(elapsed/RUN,0.,1.)
	return 1. if phase in ["arrive","exit","shore","beach","hotel","gifts","return","done"] else 0.

func clock_minutes() -> int:
	if stay.booked:
		if phase=="return": return stay.minute+roundi(MINUTES*elapsed/SPANS["return"])
		return stay.minute+(MINUTES if phase=="done" else 0)
	var p := progress()
	if phase=="return": p += elapsed/SPANS["return"]
	if phase=="done": p = 2.
	return start+roundi(MINUTES*p)

func tick(dt:float,l) -> void:
	elapsed += dt
	stamped = maxf(stamped-dt,0.)
	snack = maxf(snack-dt,0.)
	if elapsed<SPANS.get(phase,INF): return
	if phase in ["exit","return"]: l.change(0,MINUTES,[0,0,0,0,0])
	go(NEXT[phase])

func command(action:String,l) -> void:
	if action=="back":
		match phase:
			"hall","review","gate","check","approach","ready":
				if paid: l.coins += FARE
				paid = false
				go("cancel")
			"travel": elapsed = maxf(elapsed,RUN-.65)
			"arrive": go("exit")
			"shore": go("return")
			"beach": go("shore")
		return
	if action=="go":
		match phase:
			"hall":
				if start<=LAST: go("review")
			"review":
				if l.coins<FARE or start>LAST: return
				l.coins -= FARE
				paid = true
				go("gate")
			"gate": go("check")
			"ready": go("board")
			"travel": elapsed = maxf(elapsed,RUN-.65)
			"arrive": go("exit")
			"shore": pier = not pier
		return
	if phase in ["review","hall"] and action in ["a","b"]: bubu_window = action=="b"
	if phase=="shore" and action=="hand": wave = not wave
	if phase=="shore" and action=="beach": go("beach")
	if not seated(): return
	match action:
		"view": wide = not wide
		"hand":
			hold = not hold
			resting = false
			snack = 0.
		"rest":
			resting = not resting
			hold = resting
			snack = 0.
		"eat":
			if snack<=0.:
				snack = 4.2
				hold = false
				resting = false
