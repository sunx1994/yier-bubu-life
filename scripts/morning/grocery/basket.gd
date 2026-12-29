extends RefCounted
## Only paid groceries enter the save. Selection, motion and the bill are transient.
const NAMES := ["番茄","甜玉米","香菇","嫩豆腐"]
const IMAGES := ["tomato","corn","mushroom","tofu"]
const PRICES := [4,6,6,4]
const PAY := ["veg_yier","veg_split","veg_bubu"]
const KITCHEN := ["board","cut","add","pour","stir","simmer","serve"]
var scene := ""
var time := 0.
var picks := [-1,-1]
var notice := ""

static func recipe(items:Array) -> String:
	return NAMES[items[0]]+NAMES[items[1]]+"汤"

static func pot(items:Array) -> String:
	return "soup%d%d"%items

static func prices(items:Array,method:String) -> Vector2i:
	var total:int = PRICES[items[0]]+PRICES[items[1]]
	if method=="veg_yier": return Vector2i(total,0)
	if method=="veg_bubu": return Vector2i(0,total)
	return Vector2i(PRICES[items[0]],PRICES[items[1]])

static func valid(ticket) -> bool:
	if not ticket is Dictionary or not ticket.get("items") is Array or ticket.items.size()!=2: return false
	var a = ticket.items[0]
	var b = ticket.items[1]
	return a is int and b is int and a in [0,1] and b in [2,3] and ticket.get("payer") in PAY \
		and ticket.get("paid") is Vector2i and ticket.paid==prices(ticket.items,ticket.payer) \
		and ticket.get("state") in ["bag","pot","shared","solo"]

static func valid_day(l,s) -> bool:
	if not l.flags.has("groceries"): return true
	var ticket = l.flags.groceries
	if l.day%7!=3 or not valid(ticket) or not s.active or s.brown or not l.flags.has("off"): return false
	if l.place=="street": return s.meet=="met" and ticket.state=="bag"
	if l.place not in ["night","report"] or s.meet!="home": return false
	if ticket.state=="pot": return l.flags.get("ingredient")=="plate" and not l.flags.has("cook")
	if ticket.state in ["shared","solo"]: return l.flags.has("cook")
	return true

func change(c,next:String) -> void:
	scene = next
	time = 0.
	notice = ""
	c.life.panel = "" if scene=="" else "groceries"
	c.note_time = 0.
	c.buttons.clear()

func open(c) -> void:
	picks = [-1,-1]
	change(c,"first")
	c.play_cue("pop")

func choose(c,option:int) -> void:
	var who := 0 if scene=="first" else 1
	picks[who] = who*2+option
	change(c,"drop"+str(who))
	c.play_cue("tap")

func checkout(c,method:String) -> void:
	var l = c.life
	if scene!="bill" or l.flags.has("groceries") or not c.at_mart() or method not in PAY: return
	var paid := prices(picks,method)
	if l.coins<paid.x or c.shift.money<paid.y:
		notice = "一二的零钱不够，换个付法吧。" if l.coins<paid.x else "布布的零钱不够，换个付法吧。"
		c.play_cue("no")
		return
	l.flags.groceries = {"items":picks.duplicate(),"payer":method,"paid":paid,"state":"bag"}
	c.shift.money -= paid.y
	l.change(paid.x,10,[0,0,0,0,0])
	change(c,"paid")
	c.play_cue("done")

func advance(c,dt:float) -> void:
	time += dt
	match scene:
		"drop0","drop1":
			if time>=.94:
				change(c,"second" if scene=="drop0" else "review")
				c.play_cue("pop")
		"cut":
			if time>=1.56: change(c,"add")
		"pour":
			if time>=1.24: change(c,"stir")
		"simmer":
			if time>=2.15:
				var l = c.life
				l.flags.groceries.state = "pot"
				l.flags.ingredient = "plate"
				l.change(0,10,[0,-1,-1,0,2])
				change(c,"serve")
				c.play_cue("bell")

func primary() -> String:
	return {"first":"veg_left","second":"veg_right","review":"veg_bill","paid":"veg_home",
		"board":"veg_cut","add":"veg_add","stir":"veg_stir","serve":"veg_serve"}.get(scene,"")

func command(c,id:String) -> void:
	if id=="veg_exit":
		if scene=="simmer": return
		var origin := scene
		change(c,"")
		if origin=="paid": c.message("菜装好啦，布布来提。")
		elif origin=="serve": c.message("热汤摆在桌上啦，点餐桌开饭。")
		elif origin in KITCHEN: c.message("食材还在，想做饭时再来吧。")
		else: c.message("放回货架啦，没有扣钱。")
		return
	if id=="veg_again" and scene in ["second","review","bill"]:
		open(c)
	elif id=="veg_edit" and scene in ["review","bill"]:
		picks[1] = -1
		change(c,"second")
	elif scene in ["first","second"] and id in ["veg_left","veg_right"]:
		choose(c,int(id=="veg_right"))
	elif scene=="review" and id=="veg_bill":
		change(c,"bill")
	elif scene=="bill" and id in PAY:
		checkout(c,id)
	elif scene=="paid" and id=="veg_home":
		change(c,"")
		c.request("veg_home")
	elif scene=="board" and id=="veg_cut":
		change(c,"cut")
		c.play_cue("tap")
	elif scene=="add" and id=="veg_add":
		change(c,"pour")
		c.play_cue("pop")
	elif scene=="stir" and id=="veg_stir":
		change(c,"simmer")
		c.play_cue("tap")
	elif scene=="serve" and id=="veg_serve":
		change(c,"")
		c.request("veg_serve")
