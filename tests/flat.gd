extends SceneTree
## Headless regression by default. Use -- --shots to save stills or -- --capture to export a 24 fps sequence.
const Plan = preload("res://scripts/flat.gd")
var game
var failed := 0
var index := 0
var movie := false
var shots := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, why: String) -> void:
	if not ok:
		push_error(why)
		failed += 1

func tick(count: int) -> void:
	for i in count:
		game._process(1.0/24)
		game.mouse = Vector2.ZERO
		if movie:
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_jpg("res://frames/%04d.jpg"%index,.965)==OK, "frame")
		index += 1

func shot(label: String) -> void:
	if not shots: return
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://docs/flat-"+label+".png")==OK, label)

func settle() -> void:
	for i in 260:
		if game.room_dest.x<0 and game.timer<=0: return
		await tick(1)
	check(false,"Action did not finish: "+game.room_action)

func use(id: String) -> void:
	check(id in game.flat.options(game.life),"not offered: "+id)
	game.request(id)
	await settle()
	check(game.room_pos.distance_to(Plan.SPOTS[id])<.15, "did not reach "+id)

func test_floor() -> void:
	for mask in 8:
		game.life.lamp = (mask&1)!=0
		game.life.shelf = (mask&2)!=0
		game.life.plant = (mask&4)!=0
		game.flat.setup(game.life)
		for key in Plan.SPOTS:
			var loc: Vector2 = Plan.SPOTS[key]
			check(game.flat.can_stand(loc), "blocked "+key+" layout "+str(mask))
			check(Plan.floor_at(Plan.screen(loc)).distance_to(loc)<.001, "projection "+key)
			check(game.flat.plan(Plan.DOOR,loc),"no path "+key+" layout "+str(mask))
		game.stop_route()
	var point := Vector2(3.25,1.875)
	var final: Vector2 = game.flat.manual(point,Vector2.DOWN.rotated(Plan.YAW),1.0)
	check(final.y<2.25 and final.y>point.y,"walked through table")

func run() -> void:
	shots = "--shots" in OS.get_cmdline_user_args()
	movie = "--capture" in OS.get_cmdline_user_args()
	if movie:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://frames"))
		FileAccess.open("res://frames/.gdignore",FileAccess.WRITE).close()
	game = load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	await shot("start")
	test_floor()
	var l = game.life
	for key in ["sofa","kitchen","lease","coat","hat","scarf"]: l.set(key,true)
	l.day=11
	l.coins=983
	l.place="night"
	l.minutes=1185
	l.needs=[42,29,45,64,71]
	game.sync_camera()
	game.room_pos=Plan.START
	for i in 5: game.displayed[i]=l.needs[i]
	await tick(16)
	await shot("night")
	game.request("fridge")
	await tick(26)
	await shot("cross")
	await settle()
	check(game.flat.door_open,"open fridge")
	await tick(19)
	await shot("fridge")
	await use("fridge")
	check(Plan.ingredient(l)=="hand", "hold")
	await tick(14)
	await use("prep")
	check(Plan.ingredient(l)=="board","prep")
	await tick(14)
	game.request("stove")
	await tick(34)
	await shot("stove")
	await settle()
	check(Plan.ingredient(l)=="plate","cooked")
	await tick(13)
	await use("cook")
	check(l.flags.has("cook") and not l.flags.has("ingredient") and "dinner" not in game.flat.options(l),"single dinner")
	await tick(12)
	await use("relax")
	check(l.flags.has("relax") and l.needs[1]==63,"rest bonus")
	await tick(11)
	await use("sleep")
	check(l.place=="report","bed")
	await tick(12)
	print("Tour frames ",index)
	movie=false
	game.interact("next")
	game.interact("wake")
	await settle()
	await shot("day")
	l.flags.home_feet=Plan.SPOTS.fridge
	game.sync_camera()
	check(game.room_pos==Plan.SPOTS.fridge,"restore where we stopped")
	l.flags.home_feet=Vector2(8,4)
	game.sync_camera()
	check(game.room_pos==Plan.START,"ignore old position inside sofa")
	l.flags.erase("home_feet")
	game.request("wash")
	game.walk_room(.1,Vector2.LEFT)
	check(game.room_action=="" and not l.flags.has("wash"),"cancel with keys")
	await use("wash")
	for id in ["fridge","fridge","prep","stove","breakfast"]: await use(id)
	check(l.flags.has("breakfast") and not l.flags.has("ingredient"),"home breakfast")
	await use("fridge")
	await use("fridge")
	check(Plan.ingredient(l)=="fridge","no second meal")
	l.place="night"
	game.sync_camera()
	for id in ["bath","visit","read","play"]:
		await use(id)
		check(l.flags.has(id),"missing "+id)
	await shot("study")
	print("Connected home checks finished with ",failed," failures.")
	quit(1 if failed else 0)
