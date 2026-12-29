extends "res://tests/morning_moving_play.gd"
## Use a copy of Q's after.bin and photos/ in OUT. Actual mouse and key events.
## Godot --disable-render-loop --fixed-fps 24 -s tests/morning_corners_play.gd -- OUT movie force
func place_gift(id:String,point:Vector2,label:String,valid:=true) -> bool:
	var s = game.draft
	var editor = s.editor
	var start := Vector2(77+210*Plan.GIFTS.find(id),640)
	var offset := Vector2.ZERO if id=="rug" else Vector2(0,-40)
	var end:Vector2 = editor.view()*(game.flat.screen(point)+offset)
	check(game.button_id(start)=="nest_tray_"+id,"card "+id)
	if failures: return false
	mouse_button(start,true)
	await wait_for(.22,"")
	for i in 29:
		var m := InputEventMouseMotion.new()
		m.position = start.lerp(end,smoothstep(0.,28.,i))
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(m,true)
		await wait_for(.01,"")
	print(frame," ",id," ",editor.target," ",editor.warning)
	await wait_for(.77,label+"_drag")
	check(editor.held==id and editor.target==point and (editor.warning=="")==valid,"position "+label)
	mouse_button(end,false)
	await wait_for(.83,label)
	check((s.points.get(id)==point)==valid,"accepted "+label)
	return failures==0

func floor_walk(goal:Vector2,label:String) -> bool:
	var pos:Vector2 = game.flat.camera*game.flat.screen(goal)
	check(game.button_id(pos)=="","clear floor "+label)
	if failures: return false
	click(pos)
	for i in 260:
		await wait_for(.01,"")
		var feet:Vector2 = game.bubu if game.lead_bubu else game.room_pos
		if feet.distance_to(goal)<.1:
			await wait_for(.6,label)
			return true
	check(false,"walk "+label+" "+str([game.room_pos,game.bubu]))
	return false

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("after.bin")
	press(KEY_F3)
	await wait_for(2.4,"load")
	var l = game.life
	var clock:int = l.minutes
	var money:int = l.coins
	check(l.day==7 and l.place=="night" and game.nest.complete(),"Sunday checkpoint")
	if failures or not await buttons("terrace_swap"): return
	await wait_for(.95,"")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.21,"before")
	if not await buttons("nest_open"): return
	for i in 230:
		if game.draft: break
		await wait_for(.01,"")
	await wait_for(1.92,"book")
	if not await buttons("nest_board"): return
	await wait_for(.53,"")
	if not await buttons("nest_gifts"): return
	await wait_for(1.41,"gifts")
	if not await place_gift("cart",Vector2(3,7),"blocked",false): return
	if not await place_gift("rug",Vector2(17.5,6.5),"rug"): return
	if not await buttons("nest_color_rug_0"): return
	await wait_for(.79,"mint")
	if not await place_gift("cart",Vector2(18.25,4.5),"tea"): return
	if not await place_gift("tulip",Vector2(18.5,8.25),"flowers"): return
	if not await place_gift("cloud",Vector2(9.75,7.5),"cloud"): return
	if not await buttons("nest_color_cloud_2"): return
	await wait_for(.84,"pink")
	if not await buttons("nest_store_tulip"): return
	await wait_for(.68,"stored")
	if not await buttons("nest_undo"): return
	await wait_for(.8,"undo")
	if not await buttons("nest_light"): return
	await wait_for(1.64,"night")
	if not await buttons("nest_review"): return
	await wait_for(1.14,"review")
	if not await buttons("nest_compare"): return
	await wait_for(1.21,"old")
	if not await buttons("nest_compare"): return
	await wait_for(1.62,"new")
	if not await buttons("nest_edit"): return
	if not await buttons("nest_light"): return
	await wait_for(1.14,"day")
	if not await buttons("nest_review"): return
	await wait_for(1.16,"preview")
	if not await buttons("nest_yes"): return
	await wait_for(1.46,"done")
	if not await buttons("nest_back"): return
	await wait_for(1.,"after")
	check(l.coins==money and l.minutes==clock and game.flat.positions.size()==4,"no charge or clock effect")
	game.slot.path = out.path_join("decorated.bin")
	press(KEY_F2)
	await wait_for(.81,"save")
	press(KEY_F3)
	await wait_for(1.19,"load_back")
	check(game.flat.positions.size()==4 and game.nest.tones=={"rug":0,"cloud":2},"restored choices")
	if not await floor_walk(Vector2(17,6.5),"one"): return
	if not await buttons("to_bubu"): return
	if not await floor_walk(Vector2(18.125,6.5),"both"): return
	if not await buttons("terrace_camera"): return
	await wait_for(1.55,"balcony")
	if not await buttons("greet_pair"): return
	if not await buttons("embrace"): return
	await wait_for(1.32,"hug")
	await wait_for(2.76,"home")
	movie = false
	print("CORNERS PLAY ",frame," frames at ",game.life.clock())
