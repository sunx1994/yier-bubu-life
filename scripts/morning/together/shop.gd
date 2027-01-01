extends "res://scripts/shop_view.gd"
const Dinner = preload("res://scripts/morning/together/dinner.gd")
var dinner := Dinner.new()

func paired(c) -> bool:
	if c.life.place!="store" or kind not in Catalog.FOOD or pal.who(c.life)>=0: return false
	return c.on_date() or c.shift.meet=="met" or c.breakfast.accompanied

func restore(c) -> void:
	dinner = Dinner.new()
	super.restore(c)

func command(c,id:String) -> bool:
	if id=="shop_exit" and paired(c) and c.life.flags.has(Dinner.Prefix+kind):
		c.message("已经付好钱了，先去右边的小圆桌吃吧。")
		return true
	return super.command(c,id)

func affordable(c,item:String) -> bool:
	if kind in Catalog.FOOD and pal.who(c.life)<0 and item in Catalog.ITEMS[kind]:
		if c.life.coins>=cost(c,item): return true
		c.message("还差 %d 金币。"%(cost(c,item)-c.life.coins))
		return false
	return super.affordable(c,item)

func show_panel(c,id:String) -> void:
	if id=="take" and paired(c):
		dinner.open(c)
		c.buttons.clear()
		c.play_cue("pop")
	else: super.show_panel(c,id)

func checkout(c) -> void:
	if paired(c): dinner.settle(c)
	else: super.checkout(c)

func seat(c) -> void:
	if not paired(c):
		super.seat(c)
		return
	dinner.gathering = true
	c.message("布布，坐这边吧。")

func tick(c,dt:float) -> void:
	super.tick(c,dt)
	if c.life.panel=="duo_table": dinner.tick(c,dt)
	if not dinner.gathering: return
	if not paired(c) or c.room_pos.distance_to(spots.seat)>.2 or c.room_action!="":
		dinner.gathering = false
	elif pal.feet.distance_to(seat_peer())<.16 and c.life.panel=="" and c.timer<=0.:
		dinner.gathering = false
		super.seat(c)

func start(c,id:String,seconds:float) -> void:
	if id=="meal" and paired(c):
		c.timer = 0.
		c.pending = ""
		c.animation = ""
		c.stop_route()
		dinner.sit(c)
	else: super.start(c,id,seconds)
