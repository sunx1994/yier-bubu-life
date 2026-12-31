extends "res://tests/morning_day_edges.gd"
const Book = preload("res://scripts/morning/neighbors/book.gd")

# All six possible answers should result in the matching prop and a single
# acknowledgement, including revisits while the shared errand is unfinished.
func return_visits() -> void:
	var c = trial()
	c.life.place = "street"
	c.life.position = Vector2(c.Life.HOME,334)
	for choice in 2:
		c.life.day = 1
		c.life.souvenirs.clear()
		var b := Book.new(c.life)
		for i in 3: b.save_visit(i,choice)
		c.life.day = 2
		key(c,KEY_U)
		tick(c,4)
		var s = c.neighbors
		if not s:
			check(false,"open on weekday")
			break
		for i in 3:
			c.request(s.STOPS[i])
			tick(c,6)
			check(s.token and s.token.get_child_count()>0 and Book.RECALL[i][choice] in s.line,"specific gift")
			key(c,KEY_E)
			check(Book.GIFTS[i][choice] in s.line and s.book.entry(i).days==2,"remember gift")
			c.request(s.STOPS[i])
			check(not s.token and not s.book.has_gift(i),"one response per day")
		key(c,KEY_K)
	c.free()

func run() -> void:
	return_visits()
	var c = trial()
	c.request("neighbors_open")
	check(not c.park_visit,"street only")
	for id in ["sat_start","wash","out","leave_pair"]: act(c,id)
	var old:Dictionary = c.slot.snapshot(c)
	c.paused = true
	key(c,KEY_U)
	check(not c.park_visit,"blocked by pause")
	c.paused = false
	c.phone.page = "home"
	c.request("neighbors_open")
	check(not c.park_visit,"blocked by phone")
	c.phone.page = ""
	c.has_route = true
	c.request("neighbors_open")
	check(not c.park_visit,"blocked on route")
	c.has_route = false
	key(c,KEY_U)
	tick(c,4)
	var s = c.neighbors
	check(s!=null and s.pair and s.people.size()==3,"morning market")
	if s:
		var p:Vector3 = s.people[1].position
		tick(c,100)
		check(s.people[1].position.distance_to(p)>.1,"postman walks his route")
		key(c,KEY_J)
		key(c,KEY_H)
		check(s.journal and s.book.step==0,"journal does not advance errands")
		key(c,KEY_J)
		key(c,KEY_4)
		check(s.selected==-1,"gathering requires invitation")
		key(c,KEY_2)
		key(c,KEY_H)
		key(c,KEY_1)
		key(c,KEY_E)
		check(s.asking and not c.life.souvenirs.has("neighbors"),"select and ask without a write")
		key(c,KEY_F)
		key(c,KEY_E)
		key(c,KEY_F)
		check(s.book.entry(0).days==1 and s.book.entry(0).taste==1,"twice on one day")
		key(c,KEY_H)
		key(c,KEY_H)
		check(s.book.step==1,"single lost bell")
		key(c,KEY_2)
		tick(c,92)
		key(c,KEY_H)
		tick(c,36)
		check(s.chime.visible and s.book.step==2,"picked up bell")
		key(c,KEY_K)
		var now:Dictionary = c.slot.snapshot(c)
		now.game.souvenirs.erase("neighbors")
		check(now==old,"no wallet, clock, needs or route effects")
		key(c,KEY_U)
		tick(c,4)
		s = c.neighbors
		key(c,KEY_1)
		check("粉雏菊" in s.line and s.chime.visible,"same-day memory with bell")
		key(c,KEY_H)
		tick(c,120)
		check(s.book.step==3 and s.bunch.visible,"returned bell, carry flowers")
		key(c,KEY_3)
		key(c,KEY_H)
		tick(c,120)
		key(c,KEY_4)
		tick(c,112)
		check(s.book.step==4 and s.selected==3 and s.book.entries.size()==3,"gathering")
		for n in s.people:
			check(not n.work.visible and n.position.is_finite(),"pose")
		check(s.photo_kind=="neighbors" and c.memories.location("neighbors-a.png")=="松果街坊","album tag")
		key(c,KEY_L)
		tick(c,3)
		check(c.lake!=null,"park date continues")
		key(c,KEY_K)
		act(c,"sat_home")
		key(c,KEY_F2)
		check(c.slot.exists(),"real weekend home save")
		var other = trial()
		key(other,KEY_F3)
		check(other.life.place=="night" and other.life.souvenirs.get("neighbors")==c.life.souvenirs.neighbors,"reload at home")
		for id in ["night_bed","night_tuck","next","wake_pair","sun_yes","wash","out","leave_pair"]: act(other,id)
		key(other,KEY_U)
		tick(other,4)
		key(other,KEY_1)
		var sun = other.neighbors
		check(other.life.day==7 and sun!=null and "两朵" in sun.line,"new greeting on Sunday")
		if sun:
			check(sun.token!=null and sun.book.has_gift(0),"personal flower on second day")
			key(other,KEY_E)
			check(not sun.book.has_gift(0) and sun.thanks>0.,"one gift per day")
			tick(other,185)
			key(other,KEY_E)
			key(other,KEY_E)
			check(sun.book.entry(0).days==2 and sun.book.entry(0).taste==0 and sun.book.step==4,"new preference, quest persists")
			key(other,KEY_ESCAPE)
		other.free()
	c.free()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	var solo = trial()
	var l = solo.life
	l.place = "street"
	l.position = Vector2(solo.Life.HOME,334)
	l.souvenirs.neighbors = {"step":-2,"post":null,"baker":{"taste":99}}
	for i in 4:
		l.minutes = [470,717,900,1080][i]
		var b := Book.new(l)
		check(b.period==i and b.step==0 and b.entries.is_empty(),"routine and damaged records")
		for k in 3:
			check(b.routine(k)!="" and b.greeting(k)!="","routine for every job")
	key(solo,KEY_U)
	tick(solo,3)
	check(solo.neighbors!=null and not solo.neighbors.actors[1].visible,"solo")
	key(solo,KEY_G)
	check(solo.neighbors!=null,"no bypass into pair park")
	key(solo,KEY_K)
	solo.free()
	print("NEIGHBORS ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
