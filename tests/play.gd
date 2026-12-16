extends SceneTree
# Check actual viewport input, a private save round trip, and optional timed street rendering.
var game
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, msg: String) -> void:
	if not condition:
		push_error(msg)
		failures += 1

func key(code: Key) -> void:
	var k := InputEventKey.new()
	k.keycode = code
	k.pressed = true
	root.push_input(k,true)
	k.pressed = false
	root.push_input(k,true)

func click(p: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.position = p
	ev.global_position = p
	ev.pressed = true
	root.push_input(ev,true)
	ev.pressed = false
	root.push_input(ev,true)

func run() -> void:
	game = load("res://main.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	await process_frame
	await process_frame
	click(Vector2(401,323))
	check(game.life.place=="home","Clicking the alarm should wake the bear")
	game._process(3.1)
	await process_frame
	key(KEY_E)
	game._process(2.5)
	check(game.life.flags.has("wash"), "E should wash")
	await process_frame
	key(KEY_ESCAPE)
	check(game.paused, "pause")
	key(KEY_ESCAPE)
	key(KEY_E)
	check(game.life.place=="street", "E should take us to the street")
	await process_frame
	await process_frame
	click(Vector2(390,132))
	check(game.auto_action=="cafe", "select café")
	for j in 30: game._process(0.1)
	check(game.life.panel=="cafe", "reach cafe")
	key(KEY_1)
	check(game.life.coins==38,"buy coffee")
	game._process(2.0)
	await process_frame
	var file := "user://test-%d.cfg" % Time.get_ticks_usec()
	check(game.life.store_game(file),"save")
	var other = load("res://scripts/life.gd").new()
	other.load_game(file)
	check(other.coins==38 and other.flags.has("coffee") and other.position == game.life.position and other.panel=="","load")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	game.interact("guide")
	if "--bench" in OS.get_cmdline_user_args():
		await create_timer(0.5).timeout
		var start := Time.get_ticks_msec()
		var frames := 0
		while Time.get_ticks_msec() - start < 4200:
			await process_frame
			frames += 1
		print("Street sample (",root.size,"): ",snappedf(frames*1000.0/(Time.get_ticks_msec()-start),0.1)," fps")
	print("Input + disk save checks finished with ",failures," failures.")
	quit(1 if failures else 0)
