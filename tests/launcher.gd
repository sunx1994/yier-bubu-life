extends SceneTree
## Exercise the project entry, not just either game's scripts. Only temporary saves.
const Life = preload("res://scripts/life.gd")
var app
var folder := ""
var scratch := ""
var classic_path := ""
var modern_path := ""
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("LAUNCHER "+label)

func button(pos: Vector2, which := MOUSE_BUTTON_LEFT, down := true) -> void:
	var e := InputEventMouseButton.new()
	e.position = pos
	e.button_index = which
	e.pressed = down
	root.push_input(e,true)

func key(k: Key) -> void:
	for down in [true,false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.pressed = down
		root.push_input(e,true)

func hold(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func frames(n := 3) -> void:
	for i in n: await process_frame

func shot(label: String) -> void:
	if folder == "": return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png(folder.path_join(label+".png"))==OK,"capture "+label)

func redirect(game: Node) -> void:
	# child_entered_tree precedes _ready and the first call to load_game.
	if game.scene_file_path == "res://main.tscn":
		game.save_path = classic_path
	elif game.scene_file_path == "res://morning.tscn":
		game.slot.path = scratch.path_join("pair.bin")
		game.album = scratch
	else:
		game.checkpoint.directory = scratch

func open_project() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene")
	check(path=="res://launcher.tscn","project entry")
	app = load(path).instantiate()
	app.get_node("Session").child_entered_tree.connect(redirect)
	root.add_child(app)
	await frames()
	check(app.host.get_child_count()==0 and app.sessions==[null,null,null],"no game on chooser")

func primary() -> void:
	await shot("chooser")
	var snapshot := FileAccess.get_file_as_bytes(classic_path)
	button(Vector2(341,362))
	var deadline := Time.get_ticks_msec()+15000
	while not app.morning and Time.get_ticks_msec()<deadline:
		await process_frame
	var duo = app.morning
	check(duo != null and not app.sessions[0] and not app.sessions[1],"left card only loads the pair")
	if not duo: return
	check(duo.scene_file_path=="res://morning.tscn" and duo.life.coins!=137,"fresh pair, classic fixture ignored")
	await frames()
	await shot("duo")
	duo.request("wake_pair")
	await frames()
	key(KEY_F1)
	await frames()
	var elapsed: float = duo.elapsed
	await frames()
	check(app.active==-1 and not duo.is_inside_tree() and duo.elapsed==elapsed,"F1 pauses the pair")
	key(KEY_1)
	await frames()
	check(app.morning==duo and duo.elapsed>elapsed,"key 1 resumes the same pair")
	key(KEY_F4)
	await frames()
	check(app.active==1 and not duo.is_inside_tree(),"pair to independent 3D")
	key(KEY_F4)
	await frames()
	check(app.morning==duo and not app.sessions[0],"F4 restores last 2D edition")
	button(Vector2(52,120))
	await frames()
	check(app.active==-1,"duo menu button")
	key(KEY_ENTER)
	await frames()
	check(app.morning==duo and FileAccess.get_file_as_bytes(classic_path)==snapshot,"Enter resumes pair without classic writes")

	# Verify the embedded 3D camera belongs to the pair, not the separate 3D lab.
	for i in 80: duo._process(.08)
	duo.life.place = "street"
	duo.life.position = Vector2(Life.HOME,334)
	duo.shift.active = true
	duo.breakfast.accompanied = true
	duo.sync_camera()
	duo.request("ride_start")
	deadline = Time.get_ticks_msec()+15000
	while duo.ride and (duo.crossing!="" or duo.curtain>0.) and Time.get_ticks_msec()<deadline:
		duo._process(.08)
		await process_frame
	check(duo.stage!=null and duo.crossing=="","pair can enter embedded 3D")
	if not duo.stage: return
	var camera = duo.stage.camera
	var balance: int = duo.life.coins
	key(KEY_F1)
	await frames()
	check(not camera.is_inside_tree() and not root.get_camera_3d(),"suspend embedded 3D at menu")
	button(Vector2(416,527))
	await frames()
	check(app.morning==duo and camera==root.get_camera_3d() and duo.life.coins==balance,"resume commute with exact camera and fare")
	key(KEY_K)
	for i in 32: duo._process(.08)
	await frames()
	check(duo.stage==null and app.morning==duo and duo.life.place=="street","K returns to the same pair's street")

func exercise() -> void:
	button(Vector2(976,644))
	await frames()
	check(app.active==0 and not app.sessions[1],"click original, no 3D load")
	var old = app.sessions[0]
	if not old: return
	check(old.save_path==classic_path and old.life.coins==137,"load original fixture")
	check(old.scene_file_path=="res://main.tscn","unchanged original entry")
	key(KEY_E)
	await frames()
	var running: float = old.timer
	check(running>0,"wake underway")
	key(KEY_F4)
	await frames()
	var trial = app.sessions[1]
	check(app.active==1 and not old.is_inside_tree() and app.host.get_child_count()==1,"F4 to trial")
	if not trial: return
	check(trial.scene_file_path=="res://bear3d_phase11.tscn","existing 3D entry")
	check(trial.save_path==modern_path and trial.life.coins!=137 and not FileAccess.file_exists(modern_path),"independent save")
	var paused_time: float = old.timer
	key(KEY_E)
	for i in 160:
		if trial.in_kitchen: break
		trial._process(0.05)
	await frames(6)
	# Original wake commits the new room immediately, before its animation ends.
	check(old.timer==paused_time and old.animation=="wake" and old.life.place=="home","inactive 2D frozen")
	check(trial.in_kitchen and trial.kitchen.cam.current,"wake in real 3D home")
	if not trial.in_kitchen: return
	key(KEY_V)
	var cam = trial.kitchen.cam
	var lens: int = trial.kitchen.view
	var feet: Vector3 = trial.kitchen.actors[0].position
	key(KEY_F2)
	await frames()
	check(FileAccess.file_exists(modern_path),"3D F2 writes dedicated file")
	var snapshot := FileAccess.get_file_as_bytes(modern_path)
	var check_old := Life.new()
	check_old.load_game(classic_path)
	check(check_old.coins==137,"F2 did not touch 2D balance")
	await shot("trial")
	button(Vector2(600,326),MOUSE_BUTTON_RIGHT)
	check(trial.kitchen.drag,"start orbit")
	button(Vector2(80,125))
	await frames()
	check(app.active==0 and not trial.is_inside_tree() and not trial.kitchen.drag,"click 2D, no stuck mouse")
	check(root.get_camera_3d()==null and old.timer<paused_time,"no ghost camera, resume 2D")
	for i in 90:
		if old.timer<=0: break
		old._process(0.05)
	await frames(4)
	check(old.life.place=="home" and old.life.coins==137,"original home with original balance")
	old.life.coins = 136
	old.save()
	var old_feet: Vector2 = old.room_pos
	await shot("classic")
	check(FileAccess.get_file_as_bytes(modern_path)==snapshot,"2D did not write 3D")
	var classic_snapshot := FileAccess.get_file_as_bytes(classic_path)
	button(Vector2(21,123))
	await frames()
	check(app.active==-1 and app.host.get_child_count()==0 and old.room_dest.x<0,"home click consumed")
	await shot("resume")
	hold(KEY_W,true)
	key(KEY_2)
	await frames()
	check(app.active==1 and not trial.can_process() and trial.kitchen.actors[0].position==feet,"held W cannot move the other bear")
	hold(KEY_W,false)
	await frames()
	check(trial.can_process(),"release resumes controls")
	check(app.active==1 and root.get_camera_3d()==cam and cam.current,"restore exact camera")
	check(trial.kitchen.actors[0].position==feet and trial.kitchen.view==lens,"same pose and view")
	key(KEY_K)
	await frames()
	check(not trial.in_kitchen and app.active==1,"K only changes the room")
	key(KEY_K)
	await frames()
	check(trial.in_kitchen and app.active==1,"K back to 3D")
	for i in 3:
		key(KEY_F4)
		await frames()
		check(app.active==0 and app.sessions[0]==old and old.life.coins==136,"same 2D instance")
		button(Vector2(80,125))
		await frames()
		check(app.active==1 and app.sessions[1]==trial and root.get_camera_3d()==cam,"same 3D instance")
	await shot("restored")
	# Visit the actual mall. Switching view keeps the same game; switching version
	# leaves the shopping trip parked while the original bear stays at home.
	key(KEY_K)
	for action in ["wash","out"]:
		trial.request(action)
		for i in 450:
			if trial.timer<=0 and trial.room_dest.x<0: break
			trial._process(0.08)
	key(KEY_M)
	key(KEY_3)
	for i in 200: trial._process(0.1)
	key(KEY_E)
	for i in 6: trial._process(0.1)
	check(trial.retail_id()=="mall1" and trial.shops.visible,"real route to 3D mall")
	if not trial.shops: return
	var door: Vector2 = trial.room_pos
	var clock: int = trial.life.minutes
	key(KEY_K)
	await frames()
	check(app.active==1 and not trial.shops.visible and trial.life.place=="mall","original mall view in trial session")
	await shot("mall_flat")
	key(KEY_K)
	await frames()
	check(trial.shops.visible and trial.room_pos==door and trial.life.minutes==clock,"K keeps mall position and clock")
	key(KEY_F4)
	await frames()
	check(old.is_inside_tree() and old.life.place=="home" and old.room_pos==old_feet,"original at home unaffected by mall visit")
	key(KEY_F4)
	await frames()
	check(root.get_camera_3d()==trial.shops.cam and trial.room_pos==door and trial.life.minutes==clock,"F4 resumes active mall camera")
	await shot("mall_3d")
	check(FileAccess.get_file_as_bytes(classic_path)==classic_snapshot,"no writes on switch")
	key(KEY_F1)
	await frames()
	check(app.active==-1 and not old.is_inside_tree() and not trial.is_inside_tree(),"F1 suspends both")
	app.free()
	await open_project()
	button(Vector2(913,318))
	await frames()
	check(app.active==1 and not app.sessions[0],"cold boot 3D only")
	key(KEY_F3)
	await frames()
	check(app.sessions[1].in_kitchen and app.sessions[1].kitchen.view==lens,"3D F3 after restart")
	key(KEY_F1)
	await frames()
	key(KEY_3)
	await frames()
	check(app.active==0 and app.sessions[0].life.coins==136,"2D auto load after restart")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name()!="headless":
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	scratch = OS.get_temp_dir().path_join("bear-entry-"+str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	classic_path = scratch.path_join("bear_day_v1.cfg")
	modern_path = scratch.path_join("bear_shops_3d_v1.bin")
	var fixture := Life.new()
	fixture.coins = 137
	check(fixture.store_game(classic_path),"create fixture")
	await open_project()
	await primary()
	app.free()
	await open_project()
	await exercise()
	app.free()
	await frames()
	for path in [classic_path,modern_path]:
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(scratch)
	print("BEAR_LAUNCHER ", "PASS" if failures==0 else "FAIL", " / ", checks)
	quit(0 if failures==0 else 1)
