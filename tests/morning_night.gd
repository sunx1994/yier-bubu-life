extends "res://tests/morning_memories.gd"
## Temporary morning save only. Compare the shared route against the solo clock.

func until(c,goal:String) -> bool:
	for i in 800:
		if c.animation==goal: return true
		if goal=="bedside" and c.phase==c.Phase.BEDSIDE: return true
		if goal=="hug" and c.phase==c.Phase.HUG: return true
		tick(c,1)
	check(false,"did not reach "+goal+" at "+str([c.life.place,c.room_pos,c.bubu,c.phase,c.animation,c.note]))
	return false

func rest(upgraded:bool) -> void:
	var c = evening()
	var solo_c = evening()
	for game in [c,solo_c]:
		game.life.sofa = upgraded
		game.life.lamp = true
		game.life.shelf = true
		game.life.plant = true
		game.flat.setup(game.life)
		game.breakfast.needs = [40,40,50,60,70]
	var before := take(c)
	check(c.flat.sofa_chip(c).x>672,"sofa invitation clear of doorway")
	if upgraded: key(c,KEY_TAB)
	c.request("night_sofa")
	tick(c,5)
	check(c.phase==c.Phase.WALK and not c.slot.allowed(c,false),"paired approach")
	key(c,KEY_ESCAPE)
	check(c.phase==c.Phase.FREE and take(c)==before,"cancel before sitting")
	c.request("night_sofa")
	if until(c,"relax"):
		check(c.evening.resting and c.pending=="relax","one held sofa action")
		key(c,KEY_TAB)
		key(c,KEY_P)
		key(c,KEY_F2)
		c.request("night_bed")
		tick(c,190)
		check(c.phone.page=="" and not c.lead_bubu and take(c)==before,"no early award")
		tick(c,300)
		act(solo_c,"relax")
		check(take(c)==take(solo_c) and c.life.minutes==before[2]+20,"same clock and original stats")
		check(c.breakfast.needs==[37,63 if upgraded else 55,50,60,78],"Bubu bonus once")
		check(solo_c.breakfast.needs==[40,40,50,60,70],"single rest unaffected")
		c.request("night_sofa")
		check(c.phase==c.Phase.FREE and not c.evening.resting,"shared rest cannot repeat")
		c.request("night_bed")
		until(c,"bedside")
		key(c,KEY_ESCAPE)
		check(c.phase==c.Phase.FREE and take(c)==take(solo_c),"cancel after hug")
	c.free()
	solo_c.free()

func bedtime() -> void:
	var c = evening()
	var d = evening()
	c.life.lease = true
	d.life.lease = true
	var before := take(c)
	key(c,KEY_TAB)
	c.request("night_bed")
	tick(c,4)
	key(c,KEY_ESCAPE)
	check(c.phase==c.Phase.FREE and take(c)==before,"cancel walking")
	c.request("night_bed")
	if not until(c,"hug"):
		c.free()
		d.free()
		return
	key(c,KEY_E)
	key(c,KEY_TAB)
	key(c,KEY_F2)
	check(c.phase==c.Phase.HUG and c.lead_bubu and not c.slot.exists(),"no accidental confirmation or save")
	until(c,"bedside")
	key(c,KEY_E)
	check(c.phase==c.Phase.BEDSIDE,"ignore key as hug ends")
	c.request("night_again")
	check(c.phase==c.Phase.HUG and c.evening.bedtime_hug,"one more hug")
	until(c,"bedside")
	key(c,KEY_ESCAPE)
	check(take(c)==before and c.phase==c.Phase.FREE and not c.evening.shared_bed,"free to stay up")
	c.request("night_bed")
	until(c,"bedside")
	tick(c,30)
	key(c,KEY_E)
	key(c,KEY_E)
	key(c,KEY_F3)
	c.request("night_tuck")
	tick(c,120)
	check(c.pending=="sleep" and c.evening.shared_bed and take(c)==before,"sleep held until covered")
	tick(c,260)
	act(d,"sleep")
	check(c.life.place=="report" and take(c)==take(d) and not d.evening.shared_bed,"same report")
	check(c.bubu==c.Evening.BEDSIDE and c.slot.write(c),"save report by the bed")
	c.free()
	c = trial()
	check(c.slot.read_into(c) and c.evening.shared_bed and take(c)==take(d),"cold report")
	for game in [c,d]: act(game,"next")
	check(c.life.place=="bed" and take(c)==take(d) and c.life.day==2,"new day once")
	check(c.life.coins==142 and c.shift.money==18,"rent once and separate wallets")
	check(c.slot.write(c),"save by pillow")
	c.free()
	c = trial()
	check(c.slot.read_into(c) and c.evening.shared_bed and c.bubu==c.Evening.BEDSIDE,"cold morning remembers both")
	for game in [c,d]: act(game,"snooze")
	check(c.evening.shared_bed and take(c)==take(d) and c.life.minutes==480,"snooze 30")
	for game in [c,d]: act(game,"wake_pair")
	check(take(c)==take(d) and c.life.minutes==485 and c.breakfast.active,"wake 5")
	check(not c.evening.shared_bed and c.room_pos==c.Flat.START and c.bubu==c.Evening.BEDSIDE and c.flat.can_stand(c.bubu),"both land beside bed")
	act(c,"wash")
	check(c.life.flags.has("wash"),"normal wash")
	key(c,KEY_TAB)
	check(c.lead_bubu,"switch after waking")
	act(c,"fridge")
	check(c.flat.door_open,"Bubu still reaches fridge")
	c.free()
	d.free()

func skip_and_wake() -> void:
	var c = evening()
	c.request("night_bed")
	until(c,"bedside")
	c.request("night_tuck")
	tick(c,45)
	key(c,KEY_ESCAPE)
	var remaining:float = c.timer
	tick(c,30)
	check(c.paused and c.timer==remaining,"pause holds the blanket and clock")
	key(c,KEY_ESCAPE)
	tick(c,340)
	check(c.life.place=="report","one report after resume")
	act(c,"next")
	act(c,"wake")
	check(not c.breakfast.active and not c.evening.shared_bed,"ordinary wake keeps original morning controls")
	check(c.bubu==c.Evening.BEDSIDE and c.life.minutes==455,"normal wake after shared bed")
	c.free()

func compatibility() -> void:
	var c = evening()
	var data: Dictionary = c.slot.snapshot(c)
	for value in [true,"yes",false]:
		data.shared_bed = value
		if typeof(value)==TYPE_BOOL and not value: data.erase("shared_bed")
		var f := FileAccess.open(path,FileAccess.WRITE)
		f.store_var(data)
		f.close()
		var old := take(c)
		var loaded:bool = c.slot.read_into(c)
		check(loaded==(not data.has("shared_bed")) and old==take(c) and not c.evening.shared_bed,"old or invalid bed flag")
	c.life.flags.ingredient = "hand"
	c.request("night_bed")
	check(c.phase==c.Phase.FREE and c.Flat.ingredient(c.life)=="hand","retain held egg")
	c.free()

func run() -> void:
	folder = OS.get_temp_dir().path_join("goodnight-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(2)
		return
	path = folder.path_join("checkpoint.bin")
	rest(false)
	rest(true)
	bedtime()
	skip_and_wake()
	compatibility()
	print("MORNING NIGHT ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
