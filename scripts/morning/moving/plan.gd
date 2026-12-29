extends RefCounted
## One source of footprints for preview, live movement and checkpoint validation.
const Flat = preload("res://scripts/flat.gd")
const Indoor = preload("res://scripts/indoor.gd")
const Evening = preload("res://scripts/morning/night/evening.gd")
const Meal = preload("res://scripts/morning/breakfast.gd")
const HOME := {"plant":Vector2(5.802,.746),"lamp":Vector2(11.35,3.488),"shelf":Vector2(11.645,5.27)}
const SIZE := {"plant":Vector2(1.,1.04),"lamp":Vector2(.94,.94),"shelf":Vector2(2.,1.22),
	"cart":Vector2(1.48,1.),"cloud":Vector2(1.07,.9),"tulip":Vector2(.9,.9),"rug":Vector2(2.,1.36)}
const GIFTS := ["cart","cloud","tulip","rug"]
const NAMES := {"shelf":"小书架","lamp":"落地灯","plant":"小绿植",
	"cart":"双杯茶车","cloud":"云朵夜灯","tulip":"郁金香架","rug":"爪印地毯"}
const DEFAULTS := {"cart":0,"cloud":1,"tulip":2,"rug":1}
const FINISHES := ["薄荷绿","奶油杏","莓果粉"]
const TARGETS := {"wash":"洗手台","out":"玄关","fridge":"冰箱","prep":"砧板","stove":"灶台",
	"breakfast":"餐桌","event":"矮柜","visit":"茶几","relax":"沙发","play":"书桌","sleep":"床边","bath":"浴缸"}
const SNAP := Vector2(.25,.25)
var large:bool
var size:Vector2i
var area:Rect2
var blocks:Array
var test := Indoor.new()

func _init(expanded:bool) -> void:
	large = expanded
	size = Vector2i(20,10) if large else Vector2i(16,8)
	area = Rect2(.45,.53,19.1,9.07) if large else Rect2(.45,.53,15.11,7.09)
	blocks = furniture()

func furniture() -> Array:
	var blocks := Flat.FIXED.duplicate()
	if not large: return blocks
	# Move only the TV and two floor plants. Desk access between the stools
	# stays level with SPOTS.play. Both deck passages connect to the study.
	blocks.erase(Rect2(6.55,7.02,2.9,.98))
	blocks.erase(Rect2(5.36,6.95,.91,1.05))
	blocks.erase(Rect2(14.98,6.87,1.02,1.13))
	blocks.append_array([
		Rect2(6.55,8.30,2.9,1.4),Rect2(5.36,8.58,.91,1.42),Rect2(14.98,8.50,1.02,1.50),
		Rect2(4.94,7.85,.72,2.15),Rect2(10.34,7.85,.72,2.15),
		Rect2(0,8.17,2.65,1.83),Rect2(4.16,8.81,1.,1.19),Rect2(10.9,8.78,1.78,1.22),
		Rect2(12.76,6.5,1.22,1.39),Rect2(14.55,6.5,1.22,1.39),
		Rect2(15.82,0,.48,4.02),Rect2(15.82,4.73,.48,1.82),Rect2(15.82,8.36,.48,1.64),
		Rect2(16.25,0,3.75,3.84),Rect2(18.73,5.36,1.27,1.24),
		Rect2(16.,8.84,4.,1.16),Rect2(19.,7.94,1.,1.)
	])
	return blocks

static func slot(extended:bool) -> String:
	return "terrace" if extended else "flat"

static func bought(l,basket:=[]) -> Array:
	var keys := []
	for id in HOME:
		if l.get(id) or id in basket: keys.append(id)
	return keys

# Gifts only exist on the floor if explicitly placed. They have no Life purchase flag.
static func present(keys:Array,moved:Dictionary) -> Array:
	var result := keys.filter(func(k): return k in HOME)
	for id in GIFTS:
		if moved.has(id): result.append(id)
	return result

static func tones_for(records,room:String,points:Dictionary) -> Dictionary:
	var tones := {}
	if not records is Dictionary or not records.get(room) is Dictionary: return tones
	for id in GIFTS:
		var tone = records[room].get(id)
		if points.has(id) and tone is int and tone>=0 and tone<FINISHES.size() and tone!=DEFAULTS[id]:
			tones[id] = tone
	return tones

static func layers(keys:Array,moved:Dictionary,swap:bool) -> Array:
	var result := present(keys,moved)
	result.erase("rug")
	result.sort_custom(func(a,b): return point(a,moved,swap).y<point(b,moved,swap).y)
	if moved.has("rug"): result.push_front("rug")
	return result

static func base(id:String,swap:bool) -> Vector2:
	return HOME.get(Flat.furniture_spot(id,swap),Vector2.INF)

static func point(id:String,moved:Dictionary,swap:bool) -> Vector2:
	return moved.get(id,base(id,swap))

static func footprint(id:String,moved:Dictionary,swap:bool) -> Rect2:
	if not moved.has(id): return Flat.OPTIONAL[Flat.furniture_spot(id,swap)]
	return Rect2(moved[id]-SIZE[id]*.5,SIZE[id])

static func reading(moved:Dictionary) -> Vector2:
	if not moved.has("shelf"): return Flat.SPOTS.read
	var p:Vector2 = moved.shelf
	# In the narrow strip behind the couch, take a book at the open end.
	if Rect2(6.08,3.15,3.84,1.92).has_point(p+Vector2.DOWN):
		return p+Vector2(1.25 if p.x<8 else -1.25,.375)
	return p+Vector2.DOWN

func walls(keys:Array,moved:Dictionary,swap:bool) -> Array:
	var result := blocks.duplicate()
	for id in present(keys,moved):
		if id!="rug": result.append(footprint(id,moved,swap))
	return result

func install(nav,keys:Array,moved:Dictionary,swap:bool) -> void:
	nav.build_grid(size,Flat.YAW,area,walls(keys,moved,swap))

# Use the same half-open rectangles and no corner-cutting as Indoor.
# Bulk fill avoids rebuilding thousands of cells in GDScript on each mouse move.
func paint_cells(r:Rect2,solid:bool) -> void:
	var start := Vector2i((r.position*Indoor.GRID).ceil())
	var end := Vector2i((r.end*Indoor.GRID).ceil())
	test.grid.fill_solid_region(Rect2i(start,end-start),solid)

func reachable(a:Vector2,b:Vector2) -> bool:
	return test.can_stand(a) and test.can_stand(b) and not test.grid.get_id_path(test.cell(a),test.cell(b)).is_empty()

func check(keys:Array,moved:Dictionary,swap:bool) -> String:
	if moved.is_empty(): return ""
	if moved.size()>NAMES.size(): return "家具位置无效"
	keys = present(keys,moved)
	for id in moved:
		if id not in keys or id not in NAMES: return "请先挑选这件家具"
		var p = moved[id]
		if not p is Vector2 or not p.is_finite() or p.snapped(SNAP)!=p: return "请放在地板上"
	for id in moved:
		var r := footprint(id,moved,swap)
		if not Rect2(Vector2.ZERO,Vector2(size)).encloses(r): return "超出房间了，往里挪一点"
		for other in keys:
			if id!="rug" and other!="rug" and other!=id and r.intersects(footprint(other,moved,swap)):
				return "和其他家具挤在一起了"
		for fixed in blocks:
			if r.intersects(fixed): return "这里有墙或家具，换个位置吧"
	# The scratch grid never touches either live path, even during a rejected drag.
	if not test.grid.region.has_area():
		test.grid.region = Rect2i(Vector2i.ZERO,size*Indoor.GRID+Vector2i.ONE)
		test.grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		test.grid.update()
	test.grid.fill_solid_region(test.grid.region,true)
	paint_cells(area,false)
	for r in walls(keys,moved,swap): paint_cells(r,true)
	if not test.can_stand(Flat.DOOR): return "要给玄关留条路"
	var targets := {}
	for id in TARGETS: targets[Flat.SPOTS[id]] = TARGETS[id]
	targets[reading(moved)] = "书架"
	targets[Evening.BEDSIDE] = "床边"
	targets[Evening.COUCH] = "沙发"
	targets[Meal.LEFT_CHAIR] = "餐桌"
	targets[Meal.THRESHOLD] = "厨房门口"
	targets[Vector2(5.875,5.375)] = "沙发旁"
	targets[Vector2(10.125,3.875)] = "布布下床的位置"
	targets[Vector2(11.5,3.875)] = "一二下床的位置"
	if large:
		targets[Vector2(16,4.375)] = "阳台门"
		targets[Vector2(16,7.75)] = "书房门"
		targets[Vector2(17.125,7.125)] = "阳台"
	for p in targets:
		if not reachable(Flat.DOOR,p): return "要给"+targets[p]+"留条路"
	# On waking, Bubu stays beside the bed while Yier goes to the sink.
	# Check that route with the same temporary exclusion as around().
	var partner := Vector2(10.125,3.875) if "shelf" in keys else Evening.BEDSIDE
	var start := Vector2(11.5,3.875) if "shelf" in keys else Flat.START
	var reserved := reserve(partner)
	if not reachable(start,Flat.SPOTS.wash): return "早上两只熊会挤在床边"
	for at in reserved: test.grid.set_point_solid(at,false)
	# Both bears stay beside the couch after closing the catalogue.
	reserve(Evening.COUCH)
	for goal in [Flat.DOOR,Flat.START,Flat.SPOTS.wash,Flat.SPOTS.breakfast,reading(moved)]:
		if not reachable(Flat.SPOTS.relax,goal): return "两只熊从沙发旁走不开啦"
	return ""

func reserve(feet:Vector2) -> Array[Vector2i]:
	var reserved:Array[Vector2i] = []
	var center := test.cell(feet)
	for x in range(-6,7):
		for y in range(-6,7):
			var d := Vector2i(x,y)
			var cell := center+d
			if d.length()<.786*Indoor.GRID and not test.grid.is_point_solid(cell):
				reserved.append(cell)
				test.grid.set_point_solid(cell,true)
	return reserved

func restored(l) -> Dictionary:
	var nest = l.souvenirs.get("nest")
	if not nest is Dictionary or not nest.get("rooms") is Dictionary: return {}
	var saved = nest.rooms.get(slot(large))
	if not saved is Dictionary or saved.size()>NAMES.size(): return {}
	var keys := bought(l)
	var swap := Flat.swapped_spots(l)
	if check(keys,saved,swap)=="": return saved.duplicate()
	# A broken optional decoration must not discard a usable older furniture plan.
	var core := {}
	for id in HOME:
		if saved.has(id): core[id] = saved[id]
	return core if check(keys,core,swap)=="" else {}
