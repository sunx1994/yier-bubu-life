extends "res://tests/morning_play.gd"
## Capture real launcher input. No state changes, teleportation or direct game calls.
func tap(at: Vector2, id: String) -> void:
	var actual: String = game.button_id(at)
	check(actual==id,"expected "+id+" but clicked "+actual+" at "+str(at))
	click(at)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	out = args[0]
	timing = "timing" in args
	var layer := CanvasLayer.new()
	layer.layer = 150
	root.add_child(layer)
	overlay = Node2D.new()
	layer.add_child(overlay)
	overlay.draw.connect(ring)
	app = load("res://launcher.tscn").instantiate()
	root.add_child(app)
	await wait_for(.9,"entry")
	click(Vector2(416,527))
	await wait_for(.65,"")
	var deadline := Time.get_ticks_msec()+15000
	while app.chooser.loading_morning and Time.get_ticks_msec()<deadline:
		await wait_for(.2,"")
	game = app.morning
	if not game:
		push_error("load failed")
		quit(1)
		return
	frame = 0
	pressed_at = -1.
	movie = "movie" in args
	await wait_for(1.,"start")
	tap(Vector2(638,204),"wake_pair")
	await wait_for(1.34,"wake")
	await wait_for(2.38,"ready")
	tap(Vector2(279,341),"wash")
	await wait_for(6.1,"wash")
	check(game.life.flags.has("wash"),"washed")
	tap(Vector2(581,557),"to_bubu")
	await wait_for(.87,"switch")
	tap(Vector2(195,111),"fridge")
	await wait_for(2.55,"open")
	check(game.flat.door_open,"fridge open")
	tap(Vector2(1140,645),"take_egg")
	await wait_for(1.,"egg")
	tap(game.Flat.screen(game.room_pos)-Vector2(0,68),"greet_pair")
	await wait_for(.96,"offer")
	tap(Vector2(564,553),"accept_egg")
	await wait_for(2.78,"pass")
	await wait_for(1.46,"hand")
	check(game.Flat.ingredient(game.life)=="hand" and not game.lead_bubu,"transfer")
	tap(Vector2(352,132),"prep")
	await wait_for(.96,"board")
	tap(Vector2(443,128),"stove")
	await wait_for(3.51,"cooked")
	tap(Vector2(286,227),"breakfast")
	await wait_for(1.13,"invite")
	tap(Vector2(564,553),"share_meal")
	await wait_for(2.9,"meal")
	check(game.breakfast.sharing and game.animation=="breakfast","together at table")
	await wait_for(3.36,"fed")
	check(game.life.flags.has("breakfast") and game.life.minutes==500,"08:20 after breakfast")
	tap(Vector2(576,144),"out")
	await wait_for(1.65,"door")
	tap(Vector2(564,553),"leave_pair")
	await wait_for(3.58,"street")
	check(game.life.place=="street" and game.breakfast.accompanied and game.life.coins==50,"outside together")
	click(Vector2(52,120))
	await process_frame
	await process_frame
	check(not app.morning and app.active==-1,"F1 exit")
	print("BREAKFAST frames=",frame," failures=",failures)
	app.free()
	quit(1 if failures else 0)
