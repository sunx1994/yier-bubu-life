extends SceneTree
## godot --headless --path . --script tests/run.gd
## Drop --headless and add -- --capture to also keep gameplay screenshots under docs.
var game
var capture := false
var failures := 0

func _initialize() -> void:
	start.call_deferred()

func check(condition: bool, msg: String) -> void:
	if not condition:
		failures += 1
		push_error(msg)

func tick(t: float) -> void:
	game._process(t)

func do_action(id: String) -> void:
	game.interact(id)
	tick(3.0)

func go() -> void:
	for i in 110: tick(0.1)

func shot(id: String) -> void:
	if not capture: return
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png("res://docs/"+id+".png") == OK,"Capture "+id)

func start() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	game = load("res://main.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	await shot("morning")
	game.interact("pause")
	game.interact("wake")
	check(game.life.place=="bed", "pause protects the current scene")
	await shot("pause")
	game.interact("pause")
	do_action("wake")
	await shot("home")
	game.interact("wash")
	tick(0.7)
	await shot("wash")
	tick(3)
	check(game.life.needs[2]==98,"washing")
	do_action("breakfast")
	do_action("out")
	check(game.life.place == "street", "travel")
	game.interact("shop1")
	go()
	check(game.life.panel=="cafe","click cafe")
	await shot("cafe")
	do_action("coffee")
	check(game.life.coins==38,"coffee")
	game.interact("cafe")
	do_action("coffee")
	check(game.life.coins==38,"limit one")
	do_action("cancel")
	game.interact("guide")
	for i in 14: tick(0.1)
	await shot("street")
	go()
	check(game.life.place=="office","auto-walk enters office")
	check(not game.life.flags.has("late"),"on-time route")
	await shot("office")
	game.interact("work")
	tick(0.25)
	game.interact("work")
	tick(3)
	check(game.life.work==1, "input during work")
	do_action("lunch")
	do_action("work")
	check(game.life.panel=="boss","boss decision")
	await shot("boss")
	do_action("bonus")
	do_action("work")
	check(game.life.coins==158,"pay and bonus")
	do_action("leave")
	do_action("guide")
	go()
	check(game.life.place=="night","home at night")
	await shot("night")
	do_action("dinner")
	do_action("play")
	do_action("sleep")
	check(game.life.place=="report","day summary")
	await shot("report")
	do_action("next")
	check(game.life.day==2 and game.life.coins==158 and game.life.flags.is_empty() and game.life.place=="bed","next day")
	do_action("snooze")
	do_action("wake")
	do_action("wash")
	do_action("breakfast")
	do_action("out")
	do_action("shop0")
	go()
	do_action("bread")
	do_action("guide")
	go()
	check(game.life.flags.has("late"),"late after extra stop")
	do_action("work")
	do_action("lunch")
	do_action("work")
	do_action("team")
	do_action("work")
	check(game.life.coins==240,"second salary")
	print("BearDay checks finished with ",failures," failures.")
	quit(1 if failures else 0)
