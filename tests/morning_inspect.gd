extends SceneTree
## Temporary visual inspection for Stage A wrap. Not a delivery test.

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
	var img := root.get_texture().get_image()
	img.save_png(folder.path_join(label + ".png"))
	print(label, " lead=", game.lead_bubu, " phase=", game.phase, " bubu=", game.bubu, " yier=", game.room_pos, " dir=", game.direction, " right=", game.right, " stepping=", game.stepping)

func place(yier: Vector2, bubu: Vector2) -> void:
	game.room_pos = yier
	game.bubu = bubu
	game.walking = false
	game.stepping = false
	game.switched = 0.0

func fresh() -> void:
	game = load("res://morning.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	game.set_process(false)
	key(KEY_E)
	key(KEY_TAB)
	tick(185)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	folder = args[0] if not args.is_empty() else "res://docs/morning/wrap/inspect"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder) if folder.begins_with("res://") else folder)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	fresh()
	await shot("home")
	key(KEY_TAB)
	tick(20)
	game.walk_room(1.0 / 60.0, Vector2.ZERO)
	await shot("switch_bubu")
	# Walk four directions on open living-room floor.
	for pair in [["walk_down", Vector2.DOWN], ["walk_up", Vector2.UP], ["walk_left", Vector2.LEFT], ["walk_right", Vector2.RIGHT]]:
		game.bubu = Vector2(9.7, 6.35)
		game.stepping = false
		game.stride = 0.0
		game.walk_room(1.0 / 60.0, Vector2.ZERO)
		for i in 16:
			game.walk_room(1.0 / 60.0, pair[1])
		await shot(pair[0])
		print(pair[0], " moved=", game.bubu, " stride=", game.stride, " dir=", game.direction, " right=", game.right, " stepping=", game.stepping)
	# Direction change mid-stride.
	game.bubu = Vector2(9.5, 6.2)
	game.stride = 0.0
	game.walk_room(1.0 / 60.0, Vector2.ZERO)
	for i in 12:
		game.walk_room(1.0 / 60.0, Vector2.RIGHT)
	await shot("walk_right_mid")
	for i in 8:
		game.walk_room(1.0 / 60.0, Vector2.DOWN)
	await shot("turn_right_to_down")
	game.walk_room(1.0 / 60.0, Vector2.ZERO)
	tick(8)
	await shot("idle_after_walk")
	# Furniture occlusion: bear in front of / behind pieces.
	var spots := {
		"sofa_front": [Vector2(8.6, 5.55), Vector2(10.2, 5.55)],
		"sofa_back": [Vector2(8.6, 3.55), Vector2(10.0, 3.55)],
		"table_front": [Vector2(7.2, 6.55), Vector2(8.6, 6.55)],
		"table_back": [Vector2(7.2, 5.05), Vector2(8.8, 5.05)],
		"dining_front": [Vector2(3.6, 4.55), Vector2(5.0, 4.55)],
		"tv_front": [Vector2(12.4, 6.55), Vector2(13.6, 6.55)],
		"bed_front": [Vector2(12.2, 4.55), Vector2(13.6, 4.55)],
		"desk_front": [Vector2(11.4, 6.85), Vector2(12.6, 6.85)],
		"fridge": [Vector2(1.4, 2.35), Vector2(2.4, 2.35)],
		"tub": [Vector2(1.5, 7.35), Vector2(2.6, 7.35)],
		"sink": [Vector2(2.6, 6.55), Vector2(3.6, 6.55)],
		"narrow": [Vector2(5.55, 2.55), Vector2(5.55, 3.55)],
		"pass": [Vector2(7.4, 4.55), Vector2(7.55, 4.85)],
		"wall": [Vector2(4.75, 5.0), Vector2(5.875, 5.0)],
	}
	key(KEY_TAB)
	tick(4)
	for name in spots:
		place(spots[name][0], spots[name][1])
		await shot(name)
	# Night tint.
	game.life.place = "night"
	place(Vector2(8.6, 5.55), Vector2(10.2, 5.55))
	await shot("night")
	game.life.place = "home"
	# Hug both sides.
	place(Vector2(12.5, 4.25), Vector2(11.25, 4.5))
	game.ask()
	key(KEY_E)
	for i in 240:
		if game.phase != game.Phase.WALK:
			break
		tick(1)
	tick(70)
	await shot("hug_bubu_left")
	tick(140)
	place(Vector2(11.25, 4.5), Vector2(12.5, 4.25))
	key(KEY_TAB)
	tick(4)
	game.ask()
	key(KEY_E)
	for i in 240:
		if game.phase != game.Phase.WALK:
			break
		tick(1)
	tick(70)
	await shot("hug_bubu_right")
	tick(140)
	# Cancel prompt.
	key(KEY_TAB)
	tick(4)
	place(game.room_pos, game.bubu)
	if game.near():
		game.ask()
		await shot("ask")
		key(KEY_ESCAPE)
		await shot("cancel")
	# Held egg.
	game.life.flags.ingredient = "hand"
	place(Vector2(4.5, 3.375), Vector2(5.6, 3.5))
	await shot("egg")
	game.life.flags.ingredient = "fridge"
	# Wash cut-in after the original walk-and-wash timing.
	game.life.flags.erase("ingredient")
	game.request("wash")
	tick(220)
	await shot("wash_walk")
	tick(230)
	await shot("wash")
	game.free()
	# Small window.
	root.size = Vector2i(1120, 630)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	fresh()
	await shot("home_1120")
	key(KEY_TAB)
	tick(20)
	await shot("switch_1120")
	game.free()
	print("INSPECT done")
	quit(0)
