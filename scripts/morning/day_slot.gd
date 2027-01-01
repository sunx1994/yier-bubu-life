extends RefCounted
## Independent pair checkpoint. No reference to the player's original save paths.
const Life = preload("res://scripts/life.gd")
const Shift = preload("res://scripts/morning/day.gd")
const Basket = preload("res://scripts/morning/grocery/basket.gd")
const Motor = preload("res://scripts/morning/motor/trip.gd")
const Stay = preload("res://scripts/morning/hotel/stay.gd")
const FIELDS := ["active","brown","feet","money","order","order_id","accepted","ready_at","meet","distance","right"]
const PLACES := ["bed","home","office","street","night","report"]
const DEFAULT := "user://bear_pair_day_v1.bin"
var path := DEFAULT
var source := ""
var last_ok := false

func exists() -> bool:
	return path!="" and FileAccess.file_exists(path)

func date_home(l) -> bool:
	return l.place in ["night","report"] and l.weekend() and l.flags.get("bubu_date",false)==true and l.flags.has("off")

func allowed(c,_restore:bool,from_pause:=false) -> bool:
	var l = c.life
	if (c.paused and not from_pause) or c.phone.page!="" or c.timer>0 or c.pending!="": return false
	if c.phase!=c.Phase.FREE or c.has_route or c.room_dest.x>=0 or c.shift.target!="": return false
	if c.has_method("solo_busy") and c.solo_busy(): return false
	if l.panel=="motor": return c.motoring!=null and c.motoring.mode=="camp" and not c.motoring.asking and c.motoring.camp.stable()
	if l.panel=="rail": return c.has_method("hotel_checkpoint") and c.hotel_checkpoint()
	if l.panel!="": return false
	if l.place not in PLACES or c.walking or c.stepping or c.shift.moving: return false
	if c.ride or c.stroll or c.crossing!="" or c.waiting or c.draft or c.inviting!="" or c.rain_scene!="" or c.bento!="" or c.curtain>0.: return false
	if l.place in ["home","bed"] or date_home(l): return not c.shift.active
	if l.place=="street" and (c.City.bikes(l) or c.Traffic.in_road(l.position.y) or c.store.pal.who(l)>=0): return false
	return true

func snapshot(c) -> Dictionary:
	var original := {}
	for k in Life.SAVE_FIELDS: original[k] = c.life.get(k)
	var pair := {}
	for k in FIELDS: pair[k] = c.shift.get(k)
	var record := {"v":1,"game":original,"pair":pair,"needs":c.breakfast.needs,"feet":c.room_pos,
		"bubu":c.bubu,"together":c.breakfast.accompanied,"lead":c.lead_bubu,
		"right":c.facing_right,"vertical":c.vertical,"shared_bed":c.evening.shared_bed}
	# On restore the room exists before its viewport finishes loading.
	# allowed() still requires the live viewport before a write.
	if c.life.panel=="rail" and c.excursion and c.excursion.phase=="hotel" and c.excursion.stay.stable():
		original.panel = ""
		record.v = 2
		record.hotel = c.excursion.stay.snapshot(c.excursion)
	elif c.life.panel=="motor" and c.motoring and c.motoring.mode=="camp":
		original.panel = ""
		record.v = 4
		record.camp = c.motoring.camp.checkpoint(c.motoring)
	elif c.life.place=="home" or (c.life.place=="bed" and c.life.day==1) or (not c.shift.active and c.life.place!="bed" and not date_home(c.life)):
		record.v = 3
		record.breakfast = c.breakfast.active
		record.door = c.flat.door_open
	return record.duplicate(true)

func write(c) -> bool:
	return allowed(c,false) and persist(c,path,snapshot(c))

# Validate the serialized copy before replacing anything. A damaged primary
# must never displace the last readable backup.
func persist(c,dest:String,record:Dictionary) -> bool:
	if dest=="" or decode(c,record).is_empty(): return false
	var target := ProjectSettings.globalize_path(dest)
	var temp := target+".writing"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if not file: return false
	record.stamp = int(Time.get_unix_time_from_system()*1000000)
	file.store_var(record)
	file.flush()
	var ok := file.get_error()==OK
	file.close()
	if ok: ok = not read_file(c,temp).is_empty()
	if ok and not read_file(c,target).is_empty():
		var backup := target+".bak"
		ok = DirAccess.copy_absolute(target,backup+".writing")==OK
		if ok: ok = DirAccess.rename_absolute(backup+".writing",backup)==OK
		if not ok and FileAccess.file_exists(backup+".writing"): DirAccess.remove_absolute(backup+".writing")
	if ok: ok = DirAccess.rename_absolute(temp,target)==OK
	if not ok and FileAccess.file_exists(temp): DirAccess.remove_absolute(temp)
	return ok

func stats_ok(a) -> bool:
	if not a is Array or a.size()!=5: return false
	for n in a:
		if not n is int or n<0 or n>100: return false
	return true

func decode_game(data) -> Life:
	# Accept the original game's fields without needing any Bubu metadata.
	if not data is Dictionary: return null
	var l := Life.new()
	for k in Life.SAVE_FIELDS:
		if typeof(data.get(k))!=typeof(l.get(k)): return null
		l.set(k,data[k])
	if l.place not in PLACES or l.panel!="" or l.day<1 or l.day>1000000: return null
	if l.minutes<0 or l.minutes>=1440 or l.work not in [0,1,2,3] or l.job_index()!=l.job: return null
	if l.rank<0 or l.rank>4 or not stats_ok(l.needs) or not l.position.is_finite(): return null
	if not is_finite(l.distance) or l.distance<0 or l.distance>=230: return null
	if (l.work==3)!=l.flags.has("paid") or not l.flags.get("paid",0) is int: return null
	if l.flags.has("pair_leave") and (l.day%7 in [0,6] or l.work!=0 or not l.weekend() or not l.flags.has("off") or l.souvenirs.get("last_pair_leave")!=l.day): return null
	if l.flags.has("pair_early") and (l.work not in [1,2] or l.weekend() or not l.flags.has("off")): return null
	if l.flags.get("independent","") not in ["","delivery","garden"]: return null
	if l.flags.has("partner") or l.flags.get("assignment","team") not in ["team","bonus"]: return null
	if not l.phone.is_empty():
		l.phone = Life.Phone.restore(l.phone)
		if l.phone.is_empty(): return null
	return l

func decode_shift(data,l) -> Shift:
	if not data is Dictionary: return null
	var s := Shift.new()
	for k in FIELDS:
		if typeof(data.get(k))!=typeof(s.get(k)): return null
		s.set(k,data[k])
	if not s.feet.is_finite() or s.feet.x<100 or s.feet.x>2680 or s.feet.y<320 or s.feet.y>340: return null
	if not is_finite(s.distance) or s.distance<0 or s.distance>=230 or s.money<0: return null
	if s.order not in ["none","pickup","deliver","paid","cancelled","expired"]: return null
	if s.meet not in ["none","booked","cancelled","missed","met","home"]: return null
	if s.order=="none":
		if s.accepted!=0 or s.order_id!="" or s.ready_at!=0: return null
	elif s.order_id!=s.JOB.id or s.accepted!=l.day or s.ready_at<0 or s.ready_at>1440: return null
	if not Basket.valid_day(l,s): return null
	# A courier can spend today's fee on groceries before saving at home.
	var spent:int = l.flags.groceries.paid.y if l.flags.has("groceries") else 0
	var meals = l.flags.get("meal_spend",0)
	if not meals is int or meals<0 or meals>1000000: return null
	if s.order=="paid" and s.money+spent+meals<s.JOB.fee:
		var deed := preload("res://scripts/morning/villa/deed.gd").state(l)
		if deed.signed!=l.day or s.money+spent+meals+deed.share<s.JOB.fee: return null
	if s.brown and (not s.active or s.meet in ["met","home"] or not (l.place=="office" or s.street_switch(l))): return null
	if s.meet=="home" and l.place not in ["night","report"]: return null
	if s.meet=="met" and (l.place!="street" or not l.flags.has("off")): return null
	if l.place in ["night","report"] and (s.order in ["pickup","deliver"] or s.meet=="booked"): return null
	return s

func read_file(c,filename:String) -> Dictionary:
	if filename=="" or not FileAccess.file_exists(filename): return {}
	var file := FileAccess.open(filename,FileAccess.READ)
	if not file or file.get_length()<16 or file.get_length()>4194304: return {}
	if file.get_32()!=file.get_length()-4: return {}
	file.seek(0)
	var data = file.get_var(false)
	file.close()
	return decode(c,data)

func decode(c,data) -> Dictionary:
	if not data is Dictionary or not data.get("v") is int or data.v not in [1,2,3,4]: return {}
	if (data.v==4)!=data.has("camp"): return {}
	var staying:bool = data.v==2
	if staying!=data.has("hotel"): return {}
	var l := decode_game(data.get("game"))
	if not l or not stats_ok(data.get("needs")): return {}
	var s := decode_shift(data.get("pair"),l)
	if not s: return {}
	for flag in ["solo_focus","solo_dispatch","solo_meet","bubu_ate"]:
		if not l.flags.get(flag,false) is bool: return {}
	if l.flags.get("solo_dispatch",false) and (not s.active or l.weekend()): return {}
	if l.flags.get("solo_focus",false):
		if s.active or l.weekend() or data.v!=3 or data.get("together")!=false: return {}
		if l.place not in ["office","street"]: return {}
		var room = c.PairView.new()
		room.setup(l)
		if not data.get("bubu") is Vector2 or not data.bubu.is_finite() or not room.can_stand(data.bubu): return {}
	var shared = data.get("shared_bed",false)
	if not shared is bool or (shared and l.place not in ["report","bed"]): return {}
	if data.v==4:
		if Motor.data(l).is_empty() or not Motor.Camp.valid(data.camp,l,s): return {}
	elif staying:
		if not c.has_method("resume_hotel") or not Stay.valid(data.hotel,l,s): return {}
		if l.position.distance_to(c.City.GATES[c.TERMINAL])>16.: return {}
	elif l.place=="bed":
		if (l.day<=1 and data.v!=3) or s.active or s.brown or s.order!="none" or s.meet!="none": return {}
	elif date_home(l):
		if s.active or s.brown or s.order!="none" or s.meet!="none": return {}
	elif not s.active:
		if data.v!=3 or s.brown or s.order!="none" or s.meet!="none": return {}
	if data.v==3 and (s.active or not data.get("breakfast") is bool or not data.get("door") is bool): return {}
	if l.place=="home" and data.v!=3: return {}
	for key in ["feet","bubu"]:
		if not data.get(key) is Vector2 or not data[key].is_finite(): return {}
	for key in ["together","lead","right"]:
		if not data.get(key) is bool: return {}
	if not data.get("vertical") is int or data.vertical not in [-1,0,1]: return {}
	if data.lead and l.place not in ["home","night"]: return {}
	if s.brown and data.together: return {}
	if l.place=="office" and (l.flags.has("off") or data.together): return {}
	if l.place=="office" and not c.hq.can_stand(data.feet): return {}
	if l.place=="street" and (not c.Boulevard.open(l.position) or c.Traffic.in_road(l.position.y) or c.City.bikes(l)): return {}
	if l.place in ["night","home"]:
		var floor_check = c.PairView.new()
		floor_check.setup(l)
		if not floor_check.can_stand(data.feet) or not floor_check.can_stand(data.bubu): return {}
	if not data.get("stamp",0) is int: return {}
	return {"life":l,"shift":s,"data":data}

func read_into(c) -> bool:
	if not allowed(c,true): return false
	var state := read_file(c,source if source!="" else path)
	if state.is_empty(): return false
	var l:Life = state.life
	var s:Shift = state.shift
	var data:Dictionary = state.data
	# No mutations before both bear states and all landing points validate.
	if c.life.panel=="motor": c.close_motor()
	if c.life.panel=="rail": c._leave_rail(false)
	if c.has_method("clear_solo"): c.clear_solo()
	c.stop_pair()
	c.acting.release()
	c.phone = c.PhoneView.new()
	l.phone_preview = c.life.phone_preview
	c.life = l
	c.shift = s
	c.evening = c.Evening.new()
	c.evening.shared_bed = data.get("shared_bed",false)
	c.breakfast = c.Breakfast.new()
	c.breakfast.needs = data.needs
	c.breakfast.accompanied = data.together
	c.bubu = c.Evening.BEDSIDE if l.place in ["bed","report"] else data.bubu
	c.lead_bubu = data.lead
	c.sync_camera()
	if l.place=="home":
		c.breakfast.active = data.breakfast
		c.flat.door_open = data.door
	c.room_pos = data.feet
	c.facing_right = data.right
	c.vertical = data.vertical
	for i in 5: c.displayed[i] = l.needs[i]
	if data.v==2: c.resume_hotel(data.hotel)
	if data.v==4: c.resume_camp(data.camp)
	c.buttons.clear()
	return true
