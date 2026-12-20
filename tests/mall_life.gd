extends "res://tests/mall.gd"
## Godot --headless -s tests/mall_life.gd, or use a 1280x720 window with -- --shots.
func setup(minutes:int,pal:=-1) -> void:
	game.stop_route()
	game.life=game.Life.new()
	game.mall=game.Mall.new()
	var l=game.life
	l.day=5
	l.new_day()
	l.minutes=minutes
	l.coins=150
	l.hat=true
	l.needs=[82,84,93,60,65]
	if pal>=0:
		l.flags.partner=pal
		l.bonds[str(pal)]=40
	game.mall.enter(game)

func inventory(m) -> void:
	var seen:={}
	for hall in m.visitors:
		for g in hall.patrons:
			check(not seen.has(g.id) and g.stage.begins_with("mall_") and g.grid==m.grid,"hall identity")
			seen[g.id]=true
	for s in m.flow.branches.values():
		for g in s.crowd.patrons:
			check(not seen.has(g.id) and g.grid==s.grid,"shop identity")
			seen[g.id]=true
	check(seen.size()==m.flow.roster.size(),"lost a customer")

func simulation() -> void:
	setup(600)
	var m=game.mall
	var l=game.life
	var flow=m.flow
	var seen:={}
	var trips:=[0,0]
	var bags:={}
	var original_flags:Dictionary=l.flags.duplicate(true)
	for t in 1800:
		game._process(.1)
		if t%15==0: inventory(m)
		for g in flow.roster:
			if g.stage=="mall_land": trips[int(g.up)]+=1
			if g.stage=="mall_exit" and g.bag>=0:
				check(g.bought and g.purchases>0,"unpaid bag")
				bags[g.id]=true
			if g.stage in ["arriving","browse","queue","service","mall_exit"]:
				if not seen.has(g.id): seen[g.id]={}
				seen[g.id][g.stage]=true
	check(trips[0]>0 and trips[1]>0 and bags.size()>6,"passengers or bags missing")
	var cycles:=0
	for id in seen:
		if seen[id].size()==5: cycles+=1
	var sales:={}
	for k in flow.branches:
		sales[k]=flow.branches[k].crowd.sales
		check(sales[k]>=2,k+" closed")
	print("Completed browse/queue/service/return paths: ",cycles,", bag carriers: ",bags.size(),", sales: ",sales)
	check(cycles>=12,"too few complete routes")
	check(l.coins==150 and l.minutes==600 and l.flags==original_flags,"NPC changed player data")
	check(m.plans.idea=="","solo invitation")
	var now:float=m.guests.clock
	game.request("pause")
	game._process(.1)
	check(m.guests.clock==now,"crowd moved while paused")
	game.request("pause")

func customer() -> void:
	setup(610)
	var m=game.mall
	var v=m.flow.roster[0]
	var branch=m.flow.branches.cloth
	await tick(50)
	check(v in branch.crowd.patrons and not v.bought,"customer never entered")
	await visit("visit_cloth")
	check(game.store.crowd==branch.crowd,"shop crowd reset")
	for i in 480:
		if v.stage=="service": break
		await tick(1)
	check(v.stage=="service" and v.picked and not v.bought and v.bag<0,"shopper payment boundary")
	await snap("shopping")
	await visit("shop_exit")
	for i in 240:
		if v.stage=="mall_exit" and v.elapsed>.45: break
		await tick(1)
	check(v in m.guests.patrons and v.bag>=0 and v.bought and v.last_shop=="cloth","customer return")
	await tick(28)
	await snap("bags")
	for i in 400:
		if v.stage=="mall_ride" and v.elapsed>1.18: break
		await tick(1)
	check(v.stage=="mall_ride","customer boarding")
	await snap("passengers")
	await tick(45)
	check(v in m.visitors[1].patrons and v not in m.guests.patrons and v.bag>=0,"lost customer at landing")
	inventory(m)

func invitation(minutes:int,shop:String) -> void:
	setup(minutes,2)
	var m=game.mall
	var l=game.life
	await tick(110)
	check(m.plans.idea==shop and l.panel=="","wrong suggestion: "+m.plans.idea)
	await snap("ask-"+shop)
	await click("pal_yes")
	check(m.plans.destination==shop and game.room_action=="lift_to3","skipped route")
	await tick(38)
	if shop=="restaurant": await snap("guide")
	await finish()
	check(l.place=="store" and game.store.kind==shop and m.level==3,"did not reach "+shop)
	check(l.coins==150 and l.bonds["2"]==40 and not l.flags.has("ticket") and not l.flags.has("paid_restaurant"),"auto purchase or bond")
	if shop=="restaurant":
		await visit("rack0")
		await visit("cash")
		check(l.panel=="take" and l.coins==150,"menu before payment")
		await visit("pick0")
		check(l.flags.has("paid_restaurant") and l.coins==137,"restaurant receipt")
	else:
		await visit("cash")
		check(l.panel=="tickets" and l.coins==150,"ticket options")
		await visit("pick0")
		await visit("verify")
		check(l.flags.has("checked") and l.coins==138,"cinema ticket")
	check(l.bonds["2"]==40,"early friendship reward")
	await visit("seat")
	check(l.flags.has("noodle" if shop=="restaurant" else "cinema"),"finish activity")
	check(l.flags.has("seal3") and l.bonds["2"]==48,"friendship and stamp")
	await visit("shop_exit")
	check(m.level==3 and m.plans.destination=="","repeated trip")

func controls() -> void:
	setup(720,2)
	var m=game.mall
	await tick(98)
	await click("pal_no")
	check(m.plans.idea=="" and game.life.coins==150 and game.life.bonds["2"]==40,"decline")
	await tick(300)
	check(m.plans.idea=="","asked again immediately")
	await tick(555)
	check(m.plans.idea=="cinema","next invitation")
	await click("pal_yes")
	await tick(12)
	await click("pal_stop")
	check(game.room_dest.x<0 and m.plans.destination=="" and m.level==1,"cannot cancel")
	setup(720,2)
	game.life.coins=2
	await tick(117)
	check(game.mall.plans.idea=="","asked when broke")
	setup(720,2)
	await visit("directory")
	await tick(117)
	check(game.mall.plans.idea=="","interrupting map")
	await click("mall_close")
	await tick(100)
	await click("pal_yes")
	game.walk_room(.1,Vector2.LEFT)
	await tick(2)
	check(game.mall.plans.destination=="" and game.room_action=="","manual override")

func start() -> void:
	shots="--shots" in OS.get_cmdline_user_args()
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	if not shots: simulation()
	await customer()
	await invitation(720,"restaurant")
	await invitation(900,"cinema")
	await controls()
	print("Mall life: ",failures," failures.")
	quit(1 if failures else 0)
