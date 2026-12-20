extends SceneTree
## Run a full minute of trading per shop. No input devices or player save required.
var game
var errors:=0

func _initialize() -> void: run.call_deferred()

func check(ok:bool,why:String) -> void:
	if not ok:
		errors+=1
		if errors<12: push_error(game.store.kind+" "+why)

func step(n:int) -> void:
	for i in n: game._process(.1)

func open_store(kind:String) -> void:
	game.stop_route()
	game.life.flags={"shop":kind}
	game.life.place="store"
	game.life.panel=""
	game.life.coins=126
	game.sync_camera()

func serving() -> void:
	for i in 360:
		if game.life.panel!="": return
		step(1)
	check(false,"no service")

func run() -> void:
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	var store=game.store
	var crowd=store.crowd
	var life=game.life
	var sales:=0
	for kind in store.Catalog.TITLES:
		open_store(kind)
		var dine_in:bool=kind in store.Catalog.FOOD or kind in store.NOOK or kind=="cinema"
		var dining=crowd.dining
		var prev:={}
		var seen:={}
		var minutes:int=life.minutes
		var needs:Array=life.needs.duplicate()
		for i in 600:
			if i==235: game.room_pos=store.spots.cash
			if i==310: prev[kind]=crowd.sales
			if i==530:
				check(crowd.sales>prev[kind],"till blocked by idle bear")
				game.room_pos=store.spots.shop_exit
			step(1)
			check(crowd.patrons.size()<=crowd.CAPACITY,"over capacity")
			for g in crowd.patrons:
				check(store.can_stand(g.feet) and not store.locked(life,g.feet),"outside floor at "+str(g.feet))
				if g.id in prev: check(g.feet.distance_to(prev[g.id])<.30,"teleport")
				prev[g.id]=g.feet
				seen[g.stage]=true
				if g.chair>=0:
					check(dining.seats[g.chair]==g.id,"double-booked seat")
				if g.stage=="eat": check(g.bought and g.chair>=0,"seated without order")
				if g.stage=="leaving" and dine_in: check(g.finished and g.chair<0,"left before standing up")
				if g.stage=="service":
					check(g.picked and crowd.line.front()==g.id and crowd.service==g and g.arrived(),"out of order")
				if g.stage=="leaving": check(g.bought and g.id not in crowd.line,"no goods")
		for state in ["arriving","browse","queue","service","clear","leaving"]:
			check(state in seen,"never reached "+state)
		if dine_in:
			for state in ["find_seat","settle","eat","rise"]:
				check(state in seen,"never reached "+state)
		if kind in store.Catalog.FOOD: check(dining.guest_meals>=crowd.departures,"skipped meal")
		if kind=="restaurant":
			check("wait_food" in seen and "wait_seat" in seen,"never waited for seat or food")
			check(dining.served>=dining.guest_meals,"ate before delivery")
		check(crowd.sales>=6 and crowd.departures>=5,"stalled")
		check(life.coins==126 and life.minutes==minutes and life.needs==needs and life.flags=={"shop":kind},"customer changed player data")
		sales+=crowd.sales
		print(kind," ",crowd.sales," paid, ",crowd.departures," left")
	open_store("cafe")
	life.flags.selection=0
	step(29)
	game.request("cash")
	step(5)
	check(crowd.line.find(-1)==2 and store.primary(game)=="quit_line","player skipped wait")
	game.request("quit_line")
	check(-1 not in crowd.line and game.room_action=="","quit_line")
	game.request("cash")
	game.target_floor(Vector2(9,5))
	check(-1 not in crowd.line,"floor cancellation")
	game.request("cash")
	game.walk_room(.05,Vector2.RIGHT)
	check(-1 not in crowd.line,"keyboard cancellation")
	game.request("cash")
	serving()
	check(life.panel=="take" and crowd.sales>=2,"FIFO")
	game.request("close_shop")
	check(-1 not in crowd.line and life.coins==126,"close checkout")
	game.request("cash")
	serving()
	life.coins=1
	game.request("pick0")
	check(-1 not in crowd.line and game.timer<=0 and not life.flags.has("paid_cafe"),"reject short payment")
	life.coins=126
	game.request("cash")
	serving()
	game.request("pick0")
	step(20)
	game.request("pause")
	var t:float=game.timer
	var clock:float=crowd.clock
	step(70)
	check(crowd.clock==clock and game.timer==t and life.coins==126 and game.animation=="pay","pause")
	game.request("pause")
	step(45)
	check(life.coins==126,"late charge")
	step(2)
	check(life.coins==114 and life.flags.get("paid_cafe")==0 and -1 not in crowd.line,"one charge")
	game.sync_camera()
	step(150)
	check(crowd.sales>0 and life.coins==114 and life.flags.get("paid_cafe")==0,"resume")
	game.request("seat")
	for i in 35:
		if game.timer>0: break
		step(1)
		if game.room_pos.x>7.65 and game.room_pos.x<12.5:
			check(game.room_pos.y>=8.75,"cup through the line")
	check(game.animation=="meal","did not reach chair")
	step(32)
	open_store("cinema")
	step(28)
	game.request("cash")
	game.request("seat")
	check(game.room_action=="" and -1 not in crowd.line,"locked auditorium left a stale queue route")
	for cue in ["grinder","espresso","foam","cup"]:
		var wav:AudioStreamWAV=game.audio.cafe_sound(cue)
		check(wav.get_length()>.3 and wav.data.size()>0,"missing cue "+cue)
	print("Checkout test: ",sales," customer orders in ",store.Catalog.TITLES.size()," shops. ",errors," failures.")
	quit(1 if errors else 0)
