extends RefCounted
## ConfigFile holds plain values. Read into a fresh day so a failed load cannot
## partially replace live state. Always use the dedicated 3D experimental name.
const Life = preload("res://scripts/bear3d_lab/life/day.gd")
const FILENAME := "bear_life_3d_v1.cfg"
const WORLD := ["ticks","lead_id","manual","together","appointment","met_day","event","event_at"]
var directory := "user://"

func snapshot(life: Life) -> Dictionary:
	var data := {"version":1, "yier":life.yier.snapshot(), "bubu":life.bubu.snapshot()}
	for field in WORLD:
		data[field] = life.get(field)
	return data

func write(life: Life) -> Error:
	var file := ConfigFile.new()
	file.set_value("life","day",snapshot(life))
	var path := ProjectSettings.globalize_path(directory.path_join(FILENAME))
	var pending := path + ".writing"
	var code := file.save(pending)
	if code != OK:
		return code
	return DirAccess.rename_absolute(pending,path)

func read_day(city) -> Life:
	var file := ConfigFile.new()
	if file.load(directory.path_join(FILENAME)) != OK:
		return null
	var data = file.get_value("life","day",null)
	if not data is Dictionary:
		return null
	return restore(data,city)

func restore(data: Dictionary, city) -> Life:
	if data.get("version") != 1:
		return null
	var life := Life.new(city)
	for field in WORLD:
		if not data.has(field) or typeof(data[field]) != typeof(life.get(field)):
			return null
		life.set(field,data[field])
	if life.ticks < 0 or life.ticks > 1000000 * Life.DAY or life.lead_id not in Life.NAMES:
		return null
	if life.appointment != -1 and life.appointment != life.day()*Life.DAY + Life.CLOSE:
		return null
	for p in [life.yier,life.bubu]:
		var row = data.get(p.id)
		if not row is Dictionary or not p.restore(row):
			return null
		if not city.navigation.project(p.pos).is_equal_approx(p.pos):
			return null
		var on_shift: bool = p.activity in Life.ON_SHIFT
		var on_order: bool = p.activity in Life.ON_ORDER
		if p.paid_day < -1 or p.paid_day > life.day():
			return null
		if on_shift or on_order:
			if p.assignment_day <= p.paid_day or p.assignment_day > life.day() or life.together:
				return null
		elif p.assignment_day != -1:
			return null
		if on_shift:
			if p != life.yier or p.assignment_day != life.day():
				return null
			if p.activity == "working" and (p.work_start < life.day()*Life.DAY+Life.START or p.work_start > life.ticks):
				return null
		elif on_order:
			if p != life.bubu or Life.Catalog.order(p.order_id).is_empty():
				return null
		elif p.activity in Life.MEET:
			if life.appointment < 0 or (p.activity == "meeting" and p != life.bubu):
				return null
		elif p.activity not in Life.IDLE:
			return null
		if p.activity in ["break","stroll"] and p.leisure not in city.locations:
			return null
		if p.activity in ["break","preparing"] and p.until <= life.ticks:
			return null
	if life.appointment >= 0 and (life.together or (life.yier.activity not in Life.ON_SHIFT and life.yier.activity != "waiting")):
		return null
	return life
