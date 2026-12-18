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

func click_spot(id: String) -> void:
	# Read the live hit rectangles after the scene has redrawn.
	await process_frame
	await process_frame
	for button in game.buttons:
		if button.id!=id: continue
		var p: Vector2 = button.rect.get_center()
		if game.button_id(p)!=id: continue
		click(p)
		check(game.room_action==id,"click starts walking to "+id)
		for i in 220:
			if game.room_action=="" and game.timer<=0: break
			game._process(.1)
		return
	check(false,"missing clickable shop spot "+id)

func run() -> void:
	game = load("res://main.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	await process_frame
	await process_frame
	click(game.get_node("BedroomLayout/Alarm").position)
	check(game.life.place=="home","Clicking the alarm should wake the bear")
	game._process(3.1)
	await process_frame
	key(KEY_E)
	for i in 75: game._process(.1)
	check(game.life.flags.has("wash"), "E should wash")
	await process_frame
	key(KEY_ESCAPE)
	check(game.paused, "pause")
	key(KEY_ESCAPE)
	key(KEY_E)
	for i in 45: game._process(.1)
	check(game.life.place=="street", "E should take us to the street")
	await process_frame
	await process_frame
	click(Vector2(game.Life.CAFES[1]-game.camera_x,136-game.camera_y))
	check(game.auto_action=="door_cafe", "select café")
	for j in 60:
		if game.life.place=="store": break
		game._process(.1)
	check(game.life.place=="store" and game.store.kind=="cafe" and game.life.panel=="","reach cafe")
	await click_spot("rack0")
	check(game.store.selected_id(game.life)=="coffee","select coffee from the display")
	await click_spot("cash")
	check(game.life.panel=="take" and game.life.coins==50,"confirm coffee at checkout")
	key(KEY_1)
	check(game.timer>0 and game.life.coins==50,"start payment")
	for i in 22: game._process(.1)
	check(game.life.coins==50 and game.timer>0,"brew before handoff")
	for i in 52: game._process(.1)
	check(game.life.coins==38,"buy coffee")
	await click_spot("seat")
	check(game.life.flags.has("coffee"),"drink at the table")
	await click_spot("shop_exit")
	check(game.life.place=="street","return to the street")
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
