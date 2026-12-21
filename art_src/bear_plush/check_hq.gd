extends SceneTree
# In-game checks for all three jobs and a shared lunch, with all accessories enabled.
var game
var dst:=OS.get_cmdline_user_args()[0]
func _initialize() -> void:
	run.call_deferred()
func snap(name:String) -> void:
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	var result:=img.save_png(dst.path_join(name+".png"))
	assert(result==OK)
func reach(id:String) -> void:
	game.request(id)
	for j in 300:
		if game.room_dest.x<0: return
		game._process(1./24.)
	assert(false, "Walk timeout "+id)
func load_office(job:int) -> void:
	game=load("res://main.tscn").instantiate()
	game.testing=true
	var l=game.life
	l.place="office"
	l.job=job
	l.day=13
	l.minutes=532
	l.needs=[84,95,95,58,80]
	l.coat=true
	l.scarf=true
	l.hat=true
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await process_frame
	game._process(1.)
func check_layers() -> void:
	assert(game.PlushOutfits.LAYERS.size()==107)
	for pose in game.PlushOutfits.LAYERS:
		assert(game.PlushOutfits.LAYERS[pose].size()==3)
		for r in game.PlushOutfits.LAYERS[pose]:
			if r.is_empty():continue
			var sheet:Texture2D=game.tex("wear/"+r[0])
			assert(r[1]+r[5]<=sheet.get_width() and r[2]+r[6]<=sheet.get_height(),pose)
		if pose.begins_with("close/"):continue
		var frame:Texture2D=game.tex(pose)
		assert(frame.get_size()==Vector2(320,320),pose)
	print("107 pose and garment entries passed")
func run() -> void:
	for job in 3:
		await load_office(job)
		if job==0: check_layers()
		var l=game.life
		await snap("arrival_%d"%job)
		reach("work")
		assert(game.animation=="work")
		for j in 74:
			if j in [10,23,39]:await snap("work_%d_%d"%[job,j])
			game._process(1./24.)
		assert(l.work==1)
		if job==1:
			game.request("pal2")
			assert(l.panel=="pal")
			var key:=InputEventKey.new()
			key.keycode=KEY_3
			key.pressed=true
			game._input(key)
			# The invitation starts with walking over to the colleague.
			for i in 150:
				if game.room_action=="meal_pair":break
				game._process(1./24.)
			assert(game.room_action=="meal_pair")
			for i in 250:
				if game.pending=="invite": break
				game._process(1./24.)
			assert(game.pending=="invite" and game.animation=="lunch")
			for i in 100:
				if i in [42,50,66]:await snap("shared_%d"%i)
				game._process(1./24.)
			assert(l.flags.get("lunch_pal")==2 and l.flags.has("lunch"))
		root.remove_child(game)
		game.free()
	print("Three jobs, optional clothes, shared lunch and settlement passed")
	quit()
