extends RefCounted
## Explicit opt-in checkpoint. No reference to the player's original save paths.
const Life = preload("res://scripts/life.gd")
const Shift = preload("res://scripts/morning/day.gd")
const Basket = preload("res://scripts/morning/grocery/basket.gd")
const FIELDS := ["active","brown","feet","money","order","order_id","accepted","ready_at","meet","distance","right"]
const PLACES := ["bed","office","street","night","report"]
var path := "user://bear_pair_day_v1.bin"

func exists() -> bool:
	return path!="" and FileAccess.file_exists(path)

func date_home(l) -> bool:
	return l.place in ["night","report"] and l.weekend() and l.flags.get("bubu_date",false)==true and l.flags.has("off")

func allowed(c,restore:bool) -> bool:
	var l = c.life
	if c.paused or c.phone.page!="" or l.panel!="" or c.timer>0 or c.pending!="": return false
	if c.phase!=c.Phase.FREE or c.has_route or c.room_dest.x>=0 or c.shift.target!="": return false
	if l.place=="bed": return restore or l.day>1
	if date_home(l): return not c.shift.active
	if not c.shift.active or l.place not in PLACES: return false
	if l.place=="street" and (c.City.bikes(l) or c.Traffic.in_road(l.position.y) or c.store.pal.who(l)>=0): return false
	return true

func snapshot(c) -> Dictionary:
	var original := {}
	for k in Life.SAVE_FIELDS: original[k] = c.life.get(k)
	var pair := {}
	for k in FIELDS: pair[k] = c.shift.get(k)
	return {"v":1,"game":original,"pair":pair,"needs":c.breakfast.needs,"feet":c.room_pos,
		"bubu":c.bubu,"together":c.breakfast.accompanied,"lead":c.lead_bubu,
		"right":c.facing_right,"vertical":c.vertical,"shared_bed":c.evening.shared_bed}.duplicate(true)

func write(c) -> bool:
	if path=="" or not allowed(c,false): return false
	var target := ProjectSettings.globalize_path(path)
	var temp := target+".writing"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if not file: return false
	file.store_var(snapshot(c))
	file.flush()
	var ok := file.get_error()==OK
	file.close()
	return ok and DirAccess.rename_absolute(temp,target)==OK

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
	if s.order=="paid" and s.money+spent<s.JOB.fee: return null
	if s.brown and (not s.active or s.meet in ["met","home"] or not (l.place=="office" or (l.place=="street" and l.flags.has("off")))): return null
	if s.meet=="home" and l.place not in ["night","report"]: return null
	if s.meet=="met" and (l.place!="street" or not l.flags.has("off")): return null
	if l.place in ["night","report"] and (s.order in ["pickup","deliver"] or s.meet=="booked"): return null
	return s

func read_into(c) -> bool:
	if not allowed(c,true) or not exists(): return false
	var file := FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length()<16 or file.get_length()>4194304: return false
	var data = file.get_var(false)
	file.close()
	if not data is Dictionary or data.get("v")!=1: return false
	var l := decode_game(data.get("game"))
	if not l or not stats_ok(data.get("needs")): return false
	var s := decode_shift(data.get("pair"),l)
	if not s: return false
	var shared = data.get("shared_bed",false)
	if not shared is bool or (shared and l.place not in ["report","bed"]): return false
	if l.place=="bed":
		if l.day<=1 or s.active or s.brown or s.order!="none" or s.meet!="none": return false
	elif date_home(l):
		if s.active or s.brown or s.order!="none" or s.meet!="none": return false
	elif not s.active: return false
	for key in ["feet","bubu"]:
		if not data.get(key) is Vector2 or not data[key].is_finite(): return false
	for key in ["together","lead","right"]:
		if not data.get(key) is bool: return false
	if not data.get("vertical") is int or data.vertical not in [-1,0,1]: return false
	if data.lead and l.place!="night": return false
	if s.brown and data.together: return false
	if l.place=="office" and (l.flags.has("off") or data.together): return false
	if l.place=="office" and not c.hq.can_stand(data.feet): return false
	if l.place=="street" and (not c.Boulevard.open(l.position) or c.Traffic.in_road(l.position.y) or c.City.bikes(l)): return false
	if l.place=="night":
		var floor_check = c.PairView.new()
		floor_check.setup(l)
		if not floor_check.can_stand(data.feet) or not floor_check.can_stand(data.bubu): return false
	# No mutations before both bear states and all landing points validate.
	c.stop_pair()
	c.acting.release()
	c.phone = c.PhoneView.new()
	l.phone_preview = c.life.phone_preview
	c.life = l
	c.shift = s
	c.evening = c.Evening.new()
	c.evening.shared_bed = shared
	c.breakfast = c.Breakfast.new()
	c.breakfast.needs = data.needs
	c.breakfast.accompanied = data.together
	c.bubu = c.Evening.BEDSIDE if l.place in ["bed","report"] else data.bubu
	c.lead_bubu = data.lead
	c.sync_camera()
	c.room_pos = data.feet
	c.facing_right = data.right
	c.vertical = data.vertical
	for i in 5: c.displayed[i] = l.needs[i]
	c.buttons.clear()
	return true
