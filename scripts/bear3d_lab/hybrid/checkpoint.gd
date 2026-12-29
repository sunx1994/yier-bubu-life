extends RefCounted
## Binary variants retain exact Vector3 coordinates on obstacle boundaries.
## Load into detached state and only swap the pair after both halves validate.
const Room = preload("res://scripts/life.gd")
const Day = preload("res://scripts/bear3d_lab/hybrid/day.gd")
const Drive = preload("res://scripts/bear3d_lab/scooter_drive.gd")
const Handset = preload("res://scripts/bear3d_lab/hybrid/phone.gd")
const Catalog = preload("res://scripts/shop_catalog.gd")
const PLACES := ["bed","home","lobby","office","night","report","street","mall","store"]
var directory := "user://"
var filename := "bear_commute_3d_v1.bin"

func path() -> String:
	return directory.path_join(filename)

func write(c) -> bool:
	var s = c.district
	if s.riders or c.life.place not in PLACES or c.life.panel != "":
		return false
	var room := {}
	for key in Room.SAVE_FIELDS:
		room[key] = c.life.get(key)
	var data := {"v":1,"room":room,"district":s.slot.snapshot(s.life),"meet":s.life.meet_at,
		"feet":c.room_pos,"right":c.facing_right,"vertical":c.vertical,"preview":s.selected_order().id,
		"bike":s.drive.center,"heading":s.drive.heading,"lens":Vector3(s.camera.yaw,s.camera.pitch,s.camera.target_distance),
		"stars":s.bubu.stars_on,"outfit":[s.yier.slot_on("Top"),s.yier.slot_on("Pack"),s.bubu.slot_on("Top"),s.bubu.slot_on("Pack")]}
	var target := ProjectSettings.globalize_path(path())
	var temp := target + ".writing"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if not file: return false
	file.store_var(data)
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	return ok and DirAccess.rename_absolute(temp,target) == OK

func _room(data: Dictionary) -> Room:
	var room := Room.new()
	for key in Room.SAVE_FIELDS:
		if typeof(data.get(key)) != typeof(room.get(key)): return null
		room.set(key,data[key])
	if room.day < 1 or room.day > 1000000 or room.minutes < 0 or room.minutes >= 1440: return null
	if room.place not in PLACES or room.panel != "" or room.work not in [0,1,2,3]: return null
	if room.place=="store" and room.flags.get("shop") not in Catalog.TITLES: return null
	if room.place=="mall" and room.flags.get("mall_floor") not in [1,2,3]: return null
	if room.needs.size()!=5 or not room.position.is_finite() or room.job != room.job_index(): return null
	for n in room.needs:
		if not n is int or n < 0 or n > 100: return null
	if room.flags.has("paid") != (room.work == 3): return null
	if not room.phone.is_empty() and Room.Phone.restore(room.phone).is_empty(): return null
	room.phone_preview = true
	return room

func _valid_feet(_c,_room_data,_feet: Vector2) -> bool:
	return true

func read_into(c) -> bool:
	var file := FileAccess.open(path(),FileAccess.READ)
	if not file or file.get_length() < 16 or file.get_length() > 4194304: return false
	var data = file.get_var(false)
	file.close()
	if not data is Dictionary or data.get("v") != 1: return false
	if not data.get("room") is Dictionary or not data.get("district") is Dictionary: return false
	var room := _room(data.room)
	if not room: return false
	var s = c.district
	var restored = s.slot.restore(data.district,s.world)
	if not restored or restored.day()+1 != room.day or (restored.ticks%Day.DAY)/Day.MINUTE != room.minutes: return false
	if restored.yier.activity not in Day.IDLE or restored.yier.income != 0 or restored.appointment != -1: return false
	if restored.yier.fullness != room.needs[0] or restored.yier.energy != room.needs[1]: return false
	if room.place != "street" and restored.yier.activity != "free": return false
	if restored.lead_id == "bubu" and room.place not in ["street","home","bed","night","office","store","mall"]: return false
	if not data.get("meet") is int: return false
	if data.meet != -1 and (restored.together or data.meet != restored.day()*Day.DAY + Room.SHIFTS[room.job].end*Day.MINUTE): return false
	for key in ["lens","bike"]:
		if not data.get(key) is Vector3 or not data[key].is_finite(): return false
	if not data.get("heading") is float or not is_finite(data.heading) or data.bike.y != 0: return false
	if not data.get("feet") is Vector2 or not data.feet.is_finite(): return false
	if not _valid_feet(c,room,data.feet): return false
	if not data.get("right") is bool or data.get("vertical") not in [-1,0,1]: return false
	if not data.get("outfit") is Array or data.outfit.size()!=4: return false
	if not data.get("stars",true) is bool: return false
	for item in data.outfit:
		if not item is bool: return false
	if not data.get("preview") is String or Day.Catalog.order(data.preview).is_empty(): return false
	var drive := Drive.new(s.world.navigation,data.bike)
	drive.heading = data.heading
	for sample in Drive.PROFILE:
		var point: Vector3 = drive.center + drive.forward(drive.heading)*sample.x
		if not drive.nav.project(point,sample.y).is_equal_approx(point): return false
	var nav = s.pavement(drive)
	for p in [restored.yier,restored.bubu]:
		if not nav.project(p.pos).is_equal_approx(p.pos): return false
	var today := Day.new(s.world)
	for key in s.slot.WORLD:
		today.set(key,restored.get(key))
	today.yier = restored.yier
	today.bubu = restored.bubu
	today.meet_at = data.meet
	today.inside = room.place != "street"
	today.off_duty = room.flags.has("off")
	c.stop_route()
	c.acting.release()
	c.life = room
	c.phone = Handset.new()
	c.fade = 0.0
	c.timer = 0.0
	c.pending = ""
	c.animation = ""
	c.paused = false
	c.confirming = false
	c.sync_camera()
	c.room_pos = data.feet
	c.facing_right = data.right
	c.vertical = data.vertical
	for i in 5: c.displayed[i] = room.needs[i]
	s.order_index = Day.Catalog.ORDERS.find(Day.Catalog.order(data.preview))
	s.camera.yaw = data.lens.x
	s.camera.pitch = data.lens.y
	s.camera.set_distance(data.lens.z)
	s.camera.distance = s.camera.target_distance
	for i in 2:
		var actor = s.yier if i == 0 else s.bubu
		actor.set_outfit(data.outfit[2*i])
		actor.set_slot("Pack",data.outfit[2*i+1])
	s.bubu.set_stars(data.get("stars",true))
	s.install(today,drive)
	c.set_view()
	return true
