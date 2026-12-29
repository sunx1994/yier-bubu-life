extends "res://scripts/morning/rain/tuesday.gd"
## Market close-up anchored to the existing mart. The street still owns travel,
## Shift owns reunion, and the original home commits a cooked meal exactly once.
const Basket = preload("res://scripts/morning/grocery/basket.gd")
const Counter = preload("res://scripts/morning/grocery/counter.gd")
const STALL := Vector2(MART.x,334)
var basket := Basket.new()

func wednesday() -> bool:
	return life.day%7==3 and not life.weekend() and shift.active

func after_work() -> bool:
	return wednesday() and foot_trip() and shift.meet=="met" and breakfast.accompanied and shift.order not in ["pickup","deliver"]

func at_mart() -> bool:
	return after_work() and life.position.distance_to(STALL)<12.

func can_shop() -> bool:
	return after_work() and not life.flags.has("groceries") and (at_mart() or offer_stroll())

func can_ask() -> bool:
	return wednesday() and foot_trip() and shift.can_split(self) and shift.meet in ["none","cancelled"] \
		and shift.order not in ["pickup","deliver"] and shift.feet.distance_to(Shift.GATE)<4. \
		and life.position.distance_to(Vector2(Life.OFFICE,334))<=56 and not walking and life.minutes<=shift.end(life)+Shift.GRACE

func kitchen_action() -> String:
	if life.place!="night" or not life.flags.has("groceries") or not available() or not flat.hungry(life) or phase!=Phase.FREE: return ""
	var state:String = life.flags.groceries.state
	if state=="bag" and Flat.ingredient(life)=="fridge": return "veg_cook"
	if state=="pot" and Flat.ingredient(life)=="plate": return "veg_serve"
	return ""

func start_soup() -> void:
	if kitchen_action()!="veg_cook": return
	direction = -1
	vertical = -1
	basket.picks = life.flags.groceries.items.duplicate()
	basket.change(self,"board")
	play_cue("pop")

func _process(delta:float) -> void:
	super._process(delta)
	if basket.scene!="" and not paused and phone.page=="": basket.advance(self,delta)

func _input(event:InputEvent) -> void:
	if paused or phone.page!="" or (life.panel!="" and basket.scene==""):
		super._input(event)
		return
	var tap:bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(event.position) if tap else ""
	if basket.scene!="":
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_ESCAPE: id = "veg_exit"
				KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER: id = basket.primary()
				KEY_1,KEY_2,KEY_3:
					var i:int = event.keycode-KEY_1
					if basket.scene=="bill": id = Basket.PAY[i]
					elif i<2: id = ["veg_left","veg_right"][i]
		if id.begins_with("veg_"): request(id)
		return
	if id.begins_with("veg_"):
		request(id)
		return
	super._input(event)

func request(id:String) -> void:
	if basket.scene!="":
		if not paused and phone.page=="" and life.panel=="groceries": basket.command(self,id)
		return
	if not id.begins_with("veg_"):
		super.request(id)
		return
	if paused or phone.page!="" or life.panel!="" or timer>0 or pending!="" or crossing!="" or curtain>0 or ride or stroll or phase!=Phase.FREE: return
	match id:
		"veg_start":
			if life.place=="bed" and life.day==1:
				life.day = 3
				super.request("wake_pair")
		"veg_go":
			if has_route: return
			if can_ask(): shift.command(self,"pair_meet")
			if not can_shop(): return
			if at_mart(): interact("veg_arrive")
			else: route(STALL.x,STALL.y,"veg_arrive")
		"veg_home":
			if after_work() and life.flags.has("groceries"): super.request("guide")
		"veg_cook":
			if kitchen_action()!=id: return
			stop_pair()
			if not breakfast.approach_pair(self,"soup",Flat.SPOTS.stove,Flat.SPOTS.prep):
				stop_pair()
				message("灶台旁有点挤，挪一步再试试。")
		"veg_serve":
			if kitchen_action()!=id: return
			super.request("cook")
			if phase==Phase.MEAL: super.request("share_meal")

func interact(id:String) -> void:
	if id=="veg_arrive":
		if can_shop() and at_mart() and life.panel=="" and not paused and phone.page=="" and timer<=0:
			stop_route()
			basket.open(self)
		return
	if id=="reset": basket = Basket.new()
	super.interact(id)

func commit(id:String) -> void:
	var sharing := breakfast.sharing
	super.commit(id)
	if id=="wake" and breakfast.active:
		var last = life.souvenirs.get("last_soup")
		if life.day%7==3: message("布布：一起出门吧，下班去挑两样菜！",timer+4.)
		elif last is Dictionary and last.get("day")==life.day-1 and Basket.valid(last) and last.state=="shared":
			message("布布：昨晚的%s，今天还想喝。"%Basket.recipe(last.items),timer+4.)
	if not wednesday(): return
	if id=="return" and life.place=="night" and life.flags.has("groceries"):
		message("布布：我来洗菜，你来掌勺，怎么样？",4.)
	if id=="cook" and life.flags.get("groceries",{}).get("state")=="pot" and life.flags.has("cook"):
		var receipt:Dictionary = life.flags.groceries
		receipt.state = "shared" if sharing else "solo"
		life.souvenirs.last_soup = receipt.duplicate(true)
		life.souvenirs.last_soup.day = life.day

func street_actor() -> void:
	super.street_actor()
	if after_work() and life.flags.has("groceries"):
		var at := life.position-Vector2(camera_x,camera_y)+Vector2(163,-11)
		local_frame(at,.1*sin(step_phase*PI/4.) if walking else 0.)
		draw_texture_rect(tex("morning/grocery/bag"),Rect2(-30,-46,60,60),false)
		local_frame()

func paint_world() -> void:
	if basket.scene!="": Counter.scene(self,basket)
	else: super.paint_world()

func reunion_options(x:=328.) -> void:
	if not after_work():
		super.reunion_options(x)
		return
	super.reunion_options(x-160)
	if life.flags.has("groceries"):
		cta(Rect2(x+480,451,300,60),"提着菜回家","veg_home","",false,22)
	else:
		cta(Rect2(x+480,451,300,60),"一起去买菜","veg_go","",false,22)

func draw_ui() -> void:
	if basket.scene!="":
		buttons.clear()
		Counter.controls(self,basket)
		return
	super.draw_ui()
	if paused or phone.page!="" or life.panel!="" or timer>0 or pending!="" or phase!=Phase.FREE or room_dest.x>=0 or has_route or ride or stroll or curtain>0: return
	if life.place=="bed" and life.day==1:
		chip(Vector2(640,413),"veg_start","直达周三买菜","food",true,false)
	elif offer_stroll(): return
	elif can_shop() or can_ask():
		cta(Rect2(490,451,300,60),"约布布一起买菜" if can_ask() else "一起去买菜","veg_go","",false,21)
	elif after_work() and life.flags.has("groceries"):
		chip(Vector2(640,480),"veg_home","提着菜回家","home",true,false)
	elif kitchen_action()=="veg_cook":
		chip(Vector2(370,112),"veg_cook","一起煮汤","food",true)
	elif kitchen_action()=="veg_serve":
		chip(Vector2(317,211),"veg_serve","一起喝汤","food",true)
