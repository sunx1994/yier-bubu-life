extends "res://tests/morning_day_edges.gd"

func run() -> void:
	var c = trial()
	var album = c.memories
	var file := "swing-2026-12-29T12-20-10-128-d6-m470.png"
	check(album._valid(file) and not album._valid("../"+file) and not album._valid("other-123.png"),"only managed photos")
	check(preload("res://scripts/morning/nest/catalogue.gd").location(file)=="公园秋千   ·   第 6 天","double frame label")
	for id in ["sat_start","wash","out","leave_pair"]: act(c,id)
	check(c.can_swing(),"park for two")
	var snapshot:Dictionary = c.slot.snapshot(c)
	key(c,KEY_G)
	tick(c,5)
	var s = c.swing
	check(s!=null and c.life.panel=="swing","opened from the street")
	if s:
		check(s.grove.weather==0 and s.grove.petals.instance_count>0,"spring Saturday petals")
		check(s.actors.size()==2 and s.grove.seat.get_parent()==s.grove.hinge,"shared bench")
		key(c,KEY_H)
		key(c,KEY_E)
		var peak := 0.
		var smallest := 0.
		var grip_error := 0.
		var span_error := 0.
		for i in 326:
			if i%37==8: c.request("swing_push")
			tick(c,1)
			peak = maxf(peak,s.angle)
			smallest = minf(smallest,s.angle)
			span_error = maxf(span_error,absf(s.grove.seat.global_position.distance_to(s.grove.hinge.global_position)-s.grove.LENGTH))
			if i>55:
				var a:Vector3 = s.actors[0].bear.anchor("GripL").origin
				var b:Vector3 = s.actors[1].bear.anchor("GripR").origin
				grip_error = maxf(grip_error,a.distance_to(b))
		print("angles ",smallest,"..",peak," palm span ",grip_error)
		check(peak>.15 and smallest<-.15 and maxf(peak,-smallest)<s.LIMIT+.01,"bounded arc")
		check(span_error<.0001,"rope length fixed")
		check(grip_error<.20,"hands stay together")
		key(c,KEY_S)
		tick(c,180)
		check(absf(s.angle)+absf(s.velocity)<.01,"brake settled")
		key(c,KEY_V)
		key(c,KEY_TAB)
		key(c,KEY_F3)
		check(not s.wide and c.life.panel=="swing","no game input bleed")
		key(c,KEY_ESCAPE)
		check(not c.swing and c.life.panel=="" and c.slot.snapshot(c)==snapshot,"unchanged on exit")
		c.request("swing_open")
		key(c,KEY_K)
		check(c.can_swing() and not c.swing,"immediate return")
		c.life.day = 7
		key(c,KEY_G)
		check(c.swing!=null and c.swing.grove.weather==0,"spring Sunday stays in spring")
		key(c,KEY_K)
		c.life.day = 23
		key(c,KEY_G)
		check(c.swing!=null and c.swing.grove.weather==2 and c.swing.grove.petals.instance_count>100,"Tuesday shower in winter")
		key(c,KEY_K)
		c.life.day = 28
		key(c,KEY_G)
		check(c.swing!=null and c.swing.grove.weather==3,"winter Sunday snow")
		key(c,KEY_K)
	c.free()
	print("PARK ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
