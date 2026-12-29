extends "res://tests/morning_day_edges.gd"
## No player files. Real arrival, action dispatch, grocery checkout and cold checkpoints.
func gate(day:=3,booked:=true):
	var c = office()
	c.life.day = day
	c.life.work = 3
	c.life.minutes = 1050
	c.life.flags.paid = 100
	c.life.coins = 150
	c.shift.order = "paid"
	c.shift.money = c.shift.JOB.fee
	c.shift.accepted = day
	c.shift.order_id = c.shift.JOB.id
	c.shift.ready_at = 594
	if booked: c.request("pair_meet")
	act(c,"leave")
	return c

func choose(c,x:int,y:int) -> void:
	c.request("veg_left" if x==0 else "veg_right")
	c.request("veg_right" if x==0 else "veg_left")
	tick(c,65)
	c.request("veg_left" if y==2 else "veg_right")
	tick(c,65)
	check(c.basket.scene=="review" and c.basket.picks==[x,y],"one pick per bear")
	c.request("veg_bill")

func guards() -> void:
	for day in [1,2,4,5]:
		var other = gate(day)
		other.request("veg_go")
		check(not other.has_route and other.basket.scene=="","other days unaffected")
		other.free()
	var c = gate(3,false)
	check(c.can_ask(),"meet without earlier reservation")
	c.shift.order = "deliver"
	c.request("veg_go")
	check(not c.has_route and not c.can_ask(),"active delivery remains in control")
	c.shift.order = "paid"
	c.life.flags.partner = 1
	c.request("veg_go")
	check(not c.has_route,"no overlapping colleague")
	c.life.flags.erase("partner")
	c.request("veg_go")
	check(c.has_route and c.shift.meet=="met","reunion uses the original meeting")
	c.stop_route()
	tick(c,5)
	check(c.basket.scene=="" and not c.life.flags.has("groceries"),"cancel street walk")
	act(c,"veg_go")
	check(c.at_mart() and c.basket.scene=="first","arrive at actual mart door")
	if c.basket.scene!="first":
		c.free()
		return
	var money:int = c.shift.money
	var minutes:int = c.life.minutes
	key(c,KEY_TAB)
	key(c,KEY_P)
	key(c,KEY_F2)
	check(c.phone.page=="" and not c.shift.brown and not c.slot.exists(),"counter consumes phone, Tab and saves")
	choose(c,0,2)
	c.request("veg_edit")
	act(c,"veg_right")
	c.request("veg_bill")
	check(c.basket.picks==[0,3],"change second only")
	key(c,KEY_ESCAPE)
	check(c.life.coins==150 and c.shift.money==money and c.life.minutes==minutes and c.life.panel=="","unpaid cancel")
	c.life.coins = 2
	c.shift.money = 3
	act(c,"veg_go")
	choose(c,1,2)
	for method in c.Basket.PAY:
		c.request(method)
		check(c.basket.scene=="bill" and not c.basket.notice.is_empty() and c.life.coins==2 and c.shift.money==3 and c.life.minutes==minutes,"no partial debit")
	c.request("veg_again")
	check(c.basket.picks==[-1,-1] and c.basket.scene=="first","start over")
	c.free()

func cold(c):
	key(c,KEY_F2)
	var b = trial()
	key(b,KEY_F3)
	check(take(b)==take(c) and b.shift.money==c.shift.money and b.shift.meet==c.shift.meet,"cold restore "+c.life.place)
	c.free()
	return b

func recipe_run(a:int,b:int,method:String) -> void:
	var c = gate()
	check(c.can_shop() and c.offer_ride() and c.offer_stroll(),"three independent choices after meeting")
	act(c,"veg_go")
	choose(c,a,b)
	var due:Vector2i = c.Basket.prices([a,b],method)
	var before:int = c.life.minutes
	c.request(method)
	c.request(method)
	check(c.basket.scene=="paid" and c.life.coins==150-due.x and c.shift.money==18-due.y and c.life.minutes==before+10,"atomic receipt "+method)
	key(c,KEY_ESCAPE)
	c = cold(c)
	if not c.life.flags.has("groceries"):
		c.free()
		return
	c.request("veg_go")
	c.request(method)
	check(c.basket.scene=="" and c.life.coins==150-due.x and c.shift.money==18-due.y,"no second checkout")
	var data:Dictionary = c.slot.snapshot(c)
	data.game.flags.groceries.paid.y += 1
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_var(data)
	file.close()
	check(not c.slot.read_into(c) and c.life.coins==150-due.x,"reject corrupt bill before mutating anything")
	if not reach(c,"veg_home",func(): return c.life.place=="night" and c.timer<=0):
		c.free()
		return
	check(c.kitchen_action()=="veg_cook","groceries reach home")
	c = cold(c)
	before = c.life.minutes
	c.request("veg_cook")
	key(c,KEY_ESCAPE)
	check(c.phase==c.Phase.FREE and c.life.minutes==before,"interrupt approach")
	act(c,"veg_cook")
	check(c.basket.scene=="board" and c.room_pos.distance_to(c.Flat.SPOTS.stove)<.1 and c.bubu.distance_to(c.Flat.SPOTS.prep)<.1,"two kitchen stations")
	act(c,"veg_cut")
	key(c,KEY_ESCAPE)
	check(c.life.minutes==before and c.kitchen_action()=="veg_cook","no cooking charge on cancel")
	for action in ["veg_cook","veg_cut","veg_add"]: act(c,action)
	c.request("veg_stir")
	c.request("veg_stir")
	key(c,KEY_ESCAPE)
	tick(c,141)
	check(c.basket.scene=="serve" and c.life.minutes==before+10 and c.Flat.ingredient(c.life)=="plate","only one cooking interval")
	c.request("veg_exit")
	c = cold(c)
	check(c.kitchen_action()=="veg_serve" and "stove" not in c.flat.options(c.life),"ready pot survives load")
	c.request("veg_cook")
	var hunger:int = c.breakfast.needs[0]
	act(c,"veg_serve")
	check(c.life.flags.has("cook") and c.life.minutes==before+35 and c.breakfast.needs[0]==mini(100,hunger+58),"one meal for two")
	check(c.life.souvenirs.get("last_soup",{}).get("items")==[a,b] and c.flat.sofa_open(c).contains(c.Basket.recipe([a,b])),"accurate sofa memory")
	c = cold(c)
	act(c,"veg_serve")
	check(c.kitchen_action()=="" and c.life.minutes==before+35,"cannot eat twice")
	act(c,"sleep")
	act(c,"next")
	act(c,"wake_pair")
	check(c.life.day==4 and not c.life.flags.has("groceries") and c.note.contains(c.Basket.recipe([a,b])),"next morning remembers real soup")
	c.free()

func another_wednesday() -> void:
	# Waiting at the gate without a delivery must also work on later Wednesdays.
	var c = gate(10,false)
	c.shift.order = "none"
	c.shift.money = 0
	c.shift.order_id = ""
	c.shift.accepted = 0
	c.shift.ready_at = 0
	act(c,"veg_go")
	check(c.basket.scene=="first","waiting courier can shop without an order next week")
	for code in [KEY_2,KEY_1,KEY_E]:
		key(c,code)
		tick(c,62)
	key(c,KEY_2)
	check(c.basket.scene=="bill" and c.life.coins==150 and c.shift.money==0,"only one wallet short, no debit")
	key(c,KEY_1)
	check(c.basket.scene=="paid" and c.life.coins==138 and c.shift.money==0,"retry after shortfall, Yier treats")
	key(c,KEY_ESCAPE)
	c = cold(c)
	if not reach(c,"veg_home",func(): return c.life.place=="night" and c.timer<=0):
		c.free()
		return
	key(c,KEY_TAB)
	for action in ["veg_cook","veg_cut","veg_add","veg_stir","veg_exit"]: act(c,action)
	check(c.kitchen_action()=="veg_serve" and c.flat.caption("cook",c.life)=="喝热汤","Bubu leads pair, keep soup ready")
	var before:Array = c.breakfast.needs.duplicate()
	act(c,"cook")
	act(c,"eat_alone")
	check(c.life.flags.get("groceries",{}).get("state")=="solo" and c.breakfast.needs==before,"solo supper does not feed absent bear")
	act(c,"sleep")
	act(c,"next")
	act(c,"wake_pair")
	check(c.life.day==11 and not c.note.contains("昨晚的"),"no shared memory after solo supper")
	c.free()

func run() -> void:
	guards()
	another_wednesday()
	for a in [0,1]:
		for b in [2,3]:
			recipe_run(a,b,["veg_yier","veg_split","veg_bubu","veg_split"][2*a+b-2])
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("GROCERY ",checks," checks, ",failures," failures.")
	quit(1 if failures else 0)
