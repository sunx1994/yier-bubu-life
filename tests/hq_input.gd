extends SceneTree
# Real mouse and keyboard events for a complete on-time shift. Graphical Godot only.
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

func finish() -> void:
	for i in 200:
		game._process(.1)
		if game.room_dest.x<0 and game.timer<=0 and not game.has_route: break
	game.mouse=Vector2.ZERO
	await RenderingServer.frame_post_draw

func press(id:String) -> void:
	check(game.suggested()==id,"Expected "+id+", got "+game.suggested())
	key(KEY_E)
	await finish()

func run() -> void:
	game=load("res://main.tscn").instantiate()
	game.testing=true
	var l=game.life
	l.job=2
	l.rank=1
	l.raised=1
	l.coat=true
	l.scarf=true
	l.hat=true
	root.add_child(game)
	game.set_process(false)
	await finish()
	await press("wake")
	await press("wash")
	click(Vector2(284,271))
	await finish()
	await press("out")
	await press("guide")
	check(l.place=="lobby","street to lobby")
	click(Vector2(803,201))
	await finish()
	check(l.place=="office" and l.flags.get("lift_wait")==0 and not l.flags.has("late"),"no queue on time")
	var before: int = l.coins
	click(Vector2(975,454))
	check(game.room_action=="work" and l.work==0,"walk to editor desk")
	await finish()
	check(l.work==1,"first assignment")
	click(Vector2(796,287))
	await finish()
	check(l.flags.has("lunch"),"lunch in pantry")
	click(Vector2(230,218))
	await finish()
	check(l.flags.has("meeting"),"meeting in conference room")
	await press("work")
	check(l.panel=="" and l.office_task()=="director","wait to talk")
	click(Vector2(1050,202))
	await finish()
	check(l.panel=="boss","boss choice")
	key(KEY_1)
	check(l.office_task()=="bonus" and not l.flags.has("bonus"),"walk before overtime")
	game.walk_room(.1,Vector2.DOWN)
	check(game.room_action=="","interrupt")
	var file := "user://hq-test-%d.cfg" % Time.get_ticks_usec()
	l.flags.office_feet=game.room_pos
	check(l.store_game(file),"private save")
	var another=game.Life.new()
	another.load_game(file)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	game.life=another
	l=another
	game.sync_camera()
	check(l.office_task()=="bonus" and l.coat and l.scarf and l.hat,"resume assignment")
	await press("bonus")
	if game.suggested()=="rest": await press("rest")
	await press("work")
	check(l.work==3 and l.coins==before+l.salary_base()+20 and not l.flags.has("team"),"editor salary")
	await press("leave")
	check(l.place=="street" and l.flags.has("off"),"leave")
	print("On-time shift + real input: ",failures," failures. Day ",l.day,", coins ",l.coins,".")
	quit(1 if failures else 0)
