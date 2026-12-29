extends "res://tests/morning_day.gd"
## Detached fixtures only, including the legacy 2D save and the damaged checkpoint.
var path := OS.get_temp_dir().path_join("twobears-%d.bin" % Time.get_ticks_usec())

func trial():
	var c = load("res://morning.tscn").instantiate()
	c.testing = true
	root.add_child(c)
	c.set_process(false)
	c.slot.path = path
	return c

func office():
	var c = trial()
	c.life.place = "office"
	c.life.minutes = 520
	c.life.flags.wash = true
	c.shift.active = true
	c.sync_camera()
	return c

func occupied() -> void:
	var c = washed_pair()
	c.room_pos = c.Flat.SPOTS.fridge
	key(c,KEY_TAB)
	check(c.suggested()=="to_yier","fridge recommends switching to make space")
	key(c,KEY_E)
	check(not c.lead_bubu and not c.flat.door_open and c.Flat.ingredient(c.life)=="fridge","E leaves egg and door unchanged")
	c.free()

func interruptions() -> void:
	var c = office()
	key(c,KEY_TAB)
	c.request("pair_order")
	c.request("pair_pick")
	tick(c,59)
	var origin:Vector2 = c.shift.feet
	var at:int = c.life.minutes
	key(c,KEY_P)
	key(c,KEY_TAB)
	tick(c,180)
	check(c.phone.page!="" and c.shift.brown and c.shift.feet==origin and c.life.minutes==at,"phone freezes both")
	key(c,KEY_P)
	key(c,KEY_ESCAPE)
	check(c.shift.target=="" and c.shift.order=="pickup","stop route keeps order")
	key(c,KEY_ESCAPE)
	tick(c,60)
	check(c.paused and c.life.minutes==at,"pause freezes both")
	key(c,KEY_ESCAPE)
	key(c,KEY_TAB)
	tick(c,90)
	check(c.life.work==0 and c.shift.feet==origin and c.life.minutes==at,"idle Yier does not auto work")
	c.request("pair_meet")
	c.request("pair_unbook")
	check(c.shift.meet=="cancelled","cancel appointment separately")
	key(c,KEY_TAB)
	c.request("pair_cancel")
	c.request("pair_drop")
	c.request("pair_order")
	check(c.shift.money==0 and c.shift.order=="cancelled" and c.life.coins==50,"cancel cannot pay or reissue")
	c.free()

func missed() -> void:
	var c = office()
	c.life.job = 1
	key(c,KEY_TAB)
	c.request("pair_meet")
	c.request("pair_order")
	c.life.minutes = 1051 # FIXTURE design shift ends at 16:00, grace ends at 17:30
	tick(c,2)
	check(c.shift.meet=="missed" and c.shift.order=="expired","deadline belongs to current department")
	c.request("pair_drop")
	check(c.shift.money==0,"expired order cannot pay")
	c.free()

func checkpoints() -> void:
	var c = office()
	var original:Dictionary = c.slot.snapshot(c).game
	var legacy = c.slot.decode_game(original)
	check(legacy!=null and legacy.day==c.life.day and legacy.coins==50 and legacy.flags==c.life.flags,"original Life fields alone remain readable")
	key(c,KEY_TAB)
	act(c,"pair_order")
	act(c,"pair_pick")
	c.request("pair_meet")
	c.breakfast.needs[1]=55
	var at: int = c.life.minutes
	var feet: Vector2 = c.shift.feet
	key(c,KEY_F2)
	check(c.slot.exists() and c.shift.order=="deliver","save while holding coffee")
	c.free()
	c = trial()
	key(c,KEY_F3)
	check(c.life.place=="office" and c.shift.brown and c.life.minutes==at and c.shift.feet==feet,"cold restore both locations, time and control")
	check(c.shift.meet=="booked" and c.shift.order=="deliver" and c.breakfast.needs[1]==55,"cold restore order and needs")
	act(c,"pair_drop")
	act(c,"pair_drop")
	check(c.shift.money==18 and c.life.coins==50,"delivery paid once")
	key(c,KEY_F2)
	key(c,KEY_F3)
	act(c,"pair_drop")
	act(c,"pair_order")
	check(c.shift.money==18 and c.shift.order=="paid" and c.life.coins==50,"paid order cannot be replayed after restore")
	var intact:Dictionary = c.slot.snapshot(c)
	for field in ["money","order_id","feet","accepted"]:
		var bad := intact.duplicate(true)
		bad.pair[field] = {"money":-5,"order_id":"ghost","feet":Vector2(66,7),"accepted":90}[field]
		var f := FileAccess.open(path,FileAccess.WRITE)
		f.store_var(bad)
		f.close()
		check(not c.slot.read_into(c) and c.slot.snapshot(c)==intact,"reject invalid "+field+" without mutating live run")
	c.free()

func reunion() -> void:
	var c = office()
	# FIXTURE a completed shift, Bubu is still at the cafe.
	c.life.work=3
	c.life.flags.paid=100
	c.life.minutes=1050
	c.shift.feet=c.shift.CAFE
	c.request("pair_meet")
	act(c,"leave")
	check(c.shift.meet=="booked" and not c.breakfast.accompanied,"must physically meet")
	key(c,KEY_TAB)
	act(c,"pair_wait")
	check(c.shift.meet=="met" and not c.shift.brown and c.breakfast.accompanied,"late arrival at gate")
	act(c,"guide")
	check(c.life.place=="night" and c.shift.meet=="home","late pair home")
	key(c,KEY_F2)
	var b = trial()
	key(b,KEY_F3)
	check(b.life.place=="night" and b.bubu==c.bubu and b.room_pos==c.room_pos,"both home placements restored")
	act(b,"sleep")
	act(b,"next")
	check(b.life.day==2 and not b.shift.active,"next day after cold restore")
	key(b,KEY_F2)
	var next_day = trial()
	key(next_day,KEY_F3)
	check(next_day.life.day==2 and next_day.life.place=="bed" and next_day.life.minutes==450,"day two checkpoint starts at wake-up")
	next_day.free()
	b.free()
	c.free()

func coworkers() -> void:
	var c = office()
	var l = c.life
	l.work = 1
	l.flags.seat = 0
	l.flags.meeting = true
	l.execute("topic")
	l.execute("invite")
	check(l.Colleagues.score(l,0)==27,"lunch with a colleague earns friendship in the pair edition")
	key(c,KEY_F2)
	var other = trial()
	key(other,KEY_F3)
	var restored = other.life
	check(restored.place=="office" and restored.Colleagues.score(restored,0)==27,"pair slot keeps coworker bonds")
	for i in 5: restored.new_day()
	restored.place = "home"
	restored.execute("out")
	check(0 in other.city.available(restored),"solo weekend can invite a colleague")
	restored.flags.bubu_date = true
	check(other.city.available(restored).is_empty(),"no second companion on Bubu's date")
	other.free()
	c.free()

func run() -> void:
	occupied()
	interruptions()
	missed()
	checkpoints()
	reunion()
	coworkers()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("MORNING DAY EDGES ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
