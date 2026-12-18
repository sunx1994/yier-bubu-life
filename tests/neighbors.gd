extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var game = load("res://main.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	game.life.place = "street"
	game.life.position=Vector2(1480,334)
	game.sync_camera()
	var npc:Dictionary = game.traffic.walkers[6]
	npc.x=1545
	npc.dir=1.0
	npc.pet=0
	await snap("street-approach",game)
	game.interact("greet")
	for i in 4: game._process(.1)
	game.interact("pause")
	for i in 4: game._process(.1)
	var failed:bool = game.traffic.talking.is_empty() or not game.paused
	game.interact("pause")
	for i in 2: game._process(.1)
	await snap("street-chat",game)
	failed = failed or absf(npc.x-1587)>0.1 or game.life.flags.has("greet")
	for i in 9: game._process(.1)
	failed = failed or not game.life.flags.has("greet") or game.life.needs[3]!=81
	print("Neighbor test: ", not failed)
	quit(1 if failed else 0)
func snap(label,game):
	if not "--capture" in OS.get_cmdline_user_args(): return
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("res://docs/"+label+".jpg",.94)
