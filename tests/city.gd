extends SceneTree
const Streets=preload("res://scripts/boulevard.gd")
const City=preload("res://scripts/transit.gd")
var game
var failed:=0
var film:=false
var shots:=false
var frame:=0

func _initialize() -> void: run.call_deferred()
func check(ok:bool,why:String) -> void:
	if ok: return
	push_error(why)
	failed+=1

func tick(n:int) -> void:
	for i in n:
		game._process(1./24.)
		game.mouse=Vector2.ZERO
		if film:
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_jpg("res://frames/%04d.jpg"%frame,.956)==OK,"encode")
		frame+=1

func snap(label:String) -> void:
	if not shots: return
	game.queue_redraw()
	game.mouse=Vector2.ZERO
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://docs/city-"+label+".png")==OK,label)

func key(k:Key) -> void:
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	game._input(e)

func click(p:Vector2,id:String) -> void:
	if not shots:
		game.request(id)
		return
	await RenderingServer.frame_post_draw
	check(game.button_id(p)==id,"Button "+id+" got "+game.button_id(p))
	var e:=InputEventMouseButton.new()
	e.position=p
	e.pressed=true
	e.button_index=MOUSE_BUTTON_LEFT
	game._input(e)

func finish() -> void:
	for j in 840:
		if game.room_dest.x<0 and not game.has_route and game.timer<=0: return
		await tick(1)
	check(false,"timeout "+str(game.life.position)+" -> "+str(game.destination))

func route_tests() -> void:
	var l=game.life
	l.place="street"
	l.day=4
	l.minutes=485
	l.coins=90
	l.position=Vector2(2220,334)
	game.sync_camera()
	var stops:Array=City.GATES.duplicate()
	for data in City.HIGHLIGHTS.values(): stops.append(data[0])
	stops.append_array([Vector2(2220,334),Vector2(370,334),Vector2(-1660,334),Vector2(900,560)])
	var count:=0
	for start in stops:
		for end in stops:
			if start==end: continue
			game.stop_route()
			l.position=start
			l.flags.scooter=count%2==0
			game.route(end.x,end.y,"")
			var goal:Vector2=game.destination
			var last:=0
			for j in 450:
				game._process(.1)
				if game.traffic.occupied(l.position) or not Streets.open(l.position):
					check(false,"collision "+str(l.position))
					break
				if not game.has_route: break
				last+=1
			check(last<450 and l.position.distance_to(goal)<3.1,"failed "+str(start)+" -> "+str(goal)+" at "+str(l.position)+" aiming "+str(game.road.aim(l.position)))
			count+=1
			if failed>=6: return
	print("Checked ",count," routes")
	game.stop_route()
	l.position=City.GATES[2]
	l.coins=1
	l.flags.clear()
	game.request("bike")
	check(not City.bikes(l) and l.coins==1,"low balance")
	game.request("metro")
	game.request("rail1")
	check(l.panel=="metro" and l.coins==1 and game.timer<=0,"fare balance")
	l.coins=70
	var savepath:="user://city-%s.cfg"%Time.get_ticks_usec()
	l.store_game(savepath)
	var other=game.Life.new()
	other.load_game(savepath)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(savepath))
	game.life=other
	game.city.from_stop=-1
	game.sync_camera()
	check(game.city.from_stop==2 and other.panel=="metro","metro reload")
	key(KEY_ESCAPE)
	key(KEY_B)
	check(City.bikes(other) and other.coins==68,"rent")
	game.request("guide")
	game._process(.1)
	game.walk(.1,Vector2.RIGHT)
	check(not game.has_route and City.bikes(other),"manual override")
	key(KEY_B)
	check(not City.bikes(other) and other.coins==68,"park")
	other.position=Vector2(1100,334)
	for i in 73: game.walk(.1,Vector2.UP)
	check(other.position.y< -635,"manual north")
	game.route(1460,-650,"")
	for i in 25: game._process(.1)
	for i in 120:
		game._process(.1)
		game.walk(.1,Vector2.DOWN)
	check(other.position.y>900,"manual south "+str(other.position))

func run() -> void:
	shots="--shots" in OS.get_cmdline_user_args()
	film="--capture" in OS.get_cmdline_user_args()
	if film:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://frames"))
		FileAccess.open("res://frames/.gdignore",FileAccess.WRITE).close()
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	if not shots: route_tests()
	game.life=game.Life.new()
	var l=game.life
	game.stop_route()
	game.traffic=game.Traffic.new()
	game.elapsed=0.
	l.day=13
	l.hat=true
	l.coat=true
	l.scarf=true
	l.coins=315
	l.job=1
	l.place="street"
	l.position=Vector2(2220,334)
	l.minutes=490
	l.needs=[86,95,89,54,71]
	game.sync_camera()
	game.note_time=0.
	game.fade=0.
	await tick(18)
	await snap("home")
	await click(Vector2(676,52),"metro")
	await finish()
	check(l.panel=="metro" and game.city.from_stop==2,"station")
	await tick(35)
	await snap("ticket")
	var before:int=l.minutes
	await click(Vector2(954,290),"rail1")
	await tick(13)
	await snap("platform")
	game.request("pause")
	game._process(5.)
	check(l.minutes==before and l.coins==315,"paused")
	game.request("pause")
	await tick(40)
	await snap("train")
	await finish()
	check(l.position==City.GATES[1] and l.coins==312 and l.minutes==before+8,"trip")
	await tick(15)
	await snap("company")
	game.request("guide")
	await finish()
	check(l.place=="lobby","office")
	await tick(9)
	key(KEY_E)
	await finish()
	check(l.place=="office" and not l.flags.has("late"),"on time")
	await tick(25)
	key(KEY_C)
	await tick(28)
	await snap("roster")
	key(KEY_3)
	await tick(28)
	key(KEY_1)
	await finish()
	check(l.bonds.get("2")==12,"topic")
	game.request("work")
	await finish()
	key(KEY_C)
	key(KEY_3)
	key(KEY_3)
	await finish()
	check(l.flags.has("lunch") and l.bonds.get("2")==27,"lunch")
	await tick(14)
	# Play the work segment too. Omit it only from the commute highlight reel.
	var recording:=film
	film=false
	var saved_frame:=frame
	for action in ["meeting","work","director","team","work"]:
		game.request(action)
		await finish()
	check(l.work==3 and l.flags.has("paid"),"through to payday")
	film=recording
	frame=saved_frame
	await tick(15)
	game.request("leave")
	await finish()
	check(l.place=="street","out")
	await tick(10)
	key(KEY_B)
	check(City.bikes(l),"ride")
	await tick(12)
	game.route(1460,334,"")
	await tick(14)
	await snap("bike")
	await finish()
	game.route(1460,-620,"")
	await tick(30)
	await snap("north")
	await finish()
	await tick(12)
	await snap("shops")
	key(KEY_M)
	await tick(34)
	await snap("map")
	await click(Vector2(710,439),"pin_ducks")
	check(l.panel=="outing" and City.bikes(l),"choose before leaving for river")
	await tick(27)
	await snap("outing")
	await click(Vector2(636,323),"invite_2")
	check(game.has_route and not City.bikes(l) and game.store.pal.who(l)==2,"join before walking")
	var pal_start:Vector2=game.store.pal.feet
	await tick(46)
	await snap("south")
	check(pal_start.distance_to(game.store.pal.feet)>120.,"walking together")
	for j in 720:
		if not game.has_route: break
		await tick(1)
		check(game.road.open(game.store.pal.feet) and not game.traffic.occupied(game.store.pal.feet),"companion on pavement or clear zebra")
	check(game.animation=="ducks" and game.store.pal.feet.distance_to(l.position)<170,"pair arrived at river")
	await tick(54)
	await snap("ducks")
	await finish()
	check(l.bonds.get("2")==35 and l.flags.has("outing_done") and l.flags.has("ducks"),"friend joined")
	check(game.city.available(l).is_empty(),"one outing")
	await tick(15)
	await snap("river")
	print("City tour ",frame," frames, ",failed," failures.")
	quit(1 if failed else 0)
