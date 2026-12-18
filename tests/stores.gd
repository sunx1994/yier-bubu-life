extends SceneTree
## Real hit targets, pedestrian movement and playback. Optional -- --shots or
## -- --capture with a 1280×720 window. No personal save is read or written.
var game
var film:=false
var shots:=false
var frame:=0
var failures:=0

func _initialize() -> void: start.call_deferred()
func check(ok:bool,what:String) -> void:
	if not ok:
		failures+=1
		push_error(what)

func tick(count:int) -> void:
	for i in count:
		game._process(1./24.)
		game.mouse=Vector2.ZERO
		if film and failures==0:
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_jpg("res://frames/%04d.jpg"%frame,.956)==OK,"encode")
		frame+=1

func click(id:String) -> void:
	if not shots and not film:
		game.request(id)
		return
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	for b in game.buttons:
		if b.id!=id: continue
		var p:Vector2=b.rect.get_center()
		if game.button_id(p)!=id: continue
		var e:=InputEventMouseButton.new()
		e.position=p
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=true
		game._input(e)
		return
	check(false,"No live button for "+id+" in "+game.life.place+" "+game.life.panel)

func snap(label:String) -> void:
	if not shots: return
	game.queue_redraw()
	game.mouse=Vector2.ZERO
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://docs/shops-"+label+".png")==OK,label)

func finish() -> void:
	for j in 900:
		if game.room_dest.x<0 and not game.has_route and game.timer<=0 and not game.store.waiting: return
		await tick(1)
	check(false,"stuck at "+str(game.room_pos)+" heading to "+str(game.room_dest))

func visit(id:String) -> void:
	await click(id)
	await finish()

func start() -> void:
	film="--capture" in OS.get_cmdline_user_args()
	shots="--shots" in OS.get_cmdline_user_args()
	if film:
		DirAccess.make_dir_recursive_absolute("res://frames")
		FileAccess.open("res://frames/.gdignore",FileAccess.WRITE).close()
	DirAccess.make_dir_recursive_absolute("res://docs")
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	var l=game.life
	l.place="street"
	l.position=Vector2(1210,-555)
	l.flags.off=true
	l.minutes=1056
	l.coins=181
	l.day=13
	l.bonds={"2":32,"4":48,"0":57}
	l.coat=true
	l.hat=true
	l.scarf=true
	game.sync_camera()
	await process_frame
	await tick(14)
	await click("books")
	await tick(28)
	await snap("invite")
	await click("invite_4")
	check(game.has_route and l.flags.get("partner")==4,"route with colleague")
	await tick(31)
	await snap("walk")
	await finish()
	await tick(23)
	await snap("books")
	await click("rack1")
	await tick(19)
	await snap("browse")
	await finish()
	await tick(33)
	await snap("titles")
	await click("pick0")
	await tick(19)
	await click("seat")
	for j in 220:
		if game.animation=="sit_read": break
		await tick(1)
	await tick(24)
	await snap("seated")
	await finish()
	check(l.panel=="reader","book opens at chair")
	await tick(46)
	await snap("read")
	await click("turn")
	await tick(47)
	await click("turn")
	await tick(22)
	check(l.bonds["4"]==56 and l.flags.has("books"),"joint reading")
	await visit("cash")
	await tick(21)
	await snap("checkout")
	await visit("pick0")
	await tick(12)
	await visit("shop_exit")
	check(l.library==[2] and l.place=="street","buy and leave")
	await tick(10)
	await click("atlas")
	await tick(23)
	await snap("map")
	await click("pin_cinema")
	await tick(72)
	await snap("pair")
	await finish()
	await tick(22)
	await snap("cinema")
	await visit("cash")
	await tick(38)
	await snap("tickets")
	await visit("pick1")
	await tick(12)
	await visit("verify")
	await tick(9)
	await snap("gate")
	await click("seat")
	for j in 240:
		if game.animation=="show": break
		await tick(1)
	check(game.animation=="show","screening")
	await tick(13)
	await snap("screen")
	await tick(112)
	await snap("film")
	await finish()
	await tick(27)
	await snap("end")
	check(l.coins==160 and l.flags.has("cinema") and l.bonds["4"]==56,"once per outing")
	print("Tour frames: ",frame)
	film=false
	if shots and failures==0:
		await visit("shop_exit")
		for shop in ["cafe","gallery","record","mart","cloth","flower","snackbar","bakery","restaurant"]:
			await click("atlas")
			await visit("pin_"+game.store.Catalog.DOORS.find_key(shop))
			await tick(16)
			await snap(shop)
			if shop=="cafe":
				await visit("rack0")
				await visit("cash")
				await visit("pick0")
				await click("seat")
				for j in 180:
					if game.animation=="meal": break
					await tick(1)
				await tick(36)
				await snap("meal")
				await finish()
			elif shop in ["gallery","mart"]:
				await visit("rack2")
				await snap(shop+"-menu")
				await click("close_shop")
			await visit("shop_exit")
		await click("atlas")
		await visit("pin_guide")
		check(l.place=="night","return home")
		await visit("read")
		await snap("library")
		await click("pick0")
		await snap("home-book")
	print("Shop tour finished with ",failures," failures.")
	quit(1 if failures else 0)
