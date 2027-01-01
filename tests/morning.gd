extends SceneTree
## Run without a window. Compare the same morning on the original and trial scenes.
var failures := 0
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(why)

func key(c, code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	c._input(e)

func tick(c, n: int) -> void:
	for i in n: c._process(1./60.)

func take(c) -> Array:
	return [c.life.place,c.life.day,c.life.minutes,c.life.coins,c.life.needs.duplicate(),
		c.life.flags.duplicate(true),c.life.work,c.life.phone.duplicate(true)]

func fresh(classic: bool):
	var c = load("res://main.tscn" if classic else "res://morning.tscn").instantiate()
	c.testing = true
	root.add_child(c)
	c.set_process(false)
	# Compare the two solo routes. The default E now wakes both in the pair scene.
	if classic: key(c,KEY_E)
	else: c.request("wake")
	key(c,KEY_TAB)
	tick(c,185)
	check(c.life.place=="home" and c.animation=="","wake")
	return c

func finish(c) -> Array:
	c.request("wash")
	tick(c,450)
	check(c.life.flags.has("wash"),"wash")
	var result := [take(c)]
	c.request("out")
	tick(c,260)
	if c.has_method("solo_switch"):
		check(c.phase==c.Phase.EXIT,"door offers both choices after solo wake")
		c.request("leave_alone")
		tick(c,260)
	check(c.life.place=="street","exit")
	result.append(take(c))
	c.free()
	return result

func run() -> void:
	var baseline := finish(fresh(true))
	check(finish(fresh(false))==baseline,"skip greeting, same morning")
	var c = fresh(false)
	var after_wake := take(c)
	check(not c.lead_bubu and c.flat.can_stand(c.bubu),"spawn and input lock")
	var start: Vector2 = c.room_pos
	c.request("wash")
	tick(c,10)
	var saved: Vector2 = c.room_pos
	key(c,KEY_TAB)
	tick(c,20)
	check(c.lead_bubu and c.room_pos==saved and c.room_action=="" and saved!=start,"cancel old route")
	var before: Vector2 = c.bubu
	c.walk_room(.1,Vector2.DOWN)
	check(c.bubu!=before and c.room_pos==saved,"independent walking")
	key(c,KEY_P)
	key(c,KEY_TAB)
	check(c.phone.page!="" and c.lead_bubu,"phone modal")
	key(c,KEY_P)
	key(c,KEY_ESCAPE)
	key(c,KEY_TAB)
	check(c.paused and c.lead_bubu,"pause modal")
	key(c,KEY_ESCAPE)
	c.ask()
	key(c,KEY_ESCAPE)
	check(c.phase==c.Phase.FREE and take(c)==after_wake,"cancel prompt")
	c.ask()
	key(c,KEY_E)
	key(c,KEY_E)
	check(c.phase==c.Phase.WALK,"double press does not cancel or restart")
	tick(c,20)
	key(c,KEY_ESCAPE)
	before = c.bubu
	tick(c,40)
	check(before==c.bubu and c.lead_bubu and c.phase==c.Phase.FREE,"cancel approach")
	check(take(c)==after_wake,"no reward or time cost")
	key(c,KEY_TAB)
	check(finish(c)==baseline,"cancel then wash and leave")
	for brown in [false,true]:
		c = fresh(false)
		if brown: key(c,KEY_TAB)
		c.ask()
		key(c,KEY_E)
		var valid := true
		for i in 300:
			if c.phase != c.Phase.WALK: break
			before = c.bubu
			saved = c.room_pos
			tick(c,1)
			if not c.flat.can_stand(c.bubu) or not c.flat.can_stand(c.room_pos): valid=false
			if before.distance_to(c.bubu)>.07 or saved.distance_to(c.room_pos)>.07: valid=false
		check(valid and c.phase==c.Phase.HUG,"continuous paths to hug, brown="+str(brown))
		key(c,KEY_TAB)
		key(c,KEY_E)
		key(c,KEY_ESCAPE)
		check(c.phase==c.Phase.HUG and c.lead_bubu==brown,"contact lock")
		tick(c,204)
		check(c.phase==c.Phase.FREE and c.lead_bubu==brown and take(c)==after_wake,"release")
		key(c,KEY_E)
		check(c.phase==c.Phase.ASK,"near E opens prompt")
		key(c,KEY_ESCAPE)
		if brown: key(c,KEY_TAB)
		check(finish(c)==baseline,"hug then wash and leave")
	c = fresh(false)
	c.room_pos = Vector2(4.75,5.0)
	c.bubu = Vector2(5.875,5.)
	check(not c.near(),"wall blocks E")
	c.life.flags.ingredient="hand"
	c.flat.door_open = true
	key(c,KEY_TAB)
	key(c,KEY_TAB)
	check(c.life.flags.ingredient=="hand" and c.flat.door_open,"inventory belongs to Yier")
	c.ask()
	check(c.phase==c.Phase.FREE and c.life.flags.ingredient=="hand","no hug with occupied paws")
	c.free()
	print("MORNING ",checks," checks, ",failures," failures. Original after exit ",baseline[1].slice(0,5))
	quit(1 if failures else 0)
