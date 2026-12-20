extends RefCounted
## One FIFO and a single till per store. Negative ID is the player, NPC
## purchases are purely local and never call Life or spend player money.
const FloorPlan=preload("res://scripts/hq.gd")
const Dining=preload("res://scripts/dining.gd")
var dining:=Dining.new()
const YOU:=-1
const CAPACITY:=4
const LATTE_TIME:=6.6
const MOVIE_LINE:=[Vector2(3.5,3.5),Vector2(4.875,4.5),Vector2(6.125,5.75),Vector2(6.125,7.375),Vector2(6.125,9)]
const MOVIE_DISPLAYS:=[Vector2(1.125,3.625),Vector2(2.75,4.5),Vector2(3.25,6.375)]
class Shopper extends "res://scripts/indoor.gd":
	var id:=0
	var feet:=Vector2.ZERO
	var stage:="arriving"
	var goal:=Vector2.INF
	var direction:=Vector2.LEFT
	var phase:=0.
	var moving:=false
	var shelf:=0
	var comparing:=false
	var picked:=false
	var bought:=false
	var finished:=false
	var chair:=-1
	var at_table:=0.
	var stay:=0.
	var delay:=0.
	var spent:=0.
	var total:=0.
	var stalled:=0.

	func go(state:String,target:Vector2) -> void:
		stage=state
		goal=target
		plan(feet,target)

	func via(points:Array) -> void:
		var path:=PackedVector2Array()
		var start:=feet
		points.append(goal)
		for p in points:
			plan(start,p)
			path.append_array(route.slice(cursor))
			start=p
		route=path
		cursor=0

	func arrived() -> bool:
		return cursor>=route.size() and feet.distance_to(goal)<.1

var linked:=false
var leaving:Array[Shopper]=[]
var patrons:Array[Shopper]=[]
var line:Array[int]=[]
var clock:=0.
var next_arrival:=0.
var next_id:=0
var look_offset:=0
var sales:=0
var departures:=0
var service:Shopper
var till:=Vector2.ZERO
var cinema:=false
var idle_since:=0.
var cue_index:=-1

func reset(s,day:int) -> void:
	patrons.clear()
	line.clear()
	service=null
	clock=0.
	next_arrival=2.1
	next_id=0
	sales=0
	departures=0
	idle_since=0.
	cue_index=-1
	till=s.spots.cash
	cinema=s.kind=="cinema"
	look_offset=(day+s.Catalog.TITLES.keys().find(s.kind)*3)%5
	if linked:
		dining.reset(s)
		look_offset=0
		return
	var first:=1 if cinema or s.kind=="cafe" else look_offset%3
	arrive(s,first,true)
	if not cinema: arrive(s,(first+1)%3,true)
	dining.reset(s)
	if s.kind=="restaurant":
		# The kitchen is already open when the bear comes through the door.
		arrive(s,(first+2)%3,true)
		dining.seated_at_open(s,patrons.back())

func place(index:int) -> Vector2:
	if cinema: return MOVIE_LINE[index]
	return till+Vector2(1.625*index,0.)

func player_turn() -> bool:
	return line.front()==YOU if not line.is_empty() else false

func player_leaves() -> void:
	if player_turn(): idle_since=clock
	line.erase(YOU)
	cue_index=-1

func join(c) -> bool:
	if not YOU in line: line.append(YOU)
	var to:=place(line.find(YOU))
	if c.room_pos.distance_to(to)<.14 and player_turn(): return true
	if not c.target_floor(to,"cash"): player_leaves()
	return false

func is_coffee(s,c) -> bool:
	if s.kind!="cafe": return false
	if service!=null: return service.shelf==0
	return c.animation=="pay" and s.selected_id(c.life)=="coffee"

func progress(c) -> float:
	if service!=null: return service.spent/service.total
	if player_turn() and c.animation in ["pay","ticket","demo"] and c.duration>0.: return 1.-c.timer/c.duration
	return -1.

func browse_at(s,shelf:int) -> Vector2:
	if cinema: return MOVIE_DISPLAYS[shelf]
	if s.kind=="restaurant" and shelf==1: return Vector2(8.5,4.125)
	return s.spots[s.RACKS[shelf]]+Vector2(1.25 if shelf!=2 else -1.25,.125)

func arrive(s,shelf:int,already_inside:=false,entry:=Vector2.ZERO) -> void:
	var guest:=Shopper.new()
	guest.id=next_id
	next_id+=1
	admit(s,guest,shelf,already_inside,entry)

func admit(s,guest:Shopper,shelf:int,already_inside:bool,entry:Vector2) -> void:
	guest.grid=s.grid
	guest.picked=false
	guest.bought=false
	guest.finished=false
	guest.moving=false
	guest.spent=0.
	guest.stalled=0.
	guest.at_table=0.
	guest.shelf=shelf
	guest.comparing=not cinema and guest.id>=3 and (guest.id+look_offset)%3==0
	var pos:=browse_at(s,shelf)
	guest.feet=pos if already_inside else entry
	guest.go("browse" if already_inside else "arriving",pos)
	guest.delay=1.65+fmod(guest.id*2.43,2.9)
	if guest.id==1: guest.delay=2.55
	if already_inside: guest.direction=Vector2.UP
	patrons.append(guest)

func try_arrival(s,c) -> void:
	if next_arrival>clock or patrons.size()>=CAPACITY: return
	next_arrival=clock+.63
	# Use the other half of the door if the player stops on the entrance mat.
	var entry:=Vector2.INF
	for offset in ([-1.25,1.25] if cinema else [1.125,-1.125]):
		var pos:Vector2=s.spots.shop_exit+Vector2(offset,0)
		if c.room_pos.distance_to(pos)<.94: continue
		if s.pal.who(c.life)>=0 and s.pal.feet.distance_to(pos)<.8: continue
		if patrons.any(func(g):return g.feet.distance_to(pos)<1.35): continue
		entry=pos
		break
	if entry==Vector2.INF: return
	var choices:=[0,1,2]
	for guest in patrons:
		if guest.id%5==next_id%5: return
		if guest.stage in ["arriving","browse"]: choices.erase(guest.shelf)
	if choices.is_empty(): return
	var pick:int=choices[(next_id*7+c.life.day)%choices.size()]
	if next_id==2 and 0 in choices: pick=0
	arrive(s,pick,false,entry)
	next_arrival=clock+3.5+fmod(next_id*1.71,2.7)

func join_line(guest:Shopper) -> void:
	guest.picked=true
	line.append(guest.id)
	guest.go("queue",place(line.size()-1))

func navigate(guest:Shopper,c,dt:float) -> void:
	var before:=guest.feet
	guest.moving=false
	if guest.arrived(): return
	if dining.tray!=null and dining.phase in ["deliver","present"] and guest.stage in ["leaving","find_seat","wait_seat"]:
		if guest.feet.distance_to(dining.staff_pos)<1.62: return
	if guest.stage=="queue" and guest.goal==till and YOU not in line and c.room_pos.distance_to(till)<1.05 and clock-idle_since<=.85:
		return
	var old_cursor:=guest.cursor
	var to:=guest.advance(before,dt*.75)
	# Let customers clear the register and yield to earlier arrivals.
	var blocked:=false
	for other in patrons:
		if other==guest: continue
		var priority:bool=other.stage=="leaving" or other.stage=="service" or other.id<guest.id
		if priority and to.distance_to(other.feet)<1.02 and to.distance_to(other.feet)<before.distance_to(other.feet):
			blocked=true
			break
	if c.room_pos.distance_to(to)<1.05 and c.room_pos.distance_to(to)<c.room_pos.distance_to(before):
		blocked=true
	if blocked and guest.stalled<.69:
		guest.cursor=old_cursor
		guest.stalled+=dt
		return
	if not blocked: guest.stalled=0.
	guest.feet=to
	var step:=to-before
	if step.length()>.001:
		guest.moving=true
		guest.direction=step.normalized()
		guest.phase=fmod(guest.phase+step.length()/.28,8.)

func tick(s,c,dt:float) -> void:
	clock+=dt
	if not linked: try_arrival(s,c)
	for guest in patrons:
		if dining.seated(guest) or guest.stage=="find_seat":
			if guest.stage=="find_seat": navigate(guest,c,dt)
			dining.visit(s,guest,dt)
			continue
		if guest.stage=="queue":
			var target:=place(line.find(guest.id))
			# Someone admiring their purchase should never lock the till.
			if target==till and YOU not in line and not c.walking and c.room_pos.distance_to(till)<1.05 and clock-idle_since>.85:
				target=Vector2(5.,3.375) if cinema else Vector2(6.5,5.625)
				if target.distance_to(c.room_pos)<1.05:
					target=Vector2(2.125,3.375) if cinema else Vector2(6.5,8.875)
			if target!=guest.goal: guest.go("queue",target)
		navigate(guest,c,dt)
		match guest.stage:
			"arriving":
				if guest.arrived(): guest.stage="browse"
			"browse":
				guest.direction=Vector2.UP
				guest.delay-=dt
				if guest.delay<=0:
					if guest.comparing:
						guest.comparing=false
						var shelf:=(guest.shelf+1)%3
						if not patrons.any(func(g):return g.shelf==shelf and g.stage in ["arriving","browse"]):
							guest.shelf=shelf
							guest.delay=2.1
							guest.go("arriving",browse_at(s,shelf))
							continue
					join_line(guest)
			"queue":
				if not guest.arrived(): continue
				guest.direction=Vector2.UP if cinema else Vector2.LEFT
				if line.front()==guest.id and service==null and c.animation!="corn" and c.room_pos.distance_to(guest.goal)>=1.05:
					service=guest
					guest.stage="service"
					guest.total=4.55 if is_coffee(s,c) else 2.45+.23*(guest.id%3)
					if s.kind=="restaurant": guest.total=1.72
			"service":
				guest.spent+=dt
				if guest.spent>=guest.total:
					guest.bought=true
					service=null
					line.pop_front()
					sales+=1
					idle_since=clock
					guest.go("clear",Vector2(2.625,5.375) if cinema else Vector2(6.75,9.125))
			"clear":
				if not guest.arrived(): continue
				if s.kind in s.Catalog.FOOD or cinema or s.kind in s.NOOK:
					if not dining.reserve(s,guest):
						# The next party waits clear of the queue until a seat frees up.
						var wait_at:=Vector2(3.625,7.875) if cinema else Vector2(11.75,5.5)
						if patrons.any(func(g):return g.stage=="wait_seat" and g.goal==wait_at):
							wait_at+=Vector2(1.4,0.)
						guest.go("wait_seat",wait_at)
				else: guest.go("leaving",s.spots.shop_exit-Vector2(.75,0))
			"wait_seat":
				dining.reserve(s,guest)
			"leaving":
				if guest.arrived(): guest.stage="gone"
	for i in range(patrons.size()-1,-1,-1):
		if patrons[i].stage=="gone":
			if linked: leaving.append(patrons[i])
			patrons.remove_at(i)
			departures+=1
	dining.tick(s,c,dt)
	if YOU in line and c.room_action=="cash":
		var goal:=place(line.find(YOU))
		if goal!=c.room_dest: c.target_floor(goal,"cash")
	if c.animation=="pay" and is_coffee(s,c):
		var t:=progress(c)
		var segment:=3 if t>.84 else 2 if t>.55 else 1 if t>.29 else 0
		if cue_index!=segment:
			cue_index=segment
			c.play_cue(["grinder","espresso","foam","cup"][segment])
	elif player_turn() and c.animation in ["pay","demo","ticket"]:
		var t:=progress(c)
		var cue:String={"books":"stamp","record":"392","gallery":"paper","mart":"scan",
			"cinema":"stamp","cloth":"paper","flower":"paper","bakery":"paper",
			"snackbar":"mix" if s.selection(c.life)==1 else "toss","restaurant":"stamp","cafe":"cup"}.get(s.kind,"tap")
		if cue_index<0 and t>(.18 if s.kind in ["snackbar","mart"] else .4):
			cue_index=0
			c.play_cue(cue)
