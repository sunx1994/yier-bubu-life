extends SceneTree
## Temporary Stage B visual inspection. Not a delivery test.

var game
var folder := ""

func _initialize() -> void:
	run.call_deferred()

func key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	game._input(e)

func tick(n: int) -> void:
	for i in n:
		game._process(1.0 / 60.0)

func shot(label: String) -> void:
	game.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder.path_join(label + ".png"))
	print(label, " lead=", game.lead_bubu, " phase=", game.phase, " egg=", game.Flat.ingredient(game.life),
		" anim=", game.animation, " bubu=", game.bubu, " yier=", game.room_pos)

func act(id: String) -> void:
	game.request(id)
	tick(c_wait(id))

func c_wait(id: String) -> int:
	return 600

func washed() -> void:
	game = load("res://morning.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	game.set_process(false)
	game.request("wake_pair")
	tick(600)
	game.request("wash")
	tick(600)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		quit(2)
		return
	folder = args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))

	washed()
	await shot("after_wash")
	key(KEY_TAB)
	tick(20)
	await shot("lead_bubu")
	game.request("fridge")
	for i in 600:
		tick(1)
		if game.flat.door_open:
			break
	await shot("fridge_open")
	game.request("fridge")
	tick(30)
	await shot("bubu_egg")
	game.room_pos = game.Flat.SPOTS.fridge
	game.bubu = Vector2(2.4, 2.4)
	await shot("fridge_blocked")
	game.room_pos = Vector2(2.625, 6.875)
	game.bubu = Vector2(0.875, 1.875)
	game.offer_egg()
	await shot("offer")
	game.request("decline_egg")
	tick(8)
	await shot("decline")
	game.offer_egg()
	game.request("accept_egg")
	tick(20)
	await shot("approach")
	for i in 360:
		tick(1)
		if game.phase == game.Phase.PASS:
			break
	tick(40)
	await shot("pass")
	tick(90)
	await shot("yier_egg")
	game.request("prep")
	tick(600)
	game.request("stove")
	tick(600)
	await shot("plate")
	game.request("breakfast")
	tick(8)
	await shot("meal_ask")
	game.request("share_meal")
	for i in 600:
		tick(1)
		if game.breakfast.sharing and game.animation == "breakfast":
			break
	tick(90)
	await shot("meal_cooked")
	tick(400)
	game.request("out")
	tick(200)
	await shot("door_ask")
	game.free()

	washed()
	game.request("breakfast")
	tick(8)
	await shot("simple_ask")
	game.request("share_meal")
	for i in 600:
		tick(1)
		if game.breakfast.sharing and game.animation == "breakfast":
			break
	tick(90)
	await shot("meal_simple")
	tick(400)
	game.free()

	washed()
	key(KEY_TAB)
	game.request("fridge")
	for i in 600:
		tick(1)
		if game.flat.door_open:
			break
	game.request("fridge")
	tick(20)
	game.offer_egg()
	game.request("accept_egg")
	for i in 360:
		tick(1)
		if game.phase == game.Phase.FREE:
			break
	tick(10)
	await shot("yier_holds")
	game.offer_egg()
	await shot("offer_yier")
	game.request("accept_egg")
	for i in 360:
		tick(1)
		if game.phase == game.Phase.PASS:
			break
	tick(40)
	await shot("pass_reverse")
	game.free()

	washed()
	key(KEY_TAB)
	tick(10)
	game.room_pos = game.Flat.SPOTS.fridge
	await shot("fridge_busy")
	game.request("fridge")
	tick(8)
	await shot("fridge_yield")
	game.free()

	root.size = Vector2i(1120, 630)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	washed()
	await shot("home_1120")
	key(KEY_TAB)
	tick(16)
	game.request("fridge")
	for i in 600:
		tick(1)
		if game.flat.door_open:
			break
	game.request("fridge")
	tick(20)
	await shot("egg_1120")
	game.offer_egg()
	await shot("offer_1120")
	game.free()
	quit(0)
