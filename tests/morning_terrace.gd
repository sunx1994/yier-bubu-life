extends "res://tests/morning_nest.gd"
## Disposable saves and an optional 18:20 lighting comparison (-- OUTPUT).
const DECK := Vector2(17.125,7.125)
const TREE := Vector2(18.625,6.875)
const DESK := Vector2(13.875,8.375)

func walkable() -> void:
	var c = trial()
	var start := take(c)
	check(not c.flat.expanded and not c.flat.can_stand(DECK),"original footprint on older saves")
	key(c,KEY_F6)
	check(c.flat.expanded and c.flat.grid==c.path.grid and take(c)==start,"switch before waking")
	for i in 16:
		c.life.shelf = bool(i&1)
		c.life.lamp = bool(i&2)
		c.life.plant = bool(i&4)
		c.life.souvenirs.nest = {"swap":bool(i&8)}
		c.flat.setup(c.life)
		var ok := true
		for p in c.Flat.SPOTS.values()+[DECK,TREE,DESK,c.Evening.COUCH,c.Evening.BEDSIDE,c.Breakfast.LEFT_CHAIR,c.Breakfast.THRESHOLD]:
			if not c.flat.can_stand(p) or not c.flat.plan(p,DECK) or c.flat.route[-1]!=DECK:
				ok = false
				print("blocked ",p)
		check(ok,"all original destinations connected, furniture "+str(i))
	for p in [Vector2(18,2),Vector2(19.25,6),Vector2(18,9.5),Vector2(16,5),Vector2(13.375,7.125),
			Vector2(15.125,7.125),Vector2(8,9),Vector2(1,9),Vector2(11.5,9.5),Vector2(20,7)]:
		check(not c.flat.can_stand(p),"solid "+str(p))
	for p in [Vector2(16,4.375),Vector2(16,7.75),Vector2(8,7.75),DESK,DECK]:
		check(c.flat.can_stand(p) and c.flat.click_floor(c.flat.camera*c.flat.screen(p)).is_equal_approx(p),"click projects onto floor "+str(p))
	c.flat.clear()
	key(c,KEY_F6)
	check(not c.flat.expanded and not c.flat.can_stand(DECK) and c.flat.can_stand(DESK)==false,"old bounds restored")
	c.life.souvenirs.terrace = "true"
	c.flat.setup(c.life)
	check(not c.flat.expanded,"invalid layout flag ignored")
	c.free()

func original_morning() -> void:
	var old = trial()
	var c = trial()
	key(c,KEY_F6)
	c.request("wake_pair")
	key(c,KEY_F6)
	check(c.flat.expanded and c.timer>0,"cannot switch during wake")
	tick(c,600)
	act(old,"wake_pair")
	check(take(c)==take(old) and c.room_pos==old.room_pos and c.bubu==old.bubu,"unchanged wake")
	key(c,KEY_F2)
	key(c,KEY_F6)
	check(not c.flat.expanded,"return to old room")
	key(c,KEY_F3)
	check(c.flat.expanded,"morning checkpoint restores room")
	for id in ["wash","breakfast","share_meal","out","leave_pair"]:
		act(c,id)
		act(old,id)
		check(take(c)==take(old) and c.phase==old.phase and c.breakfast.needs==old.breakfast.needs,"original rules "+id)
	check(c.life.place=="street" and c.breakfast.accompanied,"go out together")
	old.free()
	c.free()

func delivery() -> void:
	var c = sunday()
	c.life.souvenirs = {"薄荷猫":true}
	act(c,"nest_open")
	key(c,KEY_F6)
	check(not c.flat.expanded and c.draft!=null,"Q retains input")
	choose_all(c)
	for id in ["move","toys","toy_薄荷猫","set_shelf","review","yes","back"]: c.request("nest_"+id)
	var purchases:Dictionary = c.life.souvenirs.nest.duplicate(true)
	var old := take(c)
	key(c,KEY_F6)
	check(c.flat.expanded and old==take(c) and c.nest.swap and c.nest.toys.shelf=="薄荷猫","all purchases preserved")
	c.target_floor(DECK)
	key(c,KEY_F6)
	tick(c,390)
	check(c.flat.expanded and c.room_pos==DECK,"walk through the upper opening")
	key(c,KEY_TAB)
	check(c.around(c.path,c.bubu,TREE,c.room_pos),"second bear route")
	tick(c,400)
	key(c,KEY_F7)
	tick(c,80)
	check(c.bubu==TREE and c.flat.close and c.flat.click_floor(c.flat.camera*c.flat.screen(TREE)).is_equal_approx(TREE),"follow both bears")
	c = cold(c)
	check(c.flat.expanded and c.room_pos==DECK and c.bubu==TREE and c.lead_bubu and not c.flat.close,"reload outside the original bounds")
	key(c,KEY_F6)
	check(not c.flat.expanded and c.flat.can_stand(c.room_pos) and c.flat.can_stand(c.bubu) and c.room_pos.distance_to(c.bubu)>=c.CLEARANCE,"two legal landings")
	key(c,KEY_F3)
	check(c.flat.expanded and c.bubu==TREE and c.room_pos==DECK,"reopen expanded home")
	c.ask()
	c.meet()
	tick(c,340)
	check(c.available() and c.near() and take(c)==old,"hug on the deck")
	act(c,"night_sofa")
	tick(c,260)
	check(c.life.flags.has("relax") and c.life.minutes==old[2]+20,"return to sofa")
	act(c,"night_bed")
	check(c.phase==c.Phase.BEDSIDE,"reach bed")
	act(c,"night_tuck")
	check(c.life.place=="report","under the quilt")
	act(c,"next")
	c = cold(c)
	act(c,"wake_pair")
	act(c,"wash")
	check(c.life.day==8 and c.life.minutes==470 and c.flat.expanded and c.life.flags.has("wash") and c.life.souvenirs.nest==purchases,"furniture, clock, wash and layout carry over")
	c.free()

func workweek() -> void:
	var c = trial()
	key(c,KEY_F6)
	var week = preload("res://tests/diary_week.gd")
	check(week.weekdays(c),"expanded home through five workdays")
	check(c.flat.expanded and c.life.day==6 and c.life.place=="bed","kept expanded layout until Saturday")
	c.free()

func run() -> void:
	walkable()
	original_morning()
	delivery()
	if DisplayServer.get_name()=="headless": workweek()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	if DisplayServer.get_name()!="headless" and not OS.get_cmdline_user_args().is_empty():
		var c = sunday()
		for label in ["old_night","night"]:
			if label=="night": key(c,KEY_F6)
			c.queue_redraw()
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(label+".png"))==OK,label)
		c.free()
	print("TERRACE ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
