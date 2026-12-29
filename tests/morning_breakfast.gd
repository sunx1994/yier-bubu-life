extends "res://tests/morning.gd"
## godot --headless --path . --script tests/morning_breakfast.gd

func act(c, id: String) -> void:
	c.request(id)
	tick(c,600)

func washed_pair():
	var c = load("res://morning.tscn").instantiate()
	c.testing = true
	root.add_child(c)
	c.set_process(false)
	act(c,"wake_pair")
	check(c.life.place=="home" and c.phase==c.Phase.FREE and not c.lead_bubu,"wake together")
	act(c,"wash")
	check(c.life.flags.has("wash") and c.life.minutes==470,"original wake and wash costs")
	return c

func get_egg(c) -> void:
	key(c,KEY_TAB)
	var waiting: Vector2 = c.room_pos
	var valid: bool = c.lead_bubu
	var before: Vector2 = c.bubu
	c.request("fridge")
	for i in 600:
		tick(c,1)
		if before.distance_to(c.bubu)>.07 or not c.flat.can_stand(c.bubu): valid=false
		before = c.bubu
		if c.flat.door_open: break
	check(valid and c.room_pos==waiting and c.bubu.distance_to(c.Flat.SPOTS.fridge)<.15,"Bubu walks to fridge")
	check(c.flat.door_open and not c.life.flags.has("ingredient"),"open before taking egg")
	act(c,"fridge")
	check(c.life.flags.get("ingredient")=="bubu","Bubu holds egg")

func cancel_handoff(c) -> void:
	var held := take(c)
	c.offer_egg()
	check(c.phase!=c.Phase.FREE,"offer asks first")
	act(c,"decline_egg")
	check(c.phase==c.Phase.FREE and c.lead_bubu and take(c)==held,"decline keeps egg")
	c.offer_egg()
	c.request("accept_egg")
	tick(c,20)
	var waiting := [c.bubu,c.room_pos]
	check(c.phase!=c.Phase.FREE and take(c)==held,"no remote handoff")
	c.request("pause")
	tick(c,240)
	check(c.paused and waiting==[c.bubu,c.room_pos] and take(c)==held,"pause during approach")
	key(c,KEY_ESCAPE)
	tick(c,10)
	check(not c.paused and waiting!=[c.bubu,c.room_pos],"resume approach")
	key(c,KEY_ESCAPE)
	waiting = [c.bubu,c.room_pos]
	tick(c,360)
	check(c.phase==c.Phase.FREE and waiting==[c.bubu,c.room_pos] and take(c)==held,"cancel both paths")

func handoff(c, brown: bool) -> void:
	if not brown: key(c,KEY_TAB)
	check(c.lead_bubu==brown and c.life.flags.get("ingredient")=="bubu","switch preserves ownership")
	c.offer_egg()
	act(c,"accept_egg")
	check(c.phase==c.Phase.FREE and not c.lead_bubu and c.life.flags.get("ingredient")=="hand",
		"Yier receives egg, Bubu initiated="+str(brown))

func share(c) -> void:
	act(c,"prep")
	check(c.life.flags.get("ingredient")=="board","egg on board")
	act(c,"stove")
	check(c.life.flags.get("ingredient")=="plate","meal cooked")
	var minutes: int = c.life.minutes
	var yier = c.life.needs[0]
	var bubu = c.breakfast.needs[0]
	act(c,"breakfast")
	check(c.phase!=c.Phase.FREE and c.life.minutes==minutes,"wait for meal choice")
	c.request("share_meal")
	tick(c,10)
	check(not c.life.flags.has("breakfast") and c.life.flags.get("ingredient")=="plate","wait for Bubu")
	tick(c,590)
	check(c.phase==c.Phase.FREE and c.life.flags.get("breakfast",false) and not c.life.flags.has("ingredient"),"shared meal")
	check(c.life.needs[0]>yier and c.breakfast.needs[0]>bubu and c.life.minutes==minutes+20,"feed both once")
	var fed := take(c)
	var other = c.breakfast.needs.duplicate()
	act(c,"breakfast")
	act(c,"share_meal")
	check(take(c)==fed and c.breakfast.needs==other,"no second helping")

func leave(c, together: bool) -> void:
	var minutes: int = c.life.minutes
	var fed: bool = c.life.flags.has("breakfast")
	act(c,"out")
	check(c.life.place=="home" and c.room_pos.distance_to(c.Flat.DOOR)<.15 and c.phase!=c.Phase.FREE,"ask at door")
	act(c,"leave_pair" if together else "leave_alone")
	check(c.life.place=="street" and c.breakfast.accompanied==together,"leave together="+str(together))
	check(c.life.minutes==minutes and c.life.flags.has("breakfast")==fed,"exit does not settle breakfast")
	c.free()

func checkpoint_and_return(c) -> void:
	var before := take(c)
	var spots := [c.bubu,c.room_pos]
	key(c,KEY_F2)
	handoff(c,true)
	key(c,KEY_F3)
	check(take(c)==before and c.lead_bubu and [c.bubu,c.room_pos]==spots,"resume with egg in Bubu's hand")
	handoff(c,true)
	key(c,KEY_F2)
	c.offer_egg()
	c.request("accept_egg")
	for i in 360:
		tick(c,1)
		if c.phase==c.Phase.PASS: break
	key(c,KEY_F3)
	key(c,KEY_TAB)
	check(c.phase==c.Phase.PASS and not c.lead_bubu and c.Flat.ingredient(c.life)=="hand","transaction locked until contact")
	tick(c,150)
	check(c.lead_bubu and c.Flat.ingredient(c.life)=="bubu","reverse handoff")
	act(c,"fridge")
	check(c.Flat.ingredient(c.life)=="fridge","one returned egg")
	key(c,KEY_F3)
	check(c.Flat.ingredient(c.life)=="hand" and not c.lead_bubu,"restore receiver")
	share(c)
	key(c,KEY_F3)
	check(c.Flat.ingredient(c.life)=="hand" and not c.life.flags.has("breakfast") and c.life.minutes==470 and c.breakfast.needs[0]==42,"restore both bears before meal")
	c.free()

func clearance(c) -> void:
	c.bubu = Vector2(6,2.5)
	c.room_pos = Vector2(7,2.5)
	for i in 20: c.walk_room(1./60.,Vector2.LEFT)
	check(c.room_pos.distance_to(c.bubu)>=c.CLEARANCE,"manual stop at partner")
	var goal := Vector2(4.5,2.5)
	check(c.target_floor(goal) and c.flat.can_stand(c.bubu),"route around partner does not change floor")
	var gap := 10.
	for i in 480:
		tick(c,1)
		gap = minf(gap,c.room_pos.distance_to(c.bubu))
		if c.room_dest.x<0: break
	check(gap>=c.CLEARANCE and c.room_pos.distance_to(goal)<.05,"walk around partner")
	c.room_pos = c.Flat.SPOTS.fridge
	key(c,KEY_TAB)
	act(c,"fridge")
	check(c.phase==c.Phase.FREE and c.bubu!=c.room_pos and not c.flat.door_open,"occupied fridge stays locked")
	c.free()

func run() -> void:
	var c = washed_pair()
	get_egg(c)
	act(c,"fridge")
	check(not c.life.flags.has("ingredient") and not c.flat.door_open,"return egg")
	act(c,"fridge")
	act(c,"fridge")
	cancel_handoff(c)
	handoff(c,false)
	share(c)
	leave(c,true)
	c = washed_pair()
	get_egg(c)
	checkpoint_and_return(c)
	clearance(washed_pair())
	c = washed_pair()
	var bubu = c.breakfast.needs[0]
	act(c,"breakfast")
	act(c,"eat_alone")
	check(c.life.flags.get("breakfast",false) and c.life.minutes==490 and c.breakfast.needs[0]==bubu,"solo breakfast")
	c.free()
	c = washed_pair()
	leave(c,false)
	print("MORNING BREAKFAST ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
