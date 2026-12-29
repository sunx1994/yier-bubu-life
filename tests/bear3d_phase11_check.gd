extends "res://tests/bear3d_phase7_check.gd"
## Real door routes and original till. No teleports or writes to player saves.
const SHOPPING = preload("res://bear3d_phase11.tscn")
var game

func launch() -> void:
	game = SHOPPING.instantiate()
	c = game
	c.testing = true
	c.checkpoint.directory = scratch
	root.add_child(c)
	c.set_process(false)
	s = c.district

func arrive(id: String) -> void:
	c.request(id)
	settle()
	step(0.3)
	check(s.life.time_text()==c.life.clock(),"shared time "+id)

func expect(id: String) -> void:
	check(game.retail_id()==id and game.shops!=null and game.shops.visible and game.shops.cam.current and game.shops.venue==id,"3D "+id)

func reopen() -> void:
	key(KEY_F2)
	var feet := c.room_pos
	var coins := c.life.coins
	await close_game()
	launch()
	await process_frame
	key(KEY_F3)
	step(0.3)
	check(c.room_pos==feet and c.life.coins==coins,"resume at feet and same wallet")

func damaged_slot() -> void:
	# Alter only the test save. No part of a rejected load should replace live state.
	var live := c.life
	var feet := c.room_pos
	var wallet := live.coins
	for key_name in ["mall_floor","paid_cafe","feet"]:
		var file := FileAccess.open(c.save_path,FileAccess.READ)
		var data: Dictionary = file.get_var(false)
		file.close()
		match key_name:
			"mall_floor": data.room.flags.mall_floor = 1
			"paid_cafe": data.room.flags.paid_cafe = 3
			"feet": data.feet = Vector2(2,7)
		file = FileAccess.open(c.save_path,FileAccess.WRITE)
		file.store_var(data)
		file.close()
		key(KEY_F3)
		check(c.life==live and c.room_pos==feet and c.life.coins==wallet,"reject invalid "+key_name)
		key(KEY_F2)

func buy(id: String) -> void:
	arrive(id)
	var coins := c.life.coins
	var cost: int = c.store.cost(c,c.store.selected_id(c.life))
	arrive("cash")
	check(c.life.panel=="take" and c.life.coins==coins,"confirm before charge")
	key(KEY_K)
	check(game.shops.visible and c.life.panel=="take","payment modal blocks room toggle")
	key(KEY_E)
	key(KEY_E)
	settle()
	step(0.2)
	check(c.life.coins==coins-cost,"one debit "+id)

func route() -> void:
	key(KEY_E)
	settle()
	step(0.3)
	check(gated(),"home and isolated slot")
	key(KEY_K)
	arrive("wash")
	arrive("out")
	key(KEY_M)
	key(KEY_3)
	step(19)
	check(c.Doors.nearby(s.life)=="mall","walk to mall from home")
	var curb := s.life.yier.pos
	key(KEY_E)
	step(0.45)
	expect("mall1")
	if not game.shops: return
	var r = game.shops
	check(r.partner.visible==s.life.together,"company follows schedule")
	await shot("mall")
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.position = r.cam.unproject_position(r.Floor.world(Vector2(6,8.25)))
	tap.pressed = true
	c._input(tap)
	settle()
	check(c.room_pos.distance_to(Vector2(6,8.25))<0.14,"projected floor click")
	key(KEY_V)
	key(KEY_K)
	check(not r.visible and c.life.place=="mall","original 2D mall")
	key(KEY_K)
	check(r.visible and not r.overview,"return to follow")
	var start := c.room_pos
	var original: float = c.mall.steering_angle
	r.yaw = PI/2
	c.walk_room(0.08,Vector2.UP)
	check(c.room_pos.x<start.x and is_equal_approx(c.room_pos.y,start.y) and c.mall.steering_angle==original,"camera relative walk, 2D steering restored")
	r.yaw = 0.
	step(0.5)
	await shot("follow")
	key(KEY_V)
	if folder.is_empty():
		arrive("visit_cloth")
	else:
		c.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var tags := c.buttons.filter(func(b): return b.id=="visit_cloth")
		check(tags.size()==1,"one clickable boutique tag")
		if tags.is_empty(): return
		tap.position = tags[0].rect.get_center()
		c._input(tap)
		settle()
		step(0.3)
		check(s.life.time_text()==c.life.clock(),"shared time via tag")
	expect("cloth")
	await shot("cloth")
	await buy("rack2")
	check(c.life.scarf and c.life.coins==34,"permanent scarf")
	await reopen()
	expect("cloth")
	check(c.life.scarf and game.shops.scarf.visible,"scarf restored")
	arrive("shop_exit")
	expect("mall1")
	check(c.room_pos==c.mall.DOORS[0],"return to boutique entrance")
	arrive("es_up")
	expect("mall2")
	check(c.room_pos==c.mall.DOWN,"escalator landing")
	key(KEY_M)
	check(c.life.panel=="directory","directory")
	key(KEY_3)
	settle()
	step(0.3)
	expect("mall3")
	check(c.room_pos==c.mall.LIFT,"lift landing")
	arrive("visit_cinema")
	check(c.life.place=="store" and c.store.kind=="cinema" and not game.shops.visible,"original cinema")
	arrive("shop_exit")
	expect("mall3")
	arrive("visit_cafe")
	expect("cafe")
	await shot("cafe")
	await buy("rack0")
	check(c.life.flags.get("paid_cafe")==0,"paid but not served")
	await reopen()
	expect("cafe")
	check(game.shops.carried.visible,"cold restore cup")
	damaged_slot()
	var wallet := c.life.coins
	var clock := c.life.minutes
	c.request("seat")
	for i in 260:
		if c.animation=="meal": break
		c._process(0.05)
	step(0.3)
	check(game.shops.player.pose_name=="sit","seated at cafe table")
	await shot("latte")
	settle()
	check(c.life.flags.has("coffee") and not c.life.flags.has("paid_cafe") and c.life.minutes==clock+15,"coffee served once")
	arrive("seat")
	check(c.life.coins==wallet and c.life.minutes==clock+15,"no second reward")
	arrive("shop_exit")
	expect("mall3")
	check(c.room_pos==c.mall.DOORS[2],"back on 3F")
	arrive("lift_to1")
	arrive("mall_exit")
	check(c.outdoors and not game.shops.visible and s.life.yier.pos==curb,"back to mall curb")
	for i in [1,2]:
		var id: String = "cafe" if i==1 else "cloth"
		key(KEY_M)
		key(KEY_1+i-1)
		step(20)
		check(c.Doors.nearby(s.life)==id,"street route "+id)
		var door := s.life.yier.pos
		key(KEY_E)
		step(0.3)
		expect(id)
		check(not c.life.flags.has("mall_floor"),"street venue has no mall parent")
		arrive("shop_exit")
		check(c.outdoors and s.life.yier.pos==door,"independent exit "+id)

func gated() -> bool:
	return game.in_kitchen and c.save_path.ends_with("bear_shops_3d_v1.bin") and not FileAccess.file_exists(c.save_path)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name()!="headless":
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	scratch = OS.get_temp_dir().path_join("bear11-"+str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	launch()
	await process_frame
	await route()
	if FileAccess.file_exists(c.save_path): DirAccess.remove_absolute(c.save_path)
	await close_game()
	DirAccess.remove_absolute(scratch)
	print("BEAR_PHASE11 ","PASS" if failures==0 else "FAIL"," / ",checks)
	quit(0 if failures==0 else 1)
