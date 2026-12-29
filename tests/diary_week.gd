extends RefCounted
## Run the five actual workdays between renders. No date, money, flags, souvenirs
## or actor coordinates are assigned by this driver. Each day ends at the report.
const SPECIAL := ["last_bento","last_rain","last_soup","last_care","last_screening"]
const OUTINGS := [
	"guide",
	"rain_pick rain_share rain_walk rain_dry rain_tea rain_toast rain_done",
	"veg_go veg_left veg_right veg_bill veg_yier veg_home veg_cook veg_cut veg_add veg_stir veg_serve",
	"care_ask care_walk care_sit care_listen care_water care_pass care_cover care_near care_done",
	"fri_early cash pick1 popcorn verify seat fri_begin fri_take fri_more fri_watch fri_home fri_sofa fri_us fri_keep fri_put"
]

static func apply(c,actions:String) -> void:
	for id in actions.split(" ",false):
		if id.begins_with("key"):
			var e := InputEventKey.new()
			e.keycode = {"keyP":KEY_P,"key4":KEY_4,"key1":KEY_1}[id]
			e.pressed = true
			c._input(e)
		else: c.request(id)
		# The projector pauses for input just after 4.55 seconds.
		for i in (465 if id=="fri_begin" else 740):
			c._process(1./48.)
			if i>423 and c.timer<=0 and c.room_dest.x<0 and not c.has_route and c.phase not in [c.Phase.WALK,c.Phase.HUG] and c.shift.target=="" and c.bento!="packing": break

static func weekdays(c) -> bool:
	var l = c.life
	for n in 5:
		if l.day!=n+1 or l.place!="bed":
			print("before wake ",l.day," ",l.place," ",c.phase," ",c.timer," ",c.note)
			return false
		apply(c,"wake_pair wash")
		if n==0: apply(c,"bento_offer bento_egg bento_both")
		if n==1: apply(c,"rain_take")
		apply(c,"out leave_pair guide lift work meeting lunch")
		if n==0: apply(c,"bento_open bento_snap bento_eat")
		apply(c,"work")
		if n==1: apply(c,"keyP key4 key1 keyP")
		if n>=2: apply(c,"pair_meet")
		apply(c,"director team work leave")
		apply(c,OUTINGS[n])
		print("DAY ",l.day," ",l.place," ",l.clock()," ",l.coins," ",SPECIAL[n]," ",l.souvenirs.get(SPECIAL[n]))
		if l.place!="night" or not l.souvenirs.has(SPECIAL[n]):
			print(l.flags," ",c.phase," ",l.panel," ",c.shift.meet," ",c.phone.page)
			return false
		apply(c,"night_bed night_tuck next")
	return l.place=="bed" and l.day==6
