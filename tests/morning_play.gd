extends SceneTree
## Actual launcher and live game loop. Pass -- OUTPUT [movie|timing] with --fixed-fps 24
## for the movie, or use timing without a fixed frame rate. Input only, no state injection.
var out: String
var movie := false
var timing := false
var frame := 0
var failures := 0
var app
var game
var previous := 0
var touch := Vector2.ZERO
var pressed_at := -1.0
var overlay: Node2D

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, why: String) -> void:
	if not ok:
		failures += 1
		push_error(why)

func ring() -> void:
	var t := (Time.get_ticks_msec()*.001 if timing else frame/24.)-pressed_at
	if t<.5:
		overlay.draw_circle(touch,9,Color(1,.77,.3,.8-t),true,-1,true)
		overlay.draw_arc(touch,11+43*t,0,TAU,40,Color(1,1,.97,1.-2*t),3,true)

func click(at:Vector2) -> void:
	touch = at
	pressed_at = Time.get_ticks_msec()*.001 if timing else frame/24.
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = at
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		root.push_input(e,true)

func wait_for(seconds: float,label: String) -> void:
	var start := Time.get_ticks_usec()
	var elapsed := 0.
	var count := 0
	var peak := 0.
	while elapsed < seconds:
		overlay.queue_redraw()
		await RenderingServer.frame_post_draw
		if movie:
			var file := out.path_join("clip/frames/%03d.jpg"%frame)
			check(root.get_texture().get_image().save_jpg(file,.968)==OK,"save frame")
		var now := Time.get_ticks_usec()
		if previous != 0: peak = maxf(peak,(now-previous)*.001)
		previous = now
		frame += 1
		count += 1
		elapsed = (now-start)*.000001 if timing else count/24.
	if timing: print(label,"  fps=",snappedf(count/elapsed,.1),"  peak_ms=",snappedf(peak,.1))
	if not timing and not label.is_empty():
		check(root.get_texture().get_image().save_png(out.path_join(label+".png"))==OK,label)
		if is_instance_valid(game): print(frame," ",label," ",game.life.place," ",game.animation," ",game.phase," ",game.bubu," ",game.room_pos)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	out = args[0]
	timing = "timing" in args
	movie = "movie" in args
	var layer := CanvasLayer.new()
	layer.layer = 150
	root.add_child(layer)
	overlay = Node2D.new()
	layer.add_child(overlay)
	overlay.draw.connect(ring)
	if "before" in args:
		var classic = load("res://main.tscn").instantiate()
		classic.testing = true
		root.add_child(classic)
		await wait_for(1.6,"")
		click(Vector2(983,178))
		await wait_for(3.45,"before")
		check(classic.life.place=="home" and classic.life.minutes==455,"original at 07:35")
		classic.free()
		quit(1 if failures else 0)
		return
	app = load("res://launcher.tscn").instantiate()
	root.add_child(app)
	await wait_for(1.25,"entry")
	print("Window ",root.size)
	click(Vector2(416,527))
	await wait_for(1.6,"bed")
	# Fixed-step replays can outrun threaded loading. Keep recording until the bedroom appears.
	var deadline := Time.get_ticks_msec()+12000
	while app.chooser.loading_morning and Time.get_ticks_msec()<deadline:
		await wait_for(.25,"")
	if app.morning and not timing and app.morning.elapsed < .5: await wait_for(.65,"bed")
	game = app.morning
	if not game:
		push_error("Preview failed to launch")
		quit(1)
		return
	check(not app.sessions[0] and not app.sessions[1],"solo session")
	click(Vector2(983,178))
	await wait_for(3.45,"home")
	check(game.available(),"home ready")
	await wait_for(1.25,"idle")
	click(Vector2(581,557))
	await wait_for(1.18,"switch")
	check(game.lead_bubu,"Bubu active")
	var position_before: Vector2 = game.bubu
	var waiting: Vector2 = game.room_pos
	click(game.Flat.screen(Vector2(5.875,3.375)))
	await wait_for(1.35,"step")
	check(game.bubu.distance_to(position_before)>1.9 and game.room_pos==waiting,"Bubu moves alone")
	click(game.Flat.screen(game.room_pos)-Vector2(0,69))
	await wait_for(1.25,"ask")
	check(game.phase==game.Phase.ASK,"offer")
	click(Vector2(577,555))
	await wait_for(.87,"walk")
	await wait_for(1.46,"turn")
	await wait_for(1.05,"hug")
	check(game.phase==game.Phase.HUG,"contact")
	await wait_for(2.5,"release")
	check(game.available() and game.phase==game.Phase.FREE,"released")
	click(Vector2(473,558))
	await wait_for(1.25,"yier")
	check(not game.lead_bubu,"Yier active")
	click(Vector2(279,341))
	await wait_for(1.8,"bathroom")
	await wait_for(2.32,"wash")
	await wait_for(1.92,"washed")
	check(game.life.flags.has("wash"),"wash with original rules")
	click(Vector2(576,144))
	await wait_for(3.9,"outside")
	check(game.life.place=="street" and game.life.minutes==470 and game.life.coins==50,"leave home")
	print("frames=",frame," failures=",failures)
	click(Vector2(52,120))
	await process_frame
	await process_frame
	check(not app.morning and app.active==-1,"close trial")
	app.free()
	quit(1 if failures else 0)
