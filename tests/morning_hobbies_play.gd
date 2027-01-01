extends "res://tests/morning_motor_play.gd"
## Real launcher and controls. Use an empty private output directory per run.
func action(id:String,seconds:float,label:="") -> bool:
	if game.unbox and id=="box_shake":
		print("BOX CUE ",frame," ",game.unbox.CUES[game.unbox.tray[game.unbox.chosen]])
	if not select(id):
		check(false,"missing "+id+" on "+game.phone.page+" / "+game.life.panel)
		return false
	await wait_for(seconds,label)
	return true

func drag_box(a:Vector2,b:Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.position = a
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	root.push_input(e,true)
	for i in 32:
		var move := InputEventMouseMotion.new()
		move.position = a.lerp(b,(i+1)/32.)
		touch = move.position
		pressed_at = frame/24.
		root.push_input(move,true)
		await wait_for(.01,"")
	e.pressed = false
	e.position = b
	root.push_input(e,true)

func steps() -> void:
	game.album = out.path_join("photos")
	game.slot.path = out.path_join("pair.bin")
	game.start_profiles()
	if not await outing(["wake_pair"]): return
	await wait_for(.65,"home")
	var fast := "quick" in OS.get_cmdline_user_args()
	for sound in ["cup","paper","chop","stamp","pop","done","bell","tap"]:
		game.audio.sound_for(sound).save_to_wav(out.path_join(sound+".wav"))
	movie = video
	frame = 0
	pressed_at = -1.
	await wait_for(.3 if fast else 1.,"")
	press(KEY_P)
	await wait_for(.28 if fast else 1.45,"phone")
	if not await action("phone_studio",.4 if fast else 2.65,"live"): return
	if not game.unbox or not game.studio_view: return
	for op in [["spin",1.3,""],["next",1.85,"berry"],["next",1.6,"sleep"],["next",.84,""],["wish",1.92,"wish"],["go",1.59,"choose"],["0",.83,""],["shake",1.89,""],["1",.7,""],["shake",1.86,""],["go",1.5,"confirm"],["buy",1.65,"seal"]]:
		if not await action("box_"+op[0],.22 if fast else op[1],op[2]): return
	print("BOX SEAL ",frame)
	await drag_box(Vector2(304,340),Vector2(625,340))
	await wait_for(.65,"bag")
	print("BOX BAG ",frame)
	await drag_box(Vector2(450,491),Vector2(450,235))
	await wait_for(1.85,"prize")
	if not action_ok(): return
	for op in [["spin",1.42,""],["spin",1.16,""],["give",2.12,"gift"],["place",2.25,"shelf"],["exit",1.44,"placed"]]:
		if not await action("box_"+op[0],.33 if fast else op[1],op[2]): return
	press(KEY_F2)
	await wait_for(.77,"")
	press(KEY_F3)
	await wait_for(1.26,"loaded")
	check(game.slot.last_ok and game.life.souvenirs.get("studio",{}).get("items",0)>0,"saved and displayed")
	if await action("studio_shelf",.36 if fast else 1.65,"again"):
		check(game.unbox and game.unbox.stage=="shelf","shelf close-up")
		await action("box_exit",.5,"")
	movie = false
	print("AM PLAY ",frame," frames")

func action_ok() -> bool:
	var ok:bool = game.unbox.stage=="prize" and game.unbox.data.opened==1
	check(ok,"complete gesture")
	return ok
