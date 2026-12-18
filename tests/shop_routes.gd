extends SceneTree
## godot --headless --path . -s tests/shop_routes.gd
## Drive real street entry, indoor movement and timers without touching the player's save.
const Catalog = preload("res://scripts/shop_catalog.gd")
var game
var failures := 0
var steps := 0
var doors := {}
var guest_street := 0.
var guest_room := 0.
var guest_separate := false

func _initialize() -> void:
	run.call_deferred()

func check(ok:bool, reason:String) -> void:
	if not ok:
		failures += 1
		if failures <= 15:
			push_error("%s / %s at %s: %s" % [game.store.kind,game.life.place,game.room_pos,reason])

func step() -> void:
	var l = game.life
	var place:String = l.place
	var hero:Vector2 = game.room_pos
	var pal = game.store.pal
	var previous:Vector2 = pal.feet
	game._process(.1)
	steps += 1
	if place != l.place: return
	var gap := previous.distance_to(pal.feet)
	if place == "store":
		check(game.store.can_stand(game.room_pos), "walked through furniture")
		check(not game.store.locked(l,game.room_pos), "walked through locked gate")
		check(hero.distance_to(game.room_pos) <= .395, "hero teleported")
		if pal.who(l) >= 0:
			check(game.store.can_stand(pal.feet), "guest clipped furniture")
			check(not game.store.locked(l,pal.feet), "guest bypassed gate")
			check(gap <= .462, "guest teleported")
			guest_room += gap
			if gap > 0.01 and not (pal.feet-previous).is_equal_approx(game.room_pos-hero):
				guest_separate = true
	elif place == "street":
		check(game.road.open(l.position) and not game.traffic.occupied(l.position), "street collision")
		if pal.who(l) >= 0:
			guest_street += gap
			check(gap <= 43.4 and game.road.open(pal.feet) and not game.traffic.occupied(pal.feet), "guest street collision")

func settle(action:String) -> void:
	for i in 550:
		if game.room_dest.x < 0 and not game.has_route and game.timer <= 0 and not game.store.waiting:
			return
		step()
	check(false,"timeout: "+action)

func act(id:String) -> void:
	var indoors:bool = game.life.place=="store" and game.life.panel=="" and id in game.store.spots
	var target:Vector2 = game.store.spots[id] if indoors else Vector2.ZERO
	var must_walk:bool = indoors and game.room_pos.distance_to(target)>.14
	game.request(id)
	if must_walk:
		check(game.room_action==id and game.timer<=0 and game.life.panel=="", "skipped walk to "+id)
	settle(id)
	if indoors and id!="shop_exit": check(game.room_pos.distance_to(target)<=.14, "missed "+id)

func enter(kind:String, guest:=false) -> void:
	var l = game.life
	game.request(Catalog.DOORS.find_key(kind))
	if guest:
		check(l.panel=="outing" and l.place=="street", "missing invitation")
		game.request("invite_2")
		check(l.flags.get("partner")==2 and game.has_route, "guest did not join")
	settle(kind)
	check(l.place=="store" and game.store.kind==kind and l.panel=="", "did not enter "+kind)
	if l.place!="store": return
	doors[kind]=true
	check(game.room_pos==game.store.spots.shop_exit, "wrong spawn")
	for id in game.store.spots:
		check(game.store.can_stand(game.store.spots[id]), "unreachable "+id)
	var obstacle := Vector2(12,4.5) if kind=="cinema" else Vector2(3,7.5)
	check(not game.store.can_stand(obstacle), "furniture is passable")

func start(kind:String, guest:=false) -> void:
	game.stop_route()
	game.life=game.Life.new()
	game.traffic=game.Traffic.new()
	var l=game.life
	l.place="street"
	l.day=13
	l.minutes=1070
	l.needs=[45,45,45,45,45]
	l.coins=200
	l.flags.off=true
	if guest: l.bonds["2"]=30
	l.position=Vector2(2220,334)
	game.sync_camera()
	enter(kind,guest)

func leave() -> void:
	act("shop_exit")
	check(game.life.place=="street" and not game.life.flags.has("selection"), "exit")

func restore_save() -> void:
	var path := "user://shop-route-%s.cfg" % Time.get_ticks_usec()
	var place:String = game.life.place
	var feet:Vector2 = game.room_pos
	var money:int = game.life.coins
	game.save()
	check(game.life.store_game(path), "fixture save")
	game.stop_route()
	game.life=game.Life.new()
	game.life.load_game(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	game.sync_camera()
	check(game.life.place==place and game.life.coins==money and game.life.panel=="", "fixture load")
	if place=="store": check(game.room_pos==feet,"restore standing position")

func retail() -> void:
	for shop in Catalog.ITEMS:
		start(shop)
		if failures: return
		for slot in 3:
			var item:String = Catalog.ITEMS[shop][slot]
			var price:int = game.store.cost(game,item)
			var before:int = game.life.coins
			act("rack"+str(slot))
			if shop=="mart" and slot==2:
				check(game.life.panel=="goods","furnishings")
				act("pick0")
			check(game.store.selected_id(game.life)==item,"wrong product "+item)
			act("cash")
			check(price>0 and game.life.panel=="take" and game.life.coins==before,"checkout "+item)
			game.request("pick0")
			check(game.animation=="pay" and game.life.coins==before,"premature charge")
			settle(item)
			check(game.life.coins==before-price,"payment "+item)
			if shop in Catalog.FOOD:
				var paid:String="paid_"+shop
				check(game.life.flags.get(paid)==slot and not game.life.flags.has(item),"meal before sitting")
				if slot==1:
					leave()
					enter(shop)
					check(game.store.selected_id(game.life)==item,"lost paid order")
					restore_save()
					check(game.store.selected_id(game.life)==item,"lost saved order")
				act("seat")
				check(not game.life.flags.has(paid) and game.life.coins==before-price,"double charge")
			check(game.life.get(item) if item in Catalog.PERMANENT else game.life.flags.has(item),"missing reward "+item)
			if failures: return
		leave()

func insufficient() -> void:
	start("cafe")
	var l=game.life
	l.coins=0
	act("rack0")
	act("cash")
	act("pick0")
	check(l.coins==0 and not l.flags.has("paid_cafe"), "unfunded cafe order")
	act("seat")
	check(not l.flags.has("coffee"), "free drink")
	leave()
	start("cinema")
	l=game.life
	l.coins=1
	act("cash")
	act("pick0")
	act("verify")
	check(l.coins==1 and not l.flags.has("ticket") and not l.flags.has("checked"),"unfunded ticket")
	leave()

func arts() -> void:
	for shop in ["gallery","record"]:
		start(shop)
		var l=game.life
		for i in 3:
			act("rack"+str(i))
			if shop=="gallery": act("pick0")
			check(game.store.selection(l)==i,"wrong selection")
		var minutes:int = l.minutes
		act("seat")
		check(l.flags.has(shop) and l.minutes>minutes, "missing session")
		var finished:int = l.minutes
		act("seat")
		check(l.minutes==finished and l.coins==200,"double session reward")
		leave()

func books() -> void:
	start("books")
	for i in 3:
		act("rack"+str(i))
		check(game.life.panel=="titles","missing titles")
		act("pick1")
		check(game.store.selection(game.life)==2*i+1,"second book")
	act("seat")
	check(game.life.panel=="reader" and not game.life.flags.has("books"),"reading too soon")
	act("turn")
	act("previous")
	check(game.store.page==0, "cannot return to page 1")
	act("turn")
	act("turn")
	check(game.life.flags.get("finished_book")==5 and game.life.flags.has("books"), "reading not credited")
	act("cash")
	act("pick0")
	act("cash")
	check(game.life.panel=="" and game.life.library==[5] and game.life.coins==200-Catalog.BOOK_COST,"duplicate book")
	leave()
	restore_save()
	game.life.place="night"
	game.sync_camera()
	check(not game.life.shelf and "read" in game.flat.options(game.life),"home library unavailable")
	act("read")
	check(game.life.panel=="library" and game.room_pos.distance_to(game.Flat.SPOTS.read)<.15,"walk to home library")
	act("pick0")
	check(game.life.panel=="reader" and game.store.home_book==5,"book not kept")
	act("turn")
	act("turn")
	check(game.life.flags.has("read"),"home reading")

func cinema() -> void:
	start("cinema",true)
	check(guest_street>500.,"guest never walked outside")
	var seats:Vector2=game.store.spots.seat
	check(not game.target_floor(seats),"bypassed gate by clicking")
	game.request("seat")
	check(game.room_dest.x<0,"bypassed gate by action")
	act("cash")
	check(game.life.panel=="tickets","missing movie choices")
	act("pick1")
	restore_save()
	var l=game.life
	var fare:int=game.City.HIGHLIGHTS.cinema[4]
	check(l.flags.get("ticket")==1 and l.coins==200-fare and game.store.locked(l,seats),"lost ticket after reload")
	act("cash")
	check(l.panel=="" and l.coins==200-fare,"ticket charged twice")
	act("verify")
	check(l.flags.has("checked") and not game.store.locked(l,seats),"gate remained closed")
	game.request("seat")
	for i in 120:
		if game.animation=="show": break
		step()
	check(game.animation=="show" and game.room_pos.distance_to(seats)<.15,"screening skipped")
	check(game.store.pal.feet.distance_to(game.store.seat_peer())<.15,"screening started without guest")
	check(guest_room>8 and guest_separate,"guest didn't walk independently")
	check(not l.flags.has("cinema"),"instant reward")
	settle("movie")
	check(l.flags.has("cinema") and l.flags.has("outing_done") and l.bonds.get("2")==38,"shared movie")
	var minutes:int=l.minutes
	act("seat")
	check(l.minutes==minutes and l.bonds.get("2")==38 and l.coins==200-fare,"repeat screening")
	leave()

func controls() -> void:
	start("books")
	var l=game.life
	check(game.suggested()!="shop_exit","first prompt sends player back out")
	game.request("rack0")
	step()
	var previous:Vector2=game.room_pos
	game.walk_room(.1,Vector2.RIGHT)
	check(game.room_pos.x>previous.x and game.room_action=="" and game.room_dest.x<0,"manual override")
	for i in 60: game.walk_room(.1,Vector2.LEFT)
	check(game.store.can_stand(game.room_pos) and game.room_pos.x>=6.05 and l.panel=="","manual collision with cash desk")
	act("rack2")
	act("close_shop")
	check(l.panel=="" and game.store.selection(l)<0,"closing picker has no side effects")
	leave()
	start("cinema")
	l=game.life
	act("verify")
	for i in 20: game.walk_room(.05,Vector2.RIGHT)
	check(game.room_pos.x<7.125 and not l.flags.has("checked"),"WASD bypassed gate")
	act("cash")
	game.request("pick0")
	step()
	check(l.coins==200 and not l.flags.has("ticket"),"charged before printing")
	game.request("pause")
	var remaining:float=game.timer
	for i in 30: step()
	check(game.timer==remaining and l.coins==200,"pause printing")
	game.request("pause")
	settle("ticket")
	act("verify")
	leave()
	enter("cinema")
	check(l.flags.get("ticket")==0 and l.flags.has("checked"),"ticket lost on exit")
	game.request("seat")
	for i in 150:
		if game.animation=="show": break
		step()
	check(game.animation=="show","film 0 started")
	game.request("pause")
	var minutes:int=l.minutes
	for i in 120: step()
	check(not l.flags.has("cinema") and l.minutes==minutes,"pause movie")
	game.request("pause")
	settle("show")
	check(l.flags.has("cinema") and l.minutes==minutes+90 and l.coins==188,"film 0 reward")
	leave()

func run() -> void:
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	retail()
	insufficient()
	arts()
	controls()
	books()
	cinema()
	check(doors.size()==11,"missing shop routes")
	print("Shop routes: ", doors.size(), " interiors, ", steps, " simulated ticks, ", failures, " failures.")
	quit(1 if failures else 0)
