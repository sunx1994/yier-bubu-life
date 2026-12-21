extends SceneTree
# Capture the live viewport. The testing flag bypasses all user save reads/writes.
var game
var dst:=OS.get_cmdline_user_args()[0]
var movie:=OS.get_cmdline_user_args()[1]=="full"
var count:=0
var log_file: FileAccess
func _initialize() -> void:
	run.call_deferred()

func snap(label:String) -> void:
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	assert(im.get_size()==Vector2i(1280,720))
	assert(im.save_png(dst.path_join(label+".png"))==OK)

func tick() -> void:
	game._process(1./24.)
	game.mouse=Vector2.ZERO
	if movie:
		await snap("%05d"%count)
	log_file.store_line("%d,%s,%.4f,%s,%.3f,%.3f,%s,%s"%[count,game.animation,game.timer,game.life.place,game.room_pos.x,game.room_pos.y,game.life.work,game.life.minutes])
	count+=1

func approach(id:String) -> void:
	game.request(id)
	for n in 200:
		if game.room_dest.x<0: return
		game._process(.1)
	assert(false,id)

func scene(id:String, shots:Dictionary) -> void:
	game.request(id)
	for j in 250:
		if game.animation==id: break
		if j==9: await snap(id+"_walk")
		await tick()
	assert(game.animation==id,id)
	print("start ",id," ",count)
	for j in 155:
		if game.animation!=id: break
		if shots.has(j):
			await snap(shots[j])
			if j in [11,22]:
				game.life.hat=true
				game.life.scarf=true
				game.life.coat=true
				await snap(shots[j]+"_wear")
				game.life.hat=false
				game.life.scarf=false
				game.life.coat=false
		await tick()
	print("end ",id," ",count)

func run() -> void:
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	await snap("bed")
	game.interact("wake")
	game._process(3.1)
	await snap("home")
	game.interact("wash")
	game._process(2.)
	game.interact("out")
	game._process(1.)
	game.interact("guide")
	for i in 150:
		game._process(.1)
		if i==13: await snap("street")
		if game.life.place=="lobby":break
	approach("lift")
	game._process(7.)
	assert(game.life.place=="office")
	game._process(1.)
	log_file=FileAccess.open(dst.path_join("ticks.csv"),FileAccess.WRITE)
	await snap("floor")
	for i in 8: await tick()
	await scene("work",{11:"wide",19:"close_1",22:"close_2",35:"close_3",39:"read",48:"close_4",61:"last_tap",65:"wide_end"})
	assert(game.life.work==1)
	for i in 10: await tick()
	await scene("lunch",{11:"bowl",22:"lunch",33:"taste",42:"finish"})
	assert(game.life.flags.has("lunch"))
	for i in 12: await tick()
	await snap("after_lunch")
	log_file.close()
	print("Grok Game: ",count," ticks at 24 fps. Work and lunch completed.")
	quit()
