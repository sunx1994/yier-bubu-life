extends "res://tests/morning_diary_play.gd"
## Copy Q's after.bin and photos/ to a disposable OUT directory. Replay via
## Godot --disable-render-loop --fixed-fps 24 -s tests/morning_moving_play.gd -- OUT movie force
const Plan = preload("res://scripts/morning/moving/plan.gd")

func mouse_button(at:Vector2,down:bool) -> void:
	touch = at
	pressed_at = frame/24.
	var e := InputEventMouseButton.new()
	e.position = at
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	root.push_input(e,true)

func drag(id:String,end:Vector2,label:String,where:="") -> bool:
	var s = game.draft
	var editor = s.editor
	var cam:Transform2D = editor.view()
	var from:Vector2
	var to:Vector2
	if where!="":
		from = cam*game.flat.perch_at(id,s.points,true)
		to = cam*game.flat.perch_at(where,s.points,true)
		id = "toy_"+id
	else:
		var offset := Vector2(16,-38) if id=="shelf" else Vector2(0,-55)
		from = cam*(game.flat.screen(Plan.point(id,s.points,s.swap))+offset)
		to = cam*(game.flat.screen(end)+offset)
	check(game.button_id(from)=="nest_grab_"+id,"grab %s found %s"%[id,game.button_id(from)])
	if failures: return false
	mouse_button(from,true)
	await wait_for(.26,"")
	for i in 31:
		var m := InputEventMouseMotion.new()
		m.position = from.lerp(to,smoothstep(0.,30.,i))
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(m,true)
		await wait_for(.01,"")
	print(label," ",editor.target," ",editor.warning)
	await wait_for(1.13,label)
	check(editor.held==id and (editor.warning!="")==(label=="red"),"validity "+label)
	mouse_button(to,false)
	await wait_for(.83,label+"_drop")
	return failures==0

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("after.bin")
	press(KEY_F3)
	await wait_for(3.3,"load")
	var l = game.life
	var clock:int = l.minutes
	var money:int = l.coins
	check(l.day==7 and l.place=="night" and game.nest.complete(),"Q checkpoint")
	if failures: return
	if not await buttons("terrace_swap"): return
	await wait_for(1.2,"")
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(1.3,"before")
	if not await buttons("nest_open"): return
	for i in 240:
		if game.draft: break
		await wait_for(.01,"")
	await wait_for(2.26,"catalogue")
	if not await buttons("nest_board"): return
	await wait_for(1.4,"board")
	if not await drag("plant",Vector2(3.,7.),"red"): return
	if not await drag("plant",Vector2(13.25,8.5),"green"): return
	if not await buttons("nest_undo"): return
	await wait_for(.99,"undo")
	if not await buttons("nest_redo"): return
	await wait_for(.75,"redo")
	if not await drag("shelf",Vector2(17.75,4.5),"shelf"): return
	if not await drag("lamp",Vector2(18.25,8.),"lamp"): return
	if not await drag("shelf",Vector2.ZERO,"toy","desk"): return
	if not await buttons("nest_undo"): return
	await wait_for(.9,"return")
	if not await buttons("nest_review"): return
	await wait_for(1.15,"review")
	if not await buttons("nest_compare"): return
	await wait_for(1.29,"old")
	if not await buttons("nest_compare"): return
	await wait_for(1.15,"new")
	if not await buttons("nest_yes"): return
	await wait_for(1.28,"done")
	if not await buttons("nest_back"): return
	await wait_for(1.25,"after")
	check(game.flat.positions.size()==3 and game.nest.toys.has("shelf") and money==l.coins and l.minutes==clock,"commit")
	game.slot.path = out.path_join("roundtrip.bin")
	press(KEY_F2)
	await wait_for(1.15,"saved")
	press(KEY_F3)
	await wait_for(1.36,"restored")
	check(game.flat.positions.size()==3 and game.flat.expanded,"load layout")
	if not await buttons("read"): return
	if not await settle("reading",.85): return
	check(game.room_pos.distance_to(Vector2(17.75,5.5))<.15,"reached bookcase")
	if not await buttons("night_sofa"): return
	for i in 320:
		if game.animation=="relax": break
		await wait_for(.01,"")
	await wait_for(3.1,"lean")
	await wait_for(4.85,"together")
	check(game.life.flags.has("read") and game.life.minutes>clock,"read and rest")
	movie = false
	print("MOVING PLAY ",frame," frames at ",game.life.clock())
