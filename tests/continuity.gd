extends SceneTree
## godot --headless --path . --script tests/continuity.gd
## With a display add -- --capture to inspect the layered frames in docs.
const Road = preload("res://scripts/traffic.gd")
const Outfits = preload("res://scripts/outfit_regions.gd")
const LifeScript = preload("res://scripts/life.gd")
var game
var failed := 0
var capture := false

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
		push_error(what)

func snapshot(label: String) -> void:
	if not capture: return
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	expect(picture.save_jpg("res://docs/"+label+".jpg",0.96)==OK,label)

func roads() -> void:
	var road := Road.new()
	for dir in [-1,1]:
		expect(Road.mirror_walker(dir)==(dir>0),"pedestrian facing")
		var npc: Dictionary = road.walkers[0]
		npc.x = 2500 if dir>0 else -2480
		npc.dir = dir
		road.tick(0.1,1,Vector2(400,334))
		expect(npc.dir==-dir,"turn at edge")
	var start := Vector2(1108,340)
	road.cars[0].x = start.x
	expect(road.move_feet(start,start+Vector2(0,24))==start,"side car blocks feet")
	expect(road.move_feet(Vector2(550,340),Vector2(550,355)).y==340,"stay on pavement")
	road.taxi_y = 330
	expect(road.move_feet(Vector2(1170,334),Vector2(1205,334)).x==1170,"northbound car blocks feet")
	road.cars[0].x = 930
	road.tick(0.1,1,Vector2(1108,387))
	expect(road.cars[0].x<=1108-Road.HALF_CAR,"vehicle yields")
	# Exercise both crossings at different light phases, with both sides of the road.
	for phase in [0.0,4.0,9.0,11.0,15.0,17.9]:
		road = Road.new()
		var p := Vector2(2220,334)
		var clock: float = phase
		for dest in [Vector2(900,560),Vector2(-1660,334),Vector2(370,334),Vector2(2220,334)]:
			for i in 400:
				clock += 0.1
				road.tick(0.1,clock,p)
				var target := Road.waypoint(p,dest)
				p = road.move_feet(p,Vector2(move_toward(p.x,target.x,23),move_toward(p.y,target.y,15)))
				if road.occupied(p):
					expect(false,"overlap at "+str(p))
					return
				if p.distance_to(dest)<1: break
			expect(p.distance_to(dest)<1,"route "+str(dest)+" stopped at "+str(p)+" start "+str(phase))

func old_save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("game", "day", 3)
	cfg.set_value("game", "minutes", 500)
	cfg.set_value("game", "coins", 40)
	cfg.set_value("game", "morning_coins", 40)
	cfg.set_value("game", "needs", [10, 20, 30, 40, 50])
	cfg.set_value("game", "place", "street")
	cfg.set_value("game", "flags", {"coffee": true})
	cfg.set_value("game", "work", 1)
	cfg.set_value("game", "position", Vector2(100, 334))
	cfg.set_value("game", "distance", 12.0)
	cfg.set_value("game", "panel", "")
	cfg.set_value("game", "muted", false)
	cfg.set_value("game", "rank", 1)
	cfg.set_value("game", "xp", 2)
	cfg.set_value("game", "scarf", false)
	cfg.set_value("game", "plant", true)
	cfg.set_value("game", "lamp", false)
	cfg.set_value("game", "coat", true)
	cfg.set_value("game", "hat", false)
	var path := "user://continuity_old.cfg"
	expect(cfg.save(path) == OK, "write old save")
	var born = LifeScript.new()
	born.load_game(path)
	expect(born.coins == 40 and born.place == "street" and born.coat and not born.hat and born.rank == 1 and born.plant, "old save fields")
	expect(born.greet_note == "" and not born.flags.has("greet"), "new street fields stay unset")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func careers() -> void:
	var intern = LifeScript.new()
	expect(intern.total_pay() == 100, "intern pay")
	intern.flags.bonus = true
	expect(intern.total_pay() == 120, "bonus stays 20")
	intern.flags.late = true
	expect(intern.total_pay() == 110, "late still costs 10")
	var moved = LifeScript.new()
	moved.job = 2
	moved.rank = 1
	moved.raised = 1
	expect(moved.salary_base() == 115 + 15 + 8 and moved.job_name() == "北窗出版社", "raise and publisher")
	moved.act("join0")
	expect(moved.job == 0 and moved.salary_base() == 100 + 15 + 8, "can return to the first office")

func home_life() -> void:
	var plain = LifeScript.new()
	plain.coins = 158
	plain.new_day()
	expect(plain.coins == 158 and not plain.lease, "starter home has no rent")
	var rented = LifeScript.new()
	rented.coins = 40
	rented.lease = true
	rented.new_day()
	expect(rented.coins == 32 and rented.lease, "daily rent")

func reach(id:String) -> void:
	game.request(id)
	for i in 100:
		if game.room_dest.x<0: return
		game._process(.1)

func perform(id:String) -> void:
	reach(id)
	game._process(7.)

func run() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	old_save()
	careers()
	roads()
	game = load("res://main.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	for key in Outfits.LAYERS:
		for layer in Outfits.LAYERS[key]:
			if layer.is_empty(): continue
			var atlas := game.tex("wear/"+layer[0]) as Texture2D
			expect(atlas!=null and layer[1]+layer[5]<=atlas.get_width() and layer[2]+layer[6]<=atlas.get_height(),key)
	var l = game.life
	l.hat=true
	l.coat=true
	l.scarf=true
	l.place="street"
	l.position = Vector2(2030,413)
	game.sync_camera()
	expect(not Road.in_road(l.position.y),"old save exits roadway")
	game.traffic.cars[1].x = 1770
	await snapshot("crossing")
	game._process(0.1)
	game.interact("guide")
	for i in 110:
		game._process(0.1)
		if l.place=="lobby": break
	perform("lift")
	expect(l.place=="office","arrived")
	game._process(0.4)
	await snapshot("seat")
	game._process(1)
	await snapshot("office-wear")
	for n in 3:
		reach("work")
		game._process(.32)
		await snapshot("wide%d"%n)
		game._process(.62)
		await snapshot("keys%d"%n)
		game._process(.66)
		await snapshot("close%d"%n)
		game._process(1.5)
		expect(l.work==n+1 and l.hat and l.coat and l.scarf,"equipped shift "+str(n))
		if n==0:
			reach("lunch")
			game._process(1)
			await snapshot("noodles")
			game._process(2)
			perform("meeting")
		if n==1:
			perform("director")
			await snapshot("manager")
			perform("team")
	reach("leave")
	game._process(1)
	game._process(0.1)
	await snapshot("return-wear")
	print("Traffic + clothing checks finished with ",failed," failures.")
	quit(1 if failed else 0)
