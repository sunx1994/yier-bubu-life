extends "res://tests/morning_breakfast.gd"
## godot --headless --path . --script tests/morning_day.gd

func reach(c, id: String, done: Callable) -> bool:
	c.request(id)
	for i in 1000:
		tick(c,1)
		if done.call():
			check(true,id)
			return true
	check(false,"timeout %s at %s, work=%d order=%s meet=%s" % [
		id,c.life.place,c.life.work,c.shift.order,c.shift.meet])
	return false

func swap(c, brown: bool) -> bool:
	var minutes: int = c.life.minutes
	var shown: int = c.shift.now(c)
	key(c,KEY_TAB)
	check(c.shift.brown==brown,"switch to Bubu="+str(brown))
	check(c.life.minutes==minutes and c.shift.now(c)==shown,"Tab preserves both clock readings")
	return failures==0

func play_day(c) -> void:
	var l = c.life
	var yier: int = l.coins
	act(c,"out")
	check(c.phase==c.Phase.EXIT,"choose at door")
	if failures: return
	if not reach(c,"leave_pair",func(): return l.place=="street"): return
	check(c.breakfast.accompanied,"walk together")
	if not reach(c,"guide",func(): return l.place=="lobby"): return
	if not reach(c,"lift",func(): return l.place=="office"): return
	check(c.shift.active and not c.shift.brown and l.work==0,"Yier in original office")
	if failures: return

	var wallet: int = c.shift.money
	if not reach(c,"work",func(): return c.animation=="work" and c.duration-c.timer>=1.): return
	check(l.work==0 and c.pending=="work","first close-up still in progress")
	if not swap(c,true): return
	if not reach(c,"pair_order",func(): return c.shift.order=="pickup"): return
	if not reach(c,"pair_pick",func(): return c.shift.order=="deliver"): return
	check(c.shift.feet.distance_to(c.shift.CAFE)<4,"at cafe for pickup")
	check(c.shift.money==wallet and l.coins==yier,"no payment before drop-off")
	if not reach(c,"pair_drop",func(): return c.shift.order=="paid"): return
	check(c.shift.feet.distance_to(c.shift.GATE)<4,"at office for drop-off")
	var earned: int = c.shift.money
	check(earned==wallet+c.shift.JOB.fee and l.coins==yier,"delivery pays only Bubu")
	if not reach(c,"pair_meet",func(): return c.shift.meet=="booked"): return
	if not swap(c,false): return
	check(l.place=="office" and l.work==1,"first task finished once while away")
	if failures: return

	if not reach(c,"meeting",func(): return l.flags.has("meeting")): return
	if not reach(c,"lunch",func(): return l.flags.has("lunch")): return
	if not reach(c,"work",func(): return l.work==2): return
	if not reach(c,"director",func(): return l.panel=="boss"): return
	if not reach(c,"team",func(): return l.flags.has("team")): return
	check(l.coins==yier and not l.flags.has("paid"),"no early salary")
	if not reach(c,"work",func(): return l.work==3): return
	check(l.flags.get("paid")==100 and l.coins==yier+100,"original salary")
	act(c,"work")
	check(l.coins==yier+100 and c.shift.money==earned,"no repeat pay or shared balance")
	if failures: return

	if not reach(c,"leave",func(): return l.place=="street" and c.shift.meet=="met"): return
	if not reach(c,"guide",func(): return l.place=="night" and c.shift.meet=="home"): return
	if not reach(c,"sleep",func(): return l.place=="report"): return
	act(c,"next")
	check(l.day==2 and l.place=="bed" and l.minutes==450 and l.work==0,"new workday")
	check(c.shift.order=="none" and c.shift.meet=="none","clear yesterday's plans")
	check(l.coins==yier+100 and c.shift.money==earned,"keep both balances overnight")
	if failures: return
	act(c,"wake_pair")
	check(l.place=="home" and c.available() and l.minutes==455,"play the next morning")

func run() -> void:
	var c = washed_pair()
	if not failures: play_day(c)
	c.free()
	print("MORNING DAY ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
