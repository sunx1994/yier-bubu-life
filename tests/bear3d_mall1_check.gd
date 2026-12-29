extends "res://tests/bear3d_phase7_check.gd"
## All shots use the actual game viewport. No post-processing or asset substitution.
const DEMO = preload("res://bear3d_mall1.tscn")
var game

func pointer(button: MouseButton,at: Vector2,down := true) -> void:
	var event := InputEventMouseButton.new()
	event.position = at
	event.button_index = button
	event.pressed = down
	game._input(event)

func drag(by: Vector2,pan := false) -> void:
	var at := Vector2(640,360)
	pointer(MOUSE_BUTTON_RIGHT,at)
	var event := InputEventMouseMotion.new()
	event.position = at+by
	event.relative = by
	event.shift_pressed = pan
	game._input(event)
	pointer(MOUSE_BUTTON_RIGHT,event.position,false)

func compare_frames() -> void:
	if folder.is_empty(): return
	var before := Image.load_from_file(folder.path_join("original.png"))
	var after := Image.load_from_file(folder.path_join("realtime.png"))
	var size := before.get_size()
	var sheet := Image.create(size.x*2,size.y,false,before.get_format())
	sheet.blit_rect(before,Rect2i(Vector2i.ZERO,size),Vector2i.ZERO)
	sheet.blit_rect(after,Rect2i(Vector2i.ZERO,size),Vector2i(size.x,0))
	check(sheet.save_png(folder.path_join("compare.png"))==OK,"side by side")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name()!="headless":
		folder = args[0]
		DirAccess.make_dir_recursive_absolute(folder)
	scratch = OS.get_temp_dir().path_join("mall1-"+str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(scratch)
	var msaa := root.msaa_3d
	game = DEMO.instantiate()
	c = game
	c.testing = true
	c.checkpoint.directory = scratch
	root.add_child(c)
	c.set_process(false)
	s = c.district
	await process_frame
	step(0.4)
	var r = game.shops
	var hall = r.suite.atrium
	check(c.save_path==scratch.path_join("bear_mall1_demo_v1.bin"),"preview slot")
	check(game.retail_id()=="mall1" and r.visible and r.cam.current,"playable preview")
	check(hall.get_child(0).find_children("*","MeshInstance3D",true,false).size()==9,"nine Blender groups")
	check(hall.people.line.size()==c.mall.guests.patrons.size() and not hall.people.line.is_empty(),"all active 1F visitors")
	for i in hall.people.line.size():
		var p: Vector3 = hall.people.line[i].global_position
		check(Vector2(p.x,p.z).distance_to(c.mall.guests.patrons[i].feet*r.Floor.SCALE)<0.005,"visitor at actual floor coordinates")
	for pos in c.mall.spots.values():
		var at: Vector2 = r.cam.unproject_position(r.Floor.world(pos))
		check(at.distance_to(c.mall.Plan.screen(pos))<0.15,"original projection "+str(pos))
		check(r.floor_at(at).distance_to(pos)<0.005,"ground pick "+str(pos))
	var feet := c.room_pos
	var money := c.life.coins
	await shot("play")
	key(KEY_H)
	await shot("realtime")
	key(KEY_K)
	check(not r.visible and root.msaa_3d==msaa,"original view restored")
	await shot("original")
	compare_frames()
	key(KEY_H)
	c.note_time = 0.
	await shot("classic")
	key(KEY_K)
	key(KEY_H)
	check(c.room_pos==feet and c.life.coins==money and r.visible,"K keeps state")
	drag(Vector2(-59,-18))
	pointer(MOUSE_BUTTON_WHEEL_DOWN,Vector2(640,360))
	check(hall.azimuth>0.45,"orbit via right mouse")
	await shot("orbit")
	key(KEY_R)
	drag(Vector2(76,-53))
	var focus := Vector2(640,353)
	var point: Vector2 = r.floor_at(focus)
	for i in 5: pointer(MOUSE_BUTTON_WHEEL_UP,focus)
	check(r.floor_at(focus).distance_to(point)<0.004,"cursor zoom anchor")
	await shot("garden")
	drag(Vector2(175,108),true)
	check(r.floor_at(focus+Vector2(175,108)).distance_to(point)<0.004,"pan via shift drag")
	await shot("window")
	key(KEY_R)
	check(hall.original_angle(),"restore Blender camera")
	key(KEY_V)
	check(not r.overview and r.cam.projection==Camera3D.PROJECTION_PERSPECTIVE,"follow")
	drag(Vector2(-43,-36))
	await shot("follow")
	key(KEY_R)
	drag(Vector2(-84,16))
	var walk := Vector2(6,8.25)
	pointer(MOUSE_BUTTON_LEFT,r.cam.unproject_position(r.Floor.world(walk)))
	settle()
	check(c.room_pos.distance_to(walk)<0.14,"click to walk in orbit")
	key(KEY_R)
	key(KEY_H)
	act("visit_cloth")
	step(0.3)
	check(game.retail_id()=="cloth" and not game.clean_atrium and not r.suite.atrium and root.msaa_3d==msaa,"boutique unaffected")
	act("shop_exit")
	step(0.3)
	check(r.suite.atrium!=null and c.room_pos==c.mall.DOORS[0],"return at original door")
	act("es_up")
	step(0.3)
	check(r.venue=="mall2" and not r.suite.atrium,"other floor intact")
	act("es_down")
	step(0.3)
	check(r.venue=="mall1" and r.suite.atrium!=null,"return from upstairs")
	act("mall_exit")
	step(0.3)
	check(c.outdoors and c.Doors.nearby(s.life)=="mall","actual mall curb")
	await close_game()
	check(root.msaa_3d==msaa,"restore viewport on exit")
	DirAccess.remove_absolute(scratch)
	print("MALL1 ","PASS" if failures==0 else "FAIL"," / ",checks)
	quit(0 if failures==0 else 1)
