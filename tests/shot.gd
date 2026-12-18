extends SceneTree
## Test the animation and payout boundary without ever reading or writing a player's save.
## For an optional capture use -- --frames /some/empty/directory with a graphical Godot session.
var game
var cursor := 0
var dest := ""
var failed := 0
func _initialize() -> void:
	start.call_deferred()

func verify(ok: bool, msg: String) -> void:
	if not ok:
		push_error(msg)
		failed += 1

func frames(n: int) -> void:
	for i in n:
		if dest != "":
			game.queue_redraw()
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			verify(img.save_jpg(dest.path_join("%04d.jpg" % cursor),0.975)==OK,"write frame")
		game._process(1.0/24.0)
		cursor += 1

func reach(id:String) -> void:
	game.request(id)
	for i in 100:
		if game.room_dest.x<0: return
		game._process(.1)

func perform(id:String) -> void:
	reach(id)
	game._process(7.)

func start() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() == 2 and args[0] == "--frames": dest = args[1]
	game = load("res://main.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	await frames(8)
	game.interact("wake")
	await frames(76)
	verify(game.life.place=="home" and game.animation=="","wake")
	game.interact("wash")
	game._process(2)
	game.interact("out")
	game._process(1)
	game.interact("guide")
	for i in 100:
		game._process(0.1)
		if game.life.place=="lobby": break
	perform("lift")
	await frames(32)
	var previous := int(game.life.minutes)
	reach("work")
	verify(game.acting.frames.size()==24,"24 workstation poses")
	await frames(24)
	verify(game.displayed[1] < game.life.needs[1] and game.life.minutes==previous, "HUD previews the cost, no early commit")
	game.interact("pause")
	var left: float = game.timer
	game._process(3.0)
	verify(game.timer==left,"pause keeps time")
	game.interact("pause")
	game.interact("work")
	await frames(57)
	verify(game.life.work==1 and game.life.minutes==previous+155,"exactly one transaction")
	perform("lunch")
	perform("meeting")
	perform("work")
	perform("director")
	perform("team")
	perform("work")
	var salary := int(game.life.coins)
	game.interact("work")
	verify(game.timer == 0 and game.life.work == 3 and game.life.coins == salary,"no fourth shift or double pay")
	reach("leave")
	verify(game.acting.frames.is_empty(), "release close-up on exit")
	game._process(1)
	game.interact("guide")
	for i in 110: game._process(0.1)
	verify(game.life.place=="night","go home")
	if not game.approach("sleep"): game.interact("sleep")
	for i in 40:
		if game.animation=="sleep": break
		game._process(0.1)
	verify(game.animation=="sleep","at bedside")
	await frames(42)
	game._process(0.1)
	verify(game.life.place=="report","day ends after landing")
	print("Work shot checks finished with ",failed," failures. Frames ",cursor)
	quit(1 if failed else 0)
